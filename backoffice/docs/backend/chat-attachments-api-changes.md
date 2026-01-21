# Chat Attachments API Changes

This document outlines the required changes to Firebase Functions for supporting chat attachments.

## Overview

The `sendMessage` Firebase Function needs to be updated to handle attachment metadata in addition to text messages.

## Current Implementation

### Current Payload Structure

```json
{
  "message": "text",
  "isSenderClient": true,
  "clientUid": "uid",
  "senderUid": "uid"
}
```

### Current Firestore Document Structure

```javascript
{
  message: string,
  sender: string,
  senderName: string,
  isSenderClient: boolean,
  timestamp: Timestamp,
  isReadByClient: boolean,
  isReadBySupport: boolean,
  type: string // defaults to "text"
}
```

## Required Changes

### 1. Updated Payload Structure

Add support for optional attachment fields:

```json
{
  "message": "optional text or empty string",
  "isSenderClient": true,
  "clientUid": "uid",
  "senderUid": "uid",
  "type": "text|image|video|file",
  "attachmentUrl": "https://storage.googleapis.com/...",
  "attachmentFileName": "photo.jpg",
  "attachmentFileSize": 1024000,
  "thumbnailUrl": "https://storage.googleapis.com/..."
}
```

#### Field Descriptions

- **`type`** (string, required): Type of message
  - Allowed values: `"text"`, `"image"`, `"video"`, `"file"`
  - Defaults to `"text"` if not provided
  
- **`attachmentUrl`** (string, optional): Firebase Storage download URL
  - Required when `type` is NOT `"text"`
  - Must be a valid HTTPS URL from Firebase Storage
  
- **`attachmentFileName`** (string, optional): Original filename with extension
  - Required when `attachmentUrl` is present
  - Example: `"photo.jpg"`, `"video.mp4"`, `"document.pdf"`
  
- **`attachmentFileSize`** (number, optional): File size in bytes
  - Required when `attachmentUrl` is present
  - Used for display purposes (e.g., "2.5 MB")
  
- **`thumbnailUrl`** (string, optional): Thumbnail URL for videos
  - Only used when `type` is `"video"`
  - Firebase Storage URL to video thumbnail image

- **`message`** (string): Text content
  - Can be empty string for attachments without caption
  - When `type` is `"text"`, this is required and non-empty
  - When `type` is NOT `"text"`, this is optional (caption)

### 2. Updated Firestore Document Structure

Add these fields to the message document in Firestore:

```javascript
{
  message: string,
  sender: string,
  senderName: string,
  isSenderClient: boolean,
  timestamp: Timestamp,
  isReadByClient: boolean,
  isReadBySupport: boolean,
  type: string, // "text", "image", "video", "file"
  attachmentUrl: string | null,
  attachmentFileName: string | null,
  attachmentFileSize: number | null,
  thumbnailUrl: string | null
}
```

### 3. Validation Rules

Update the Firebase Function to validate:

#### Required Field Validation

```javascript
// If type is not "text", attachmentUrl must be present
if (type !== "text" && !attachmentUrl) {
  throw new Error("attachmentUrl is required for non-text messages");
}

// If type is "text", message must not be empty
if (type === "text" && !message.trim()) {
  throw new Error("message is required for text messages");
}

// If attachmentUrl is present, fileName must be present
if (attachmentUrl && !attachmentFileName) {
  throw new Error("attachmentFileName is required when attachment is present");
}

// If attachmentUrl is present, fileSize must be present
if (attachmentUrl && !attachmentFileSize) {
  throw new Error("attachmentFileSize is required when attachment is present");
}
```

#### Type Validation

```javascript
const validTypes = ["text", "image", "video", "file"];
if (!validTypes.includes(type)) {
  throw new Error(`Invalid message type. Must be one of: ${validTypes.join(", ")}`);
}
```

#### URL Validation

```javascript
// Validate Firebase Storage URLs
if (attachmentUrl) {
  const storageUrlPattern = /^https:\/\/firebasestorage\.googleapis\.com\/.+/;
  if (!storageUrlPattern.test(attachmentUrl)) {
    throw new Error("attachmentUrl must be a valid Firebase Storage URL");
  }
}

if (thumbnailUrl) {
  const storageUrlPattern = /^https:\/\/firebasestorage\.googleapis\.com\/.+/;
  if (!storageUrlPattern.test(thumbnailUrl)) {
    throw new Error("thumbnailUrl must be a valid Firebase Storage URL");
  }
}
```

#### File Size Validation

```javascript
if (attachmentFileSize) {
  // Max 50MB
  const maxSize = 50 * 1024 * 1024;
  if (attachmentFileSize > maxSize) {
    throw new Error("File size exceeds maximum allowed (50MB)");
  }
  
  if (attachmentFileSize < 0) {
    throw new Error("File size must be a positive number");
  }
}
```

### 4. Updated Function Implementation Example

```javascript
exports.sendMessage = functions.https.onCall(async (data, context) => {
  // Validate authentication
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }

  // Extract and validate parameters
  const {
    message,
    isSenderClient,
    clientUid,
    senderUid,
    type = "text",
    attachmentUrl,
    attachmentFileName,
    attachmentFileSize,
    thumbnailUrl
  } = data;

  // Validate required fields
  if (!clientUid || !senderUid) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'clientUid and senderUid are required'
    );
  }

  // Validate type
  const validTypes = ["text", "image", "video", "file"];
  if (!validTypes.includes(type)) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      `Invalid message type. Must be one of: ${validTypes.join(", ")}`
    );
  }

  // Validate message content based on type
  if (type === "text" && !message?.trim()) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'message is required for text messages'
    );
  }

  // Validate attachment fields
  if (type !== "text") {
    if (!attachmentUrl) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'attachmentUrl is required for non-text messages'
      );
    }
    
    if (!attachmentFileName) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'attachmentFileName is required when attachment is present'
      );
    }
    
    if (!attachmentFileSize) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'attachmentFileSize is required when attachment is present'
      );
    }

    // Validate Storage URLs
    const storageUrlPattern = /^https:\/\/firebasestorage\.googleapis\.com\/.+/;
    if (!storageUrlPattern.test(attachmentUrl)) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'attachmentUrl must be a valid Firebase Storage URL'
      );
    }

    if (thumbnailUrl && !storageUrlPattern.test(thumbnailUrl)) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'thumbnailUrl must be a valid Firebase Storage URL'
      );
    }

    // Validate file size (max 50MB)
    const maxSize = 50 * 1024 * 1024;
    if (attachmentFileSize > maxSize) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'File size exceeds maximum allowed (50MB)'
      );
    }
  }

  // Get sender name from users collection
  const senderDoc = await admin.firestore()
    .collection('clients')
    .doc(senderUid)
    .get();
  
  const senderName = senderDoc.exists 
    ? `${senderDoc.data().firstName} ${senderDoc.data().lastName}`
    : 'Unknown';

  // Create message document
  const messageData = {
    message: message || "",
    sender: senderUid,
    senderName: senderName,
    isSenderClient: isSenderClient,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
    isReadByClient: isSenderClient,
    isReadBySupport: !isSenderClient,
    type: type,
    attachmentUrl: attachmentUrl || null,
    attachmentFileName: attachmentFileName || null,
    attachmentFileSize: attachmentFileSize || null,
    thumbnailUrl: thumbnailUrl || null
  };

  // Save to Firestore
  const chatRef = admin.firestore()
    .collection('chat')
    .doc(clientUid)
    .collection('messages');
  
  await chatRef.add(messageData);

  // Update chat metadata (last message, unread count, etc.)
  await admin.firestore()
    .collection('chat')
    .doc(clientUid)
    .set({
      lastMessage: type === "text" 
        ? (message || "Message") 
        : `${type.charAt(0).toUpperCase() + type.slice(1)}`,
      lastMessageDate: admin.firestore.FieldValue.serverTimestamp(),
      unreadCountForClient: isSenderClient 
        ? admin.firestore.FieldValue.increment(0)
        : admin.firestore.FieldValue.increment(1),
      unreadCountForSupport: isSenderClient 
        ? admin.firestore.FieldValue.increment(1)
        : admin.firestore.FieldValue.increment(0),
      readByClient: isSenderClient,
      readBySupport: !isSenderClient,
      uid: clientUid
    }, { merge: true });

  return { success: true };
});
```

## Testing

### Test Cases

1. **Text message** (existing functionality)
```json
{
  "message": "Hello world",
  "isSenderClient": true,
  "clientUid": "test-uid",
  "senderUid": "test-uid",
  "type": "text"
}
```

2. **Image with caption**
```json
{
  "message": "Check out this photo!",
  "isSenderClient": true,
  "clientUid": "test-uid",
  "senderUid": "test-uid",
  "type": "image",
  "attachmentUrl": "https://firebasestorage.googleapis.com/.../photo.jpg",
  "attachmentFileName": "photo.jpg",
  "attachmentFileSize": 1024000
}
```

3. **Image without caption**
```json
{
  "message": "",
  "isSenderClient": true,
  "clientUid": "test-uid",
  "senderUid": "test-uid",
  "type": "image",
  "attachmentUrl": "https://firebasestorage.googleapis.com/.../photo.jpg",
  "attachmentFileName": "photo.jpg",
  "attachmentFileSize": 1024000
}
```

4. **Video with thumbnail**
```json
{
  "message": "",
  "isSenderClient": true,
  "clientUid": "test-uid",
  "senderUid": "test-uid",
  "type": "video",
  "attachmentUrl": "https://firebasestorage.googleapis.com/.../video.mp4",
  "attachmentFileName": "video.mp4",
  "attachmentFileSize": 10240000,
  "thumbnailUrl": "https://firebasestorage.googleapis.com/.../thumb.jpg"
}
```

5. **File attachment**
```json
{
  "message": "Here's the document",
  "isSenderClient": true,
  "clientUid": "test-uid",
  "senderUid": "test-uid",
  "type": "file",
  "attachmentUrl": "https://firebasestorage.googleapis.com/.../document.pdf",
  "attachmentFileName": "document.pdf",
  "attachmentFileSize": 2048000
}
```

### Expected Errors

1. Missing `attachmentUrl` for non-text message
2. Missing `attachmentFileName` when attachment present
3. Invalid `type` value
4. Invalid Firebase Storage URL
5. File size exceeding 50MB limit
6. Empty `message` for text type

## Storage Structure

Files are uploaded to Firebase Storage at:
```
/chats/{clientUid}/{messageId}/{filename}
```

Example:
```
/chats/abc123def456/msg789xyz/photo.jpg
/chats/abc123def456/msg789xyz/video.mp4
/chats/abc123def456/msg789xyz/document.pdf
```

## Security Rules

Ensure Firebase Storage security rules allow:
- Authenticated users to upload to their own chat folder
- Authenticated users to read from chat folders they have access to

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /chats/{clientUid}/{messageId}/{filename} {
      // Allow authenticated users to upload to their own chat
      allow write: if request.auth != null && request.auth.uid == clientUid;
      
      // Allow authenticated users to read their own chat files
      allow read: if request.auth != null && request.auth.uid == clientUid;
      
      // Support staff can read all chat files (adjust based on your auth logic)
      allow read: if request.auth != null && 
                     request.auth.token.role == 'support';
    }
  }
}
```

## Migration Notes

- **Backward Compatibility**: The changes are backward compatible. Existing text messages without attachment fields will continue to work.
- **Default Values**: If `type` is not provided, it defaults to `"text"`.
- **Null Values**: Attachment fields default to `null` for text messages.
- **No Database Migration Needed**: Existing messages in Firestore do not need to be updated as the new fields are optional.

## Summary of Changes

### Required Updates

1. ✅ Update `sendMessage` function signature to accept new parameters
2. ✅ Add validation logic for attachment fields
3. ✅ Update Firestore write logic to include attachment metadata
4. ✅ Update chat metadata to handle different message types
5. ✅ Test with all attachment types (image, video, file)
6. ✅ Update Firebase Storage security rules

### Optional Enhancements

- Add notification text preview based on message type
- Generate thumbnails for videos server-side
- Compress images server-side
- Scan files for malware
- Add usage analytics for different message types

## Questions or Issues

If you encounter any issues implementing these changes or need clarification, please refer to this document or contact the mobile development team.

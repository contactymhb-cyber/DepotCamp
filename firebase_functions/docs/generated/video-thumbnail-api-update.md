# Video Thumbnail Support - Backend API Update

## Overview

The `sendMessage` Firebase Function needs to be updated to accept and save the `thumbnailUrl` field for video messages.

---

## Required Changes

### 1. API Payload - Add `thumbnailUrl` Field

The function should accept an optional `thumbnailUrl` parameter in the request body.

**Updated Request Payload:**
```javascript
{
  message: "Check out this video!",
  isSenderClient: true,
  clientUid: "abc123...",
  senderUid: "abc123...",
  type: "video",                    // Message type
  attachmentUrl: "https://...",     // Video file URL
  attachmentFileName: "video.mp4",  // Video filename
  attachmentFileSize: 2048576,      // Video size in bytes
  thumbnailUrl: "https://..."       // ← NEW: Thumbnail URL
}
```

---

### 2. Validation Rules

Add validation for the `thumbnailUrl` field:

```javascript
// Existing validation...
const { 
  message, 
  isSenderClient, 
  clientUid, 
  senderUid,
  type,
  attachmentUrl,
  attachmentFileName,
  attachmentFileSize,
  thumbnailUrl  // ← NEW
} = req.body;

// Validation
if (type && type === 'video' && attachmentUrl) {
  // If thumbnailUrl is provided, validate it
  if (thumbnailUrl) {
    if (typeof thumbnailUrl !== 'string' || !thumbnailUrl.trim()) {
      return res.status(400).json({
        error: 'thumbnailUrl must be a non-empty string'
      });
    }
    
    // Verify it's a Firebase Storage URL (optional but recommended)
    if (!thumbnailUrl.includes('firebasestorage.googleapis.com') && 
        !thumbnailUrl.includes('firebasestorage.app')) {
      return res.status(400).json({
        error: 'thumbnailUrl must be a valid Firebase Storage URL'
      });
    }
    
    // Verify it's an image URL
    if (!thumbnailUrl.match(/\.(jpg|jpeg|png|gif|webp)/i)) {
      return res.status(400).json({
        error: 'thumbnailUrl must point to an image file'
      });
    }
  }
}
```

**Note:** The `thumbnailUrl` is **optional** - if the app fails to generate a thumbnail, the video message should still be sent without it.

---

### 3. Firestore Document Structure

Update the message document to include the `thumbnailUrl` field:

```javascript
const messageData = {
  message: message.trim(),
  sender: senderUid.trim(),
  senderName: senderName,
  isSenderClient: isSenderClient,
  timestamp: admin.firestore.FieldValue.serverTimestamp(),
  isReadByClient: isSenderClient,
  isReadBySupport: !isSenderClient,
  type: type || 'text'
};

// Add attachment fields if present
if (attachmentUrl) {
  messageData.attachmentUrl = attachmentUrl.trim();
}
if (attachmentFileName) {
  messageData.attachmentFileName = attachmentFileName.trim();
}
if (attachmentFileSize) {
  messageData.attachmentFileSize = attachmentFileSize;
}
// ← NEW: Add thumbnail URL if present
if (thumbnailUrl) {
  messageData.thumbnailUrl = thumbnailUrl.trim();
}

// Save to Firestore
await admin.firestore()
  .collection('chat')
  .doc(clientUid)
  .collection('messages')
  .add(messageData);
```

---

### 4. Complete Example

Here's how the updated function should look:

```javascript
exports.sendMessage = functions.https.onRequest(async (req, res) => {
  // Set CORS headers
  res.set('Access-Control-Allow-Origin', '*');
  
  if (req.method === 'OPTIONS') {
    res.set('Access-Control-Allow-Methods', 'POST');
    res.set('Access-Control-Allow-Headers', 'Content-Type');
    res.set('Access-Control-Max-Age', '3600');
    return res.status(204).send('');
  }

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const { 
      message, 
      isSenderClient, 
      clientUid, 
      senderUid,
      type,
      attachmentUrl,
      attachmentFileName,
      attachmentFileSize,
      thumbnailUrl  // ← NEW
    } = req.body;

    // Validation
    const messageType = type || 'text';
    
    if (messageType === 'text' && (!message || !message.trim())) {
      return res.status(400).json({ 
        error: 'Message is required for text messages' 
      });
    }

    if (!clientUid || !clientUid.trim()) {
      return res.status(400).json({ error: 'clientUid is required' });
    }

    if (!senderUid || !senderUid.trim()) {
      return res.status(400).json({ error: 'senderUid is required' });
    }

    // Validate attachment for non-text messages
    if (messageType !== 'text') {
      if (!attachmentUrl || !attachmentUrl.trim()) {
        return res.status(400).json({ 
          error: 'attachmentUrl is required for attachment messages' 
        });
      }

      // Validate Firebase Storage URL
      if (!attachmentUrl.includes('firebasestorage.googleapis.com') && 
          !attachmentUrl.includes('firebasestorage.app')) {
        return res.status(400).json({ 
          error: 'attachmentUrl must be a valid Firebase Storage URL' 
        });
      }

      // Validate attachment file size (max 50MB)
      if (attachmentFileSize && attachmentFileSize > 50 * 1024 * 1024) {
        return res.status(400).json({ 
          error: 'Attachment file size exceeds 50MB limit' 
        });
      }
    }

    // ← NEW: Validate thumbnailUrl if provided
    if (thumbnailUrl) {
      if (typeof thumbnailUrl !== 'string' || !thumbnailUrl.trim()) {
        return res.status(400).json({
          error: 'thumbnailUrl must be a non-empty string'
        });
      }
      
      if (!thumbnailUrl.includes('firebasestorage.googleapis.com') && 
          !thumbnailUrl.includes('firebasestorage.app')) {
        return res.status(400).json({
          error: 'thumbnailUrl must be a valid Firebase Storage URL'
        });
      }
    }

    // Get sender name
    const clientDoc = await admin.firestore()
      .collection('clients')
      .doc(clientUid)
      .get();

    if (!clientDoc.exists) {
      return res.status(404).json({ error: 'Client not found' });
    }

    const clientData = clientDoc.data();
    const senderName = isSenderClient 
      ? `${clientData.firstName} ${clientData.lastName}`.trim() || 'Client'
      : 'Support';

    // Create message document
    const messageData = {
      message: message ? message.trim() : '',
      sender: senderUid.trim(),
      senderName: senderName,
      isSenderClient: isSenderClient,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
      isReadByClient: isSenderClient,
      isReadBySupport: !isSenderClient,
      type: messageType
    };

    // Add attachment fields if present
    if (attachmentUrl) {
      messageData.attachmentUrl = attachmentUrl.trim();
    }
    if (attachmentFileName) {
      messageData.attachmentFileName = attachmentFileName.trim();
    }
    if (attachmentFileSize) {
      messageData.attachmentFileSize = attachmentFileSize;
    }
    // ← NEW: Add thumbnail URL
    if (thumbnailUrl) {
      messageData.thumbnailUrl = thumbnailUrl.trim();
    }

    // Save message to Firestore
    await admin.firestore()
      .collection('chat')
      .doc(clientUid)
      .collection('messages')
      .add(messageData);

    // Update chat metadata (existing logic...)
    // Send FCM notification (existing logic...)

    return res.status(200).json({ 
      success: true,
      message: 'Message sent successfully' 
    });

  } catch (error) {
    console.error('Error sending message:', error);
    return res.status(500).json({ 
      error: 'Internal server error',
      details: error.message 
    });
  }
});
```

---

## 5. Testing

### Test Case 1: Video with Thumbnail
```bash
curl -X POST https://your-function-url/sendMessage \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check this out!",
    "isSenderClient": true,
    "clientUid": "test-client-uid",
    "senderUid": "test-client-uid",
    "type": "video",
    "attachmentUrl": "https://firebasestorage.googleapis.com/.../video.mp4",
    "attachmentFileName": "video.mp4",
    "attachmentFileSize": 2048576,
    "thumbnailUrl": "https://firebasestorage.googleapis.com/.../thumbnail_xyz.jpg"
  }'
```

**Expected Response:** 200 OK
**Expected Firestore Document:**
```json
{
  "message": "Check this out!",
  "type": "video",
  "attachmentUrl": "https://...",
  "attachmentFileName": "video.mp4",
  "attachmentFileSize": 2048576,
  "thumbnailUrl": "https://...",
  "timestamp": "2025-01-01T12:00:00Z",
  ...
}
```

### Test Case 2: Video WITHOUT Thumbnail (Fallback)
```bash
curl -X POST https://your-function-url/sendMessage \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Video without thumbnail",
    "isSenderClient": true,
    "clientUid": "test-client-uid",
    "senderUid": "test-client-uid",
    "type": "video",
    "attachmentUrl": "https://firebasestorage.googleapis.com/.../video.mp4",
    "attachmentFileName": "video.mp4",
    "attachmentFileSize": 2048576
  }'
```

**Expected Response:** 200 OK (should still work without thumbnail)

### Test Case 3: Invalid Thumbnail URL
```bash
curl -X POST https://your-function-url/sendMessage \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Invalid thumbnail",
    "type": "video",
    "attachmentUrl": "https://firebasestorage.googleapis.com/.../video.mp4",
    "thumbnailUrl": "not-a-valid-url"
  }'
```

**Expected Response:** 400 Bad Request

---

## 6. Firebase Security Rules

No changes needed to security rules, but verify that:

```javascript
// clients/{clientUid}/messages/{messageId}
allow read: if request.auth != null && 
            (request.auth.uid == clientUid || hasAdminRole());

allow write: if request.auth != null && 
             request.auth.uid == clientUid &&
             request.resource.data.keys().hasAll(['message', 'sender', 'timestamp']) &&
             (!request.resource.data.keys().hasAny(['thumbnailUrl']) || 
              request.resource.data.thumbnailUrl is string);
```

---

## 7. Deployment Checklist

- [ ] Update `sendMessage` function with new code
- [ ] Add `thumbnailUrl` validation
- [ ] Update Firestore document creation
- [ ] Test with video + thumbnail
- [ ] Test with video without thumbnail (fallback)
- [ ] Test with invalid thumbnail URL
- [ ] Deploy to production
- [ ] Monitor logs for any errors
- [ ] Verify thumbnails are saved in Firestore

---

## 8. Monitoring

Add logging to track thumbnail usage:

```javascript
if (thumbnailUrl) {
  console.log(`📸 Video message with thumbnail: ${thumbnailUrl}`);
} else if (type === 'video') {
  console.log(`⚠️ Video message without thumbnail`);
}
```

---

## Summary

**Key Points:**
- `thumbnailUrl` is **optional** - function should work with or without it
- Only validate if `thumbnailUrl` is provided
- Save to Firestore alongside other attachment fields
- Backward compatible - existing clients without thumbnail support will continue to work

**Expected Firestore Structure:**
```
chat/
  └── {clientUid}/
      └── messages/
          └── {messageId}/
              ├── message: "text"
              ├── type: "video"
              ├── attachmentUrl: "https://...video.mp4"
              ├── attachmentFileName: "video.mp4"
              ├── attachmentFileSize: 2048576
              ├── thumbnailUrl: "https://...thumbnail.jpg"  ← NEW
              └── timestamp: "2025-01-01T12:00:00Z"
```

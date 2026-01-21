# sendMessage Firebase Function - Deployment Guide

## Overview

This guide explains how to deploy the updated `sendMessage` Firebase Function that now supports chat attachments (images, videos, files).

## What Changed

### Key Updates

1. **New Request Parameters**:
   - `type` - Message type: "text", "image", "video", "file" (defaults to "text")
   - `attachmentUrl` - Firebase Storage download URL (required for non-text messages)
   - `attachmentFileName` - Original filename (required with attachmentUrl)
   - `attachmentFileSize` - File size in bytes (required with attachmentUrl)
   - `thumbnailUrl` - Thumbnail URL for videos (optional)

2. **Enhanced Validation**:
   - Type validation (only allows: text, image, video, file)
   - URL validation (must be Firebase Storage URLs)
   - File size validation (max 50MB)
   - Required field validation based on message type

3. **Firestore Document Updates**:
   - Messages now include attachment metadata fields
   - All new fields default to `null` for text messages

4. **Smart Notification Messages**:
   - Text messages: Shows the message text
   - Attachments with caption: Shows the caption
   - Attachments without caption: Shows "📷 Photo", "🎥 Vidéo", or "📎 Fichier"

5. **Backward Compatibility**:
   - Existing text messages continue to work without changes
   - `type` defaults to "text" if not provided
   - All attachment fields default to `null`

## Deployment Steps

### 1. Backup Current Function

Before deploying, backup your current `sendMessage.js`:

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis/functions
cp sendMessage.js sendMessage.js.backup
```

### 2. Replace Function File

Copy the new function:

```bash
# The new file is located at:
# /Users/tchisky/StudioProjects/DepotCamp/docs/generated/sendMessage.js

# Replace the old file:
cp /Users/tchisky/StudioProjects/DepotCamp/docs/generated/sendMessage.js /Users/tchisky/StudioProjects/depotcamp_apis/functions/sendMessage.js
```

### 3. Test Locally (Optional but Recommended)

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis
firebase emulators:start --only functions
```

Test with these payloads:

**Text Message (existing functionality)**:
```bash
curl -X POST http://localhost:5001/YOUR-PROJECT/us-central1/sendMessage \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Hello world",
    "isSenderClient": true,
    "clientUid": "test-uid",
    "senderUid": "test-uid"
  }'
```

**Image with Caption**:
```bash
curl -X POST http://localhost:5001/YOUR-PROJECT/us-central1/sendMessage \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check this out!",
    "isSenderClient": true,
    "clientUid": "test-uid",
    "senderUid": "test-uid",
    "type": "image",
    "attachmentUrl": "https://firebasestorage.googleapis.com/v0/b/your-bucket/o/test.jpg?alt=media",
    "attachmentFileName": "test.jpg",
    "attachmentFileSize": 1024000
  }'
```

### 4. Deploy to Production

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis
firebase deploy --only functions:sendMessage
```

Monitor the deployment:
```bash
firebase functions:log --only sendMessage
```

### 5. Verify Deployment

After deployment, test with the mobile app:

1. Send a text message (existing functionality)
2. Send an image without caption
3. Send an image with caption
4. Send a video
5. Send a file

Check:
- ✅ Message appears in chat
- ✅ Attachment displays correctly
- ✅ Notification received with correct text
- ✅ Chat metadata updated correctly
- ✅ Firestore document has all fields

## Expected API Responses

### Success Response (Text Message)

```json
{
  "success": "Message envoyé avec succès",
  "messageId": "msg123abc",
  "chatId": "client-uid-123",
  "messageType": "text",
  "hasAttachment": false,
  "notificationsSent": 1,
  "unreadCountForClient": 0,
  "unreadCountForSupport": 1
}
```

### Success Response (Image)

```json
{
  "success": "Message envoyé avec succès",
  "messageId": "msg456def",
  "chatId": "client-uid-123",
  "messageType": "image",
  "hasAttachment": true,
  "notificationsSent": 1,
  "unreadCountForClient": 0,
  "unreadCountForSupport": 1
}
```

### Error Response (Missing Attachment)

```json
{
  "error": "attachmentUrl est requis pour les messages non-texte"
}
```

### Error Response (Invalid URL)

```json
{
  "error": "attachmentUrl doit être une URL Firebase Storage valide"
}
```

### Error Response (File Too Large)

```json
{
  "error": "La taille du fichier dépasse la limite maximale (50MB)"
}
```

## Firestore Document Structure

### Text Message (Existing)

```javascript
{
  sender: "user-uid",
  senderName: "John Doe",
  isSenderClient: true,
  timestamp: Timestamp(2025, 0, 12, 10, 30, 0),
  message: "Hello world",
  isReadByClient: true,
  isReadBySupport: false,
  type: "text",
  attachmentUrl: null,
  attachmentFileName: null,
  attachmentFileSize: null,
  thumbnailUrl: null
}
```

### Image Message (New)

```javascript
{
  sender: "user-uid",
  senderName: "John Doe",
  isSenderClient: true,
  timestamp: Timestamp(2025, 0, 12, 10, 35, 0),
  message: "Check this out!",
  isReadByClient: true,
  isReadBySupport: false,
  type: "image",
  attachmentUrl: "https://firebasestorage.googleapis.com/.../photo.jpg",
  attachmentFileName: "photo.jpg",
  attachmentFileSize: 1024000,
  thumbnailUrl: null
}
```

### Video Message (New)

```javascript
{
  sender: "user-uid",
  senderName: "John Doe",
  isSenderClient: true,
  timestamp: Timestamp(2025, 0, 12, 10, 40, 0),
  message: "",
  isReadByClient: true,
  isReadBySupport: false,
  type: "video",
  attachmentUrl: "https://firebasestorage.googleapis.com/.../video.mp4",
  attachmentFileName: "video.mp4",
  attachmentFileSize: 10240000,
  thumbnailUrl: "https://firebasestorage.googleapis.com/.../thumb.jpg"
}
```

## Rollback Instructions

If you need to rollback to the previous version:

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis/functions
cp sendMessage.js.backup sendMessage.js
firebase deploy --only functions:sendMessage
```

## Monitoring

After deployment, monitor for:

1. **Error Rates**: Check Firebase Console > Functions > sendMessage > Metrics
2. **Execution Time**: Should remain similar to previous version
3. **Logs**: `firebase functions:log --only sendMessage`
4. **User Reports**: Monitor support tickets for attachment issues

## Troubleshooting

### Issue: Function deployment fails

**Solution**: Check Firebase CLI version and ensure you're authenticated:
```bash
firebase --version
firebase login
```

### Issue: Validation errors in production

**Solution**: Check that the mobile app is sending all required fields:
- `type` field present
- `attachmentUrl` for non-text messages
- `attachmentFileName` with attachment
- `attachmentFileSize` with attachment

### Issue: Notifications not showing attachment type

**Solution**: Verify the notification logic is using the new `notificationBody` variable based on message type.

### Issue: Old clients sending messages fail

**Solution**: The function is backward compatible. Old clients sending text messages without `type` field will work as `type` defaults to "text".

## Security Considerations

1. **URL Validation**: Function validates that attachment URLs are from Firebase Storage only
2. **File Size**: Maximum 50MB enforced server-side
3. **Storage Rules**: Update Firebase Storage rules to restrict upload paths:

```javascript
match /chats/{clientUid}/{messageId}/{filename} {
  allow write: if request.auth != null && request.auth.uid == clientUid;
  allow read: if request.auth != null;
}
```

## Next Steps

After successful deployment:

1. ✅ Test all message types from mobile app
2. ✅ Monitor logs for first 24 hours
3. ✅ Verify storage usage in Firebase Console
4. ✅ Update API documentation if needed
5. ✅ Train support team on new attachment features

## Support

If you encounter issues:

1. Check Firebase Functions logs
2. Review the full documentation at: `docs/generated/chat-attachments-feature.md`
3. Refer to API changes doc: `docs/backend/chat-attachments-api-changes.md`
4. Contact the mobile development team

---

**Deployment Date**: _To be filled after deployment_  
**Deployed By**: _Your name_  
**Production Status**: _Pending / Deployed / Rolled Back_

---

## Checklist

Before deploying to production:

- [ ] Backup current function
- [ ] Test locally with emulator (optional)
- [ ] Update Firebase Storage security rules
- [ ] Deploy function to production
- [ ] Test with mobile app (all message types)
- [ ] Monitor logs for 1 hour
- [ ] Verify notifications work correctly
- [ ] Update team on new feature availability

After deployment:
- [ ] Document deployment date above
- [ ] Archive backup file
- [ ] Update API documentation (if external)
- [ ] Notify QA team for testing
- [ ] Monitor for 24-48 hours

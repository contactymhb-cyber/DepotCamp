# Firebase Cloud Functions Deployment Guide

## Summary of Changes

This guide outlines the changes made to Firebase Cloud Functions to support per-client notification read status tracking.

### Files Modified

1. **sendMessage.js** - Updated to add `chat` and `readByClient`/`readBySupport` flags
2. **notifyClient.js** - Updated to add `readByClient` flag and create read status entries
3. **notifyGroup.js** - Updated to add `chat` flag and create read status entries for all target clients
4. **getClientNotifications.js** - Updated to fetch and return read status for each notification
5. **index.js** - Updated to export the new function

### Files Created

1. **markNotificationReadByClient.js** - New API to mark notifications as read by client
2. **FIRESTORE_SETUP.md** - Documentation for database structure changes
3. **DEPLOYMENT_GUIDE.md** - This file

## Deployment Steps

### Step 1: Review Firestore Setup Documentation

Read `FIRESTORE_SETUP.md` to understand the new database structure, including:
- New `notificationReadStatus` collection
- New fields added to `notifications` collection

### Step 2: Deploy Cloud Functions

Navigate to your Firebase Functions directory and deploy:

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis/functions
firebase deploy --only functions
```

Or deploy specific functions:

```bash
firebase deploy --only functions:sendMessage,functions:notifyClient,functions:notifyGroup,functions:getClientNotifications,functions:markNotificationReadByClient
```

### Step 3: Test the APIs

#### Test 1: Send Individual Notification
```bash
curl -X POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/notifyClient \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "title": "Test Notification",
    "message": "This is a test",
    "sendEmail": false
  }'
```

Expected: Notification created with `chat: false`, `readByClient: false`, and read status entry created.

#### Test 2: Send Group Notification
```bash
curl -X POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/notifyGroup \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Group Notification",
    "message": "This is for all clients",
    "group": "all"
  }'
```

Expected: Notification created with `chat: false`, and read status entries created for all clients.

#### Test 3: Get Client Notifications
```bash
curl -X POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/getClientNotifications \
  -H "Content-Type: application/json" \
  -d '{
    "uid": "CLIENT_UID_HERE"
  }'
```

Expected: Returns notifications with `readByClient` field for each notification.

#### Test 4: Mark Notification as Read
```bash
curl -X POST https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/markNotificationReadByClient \
  -H "Content-Type: application/json" \
  -d '{
    "notificationId": "NOTIFICATION_ID_HERE",
    "clientUid": "CLIENT_UID_HERE"
  }'
```

Expected: Returns success, notification marked as read.

#### Test 5: Send Chat Message
Use your existing chat functionality. When support sends a message to a client, verify:
- Notification created with `chat: true`, `readByClient: false`
- Read status entry created

### Step 4: Migrate Existing Data (Optional)

If you have existing notifications in your database, you may want to add the new fields. See the migration script in `FIRESTORE_SETUP.md`.

### Step 5: Update Mobile App

After deploying the Cloud Functions, update your mobile app to:
1. Parse the new `chat` and `readByClient` fields from notification responses
2. Display unread badge count on the drawer
3. Call `markNotificationReadByClient` when user taps a notification

See the mobile app implementation section below.

## API Reference

### markNotificationReadByClient

**Endpoint:** `https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/markNotificationReadByClient`

**Method:** POST

**Request Body:**
```json
{
  "notificationId": "string (required)",
  "clientUid": "string (required)"
}
```

**Success Response (200):**
```json
{
  "success": "Notification marquée comme lue",
  "notificationId": "abc123",
  "clientUid": "user456"
}
```

**Error Responses:**
- 400: Missing required fields
- 403: Client doesn't have permission to mark this notification as read
- 404: Notification or client not found
- 500: Server error

### getClientNotifications (Updated)

**Response now includes:**
```json
{
  "data": [
    {
      "id": "abc123",
      "title": "Test",
      "message": "Test message",
      "target": "individual",
      "client": "test@example.com",
      "chat": false,
      "readByClient": false,
      "timestamp": "2025-12-13T10:00:00.000Z"
    }
  ]
}
```

**New Fields:**
- `chat` (boolean): Whether this is a chat-related notification
- `readByClient` (boolean): Whether the client has read this notification

## Database Structure Changes

### New Collection: notificationReadStatus

**Document ID:** `{notificationId}_{clientUid}`

**Fields:**
- `notificationId` (string): The notification ID
- `clientUid` (string): The client UID
- `readByClient` (boolean): Read status
- `readAt` (timestamp|null): When marked as read

### Updated Collection: notifications

**New Fields:**
- `chat` (boolean): Whether this is a chat notification
- `readByClient` (boolean): For individual notifications only
- `readBySupport` (boolean): For support notifications only (future use)

## Troubleshooting

### Issue: "notificationReadStatus" entries not being created

**Solution:** Ensure the Cloud Functions have proper Firestore write permissions. Check Firebase Console > Functions > Permissions.

### Issue: getClientNotifications returns null for readByClient

**Solution:** Verify that:
1. New notifications are being created with the updated code
2. For group notifications, notificationReadStatus entries are being created
3. The client UID matches exactly between the notification and read status

### Issue: markNotificationReadByClient returns 403 error

**Solution:** Verify that:
1. The clientUid matches the client in the notification (for individual notifications)
2. For group notifications with vehicleStatus target, the client has matching status
3. The notification is not a "support" type notification

## Next Steps

After successful deployment:

1. ✅ Monitor Cloud Function logs for any errors
2. ✅ Test each API endpoint with real data
3. ✅ Update mobile app to use new fields
4. ✅ Test end-to-end notification flow in mobile app

## Support

If you encounter issues during deployment:
1. Check Firebase Console logs
2. Review the FIRESTORE_SETUP.md documentation
3. Verify all function exports in index.js
4. Ensure Firebase billing is enabled (required for Cloud Functions)


# Firestore Database Setup for Notification Read Status

## Overview
This document describes the Firestore database structure changes needed to support per-client read status for notifications.

## New Collection: `notificationReadStatus`

### Purpose
Track which clients have read which notifications. This is especially important for group notifications where multiple clients receive the same notification but each has their own read status.

### Collection Structure

**Collection Path:** `notificationReadStatus`

**Document ID Format:** `{notificationId}_{clientUid}`
- Example: `abc123_user456`
- This composite ID ensures one read status per client per notification

### Document Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `notificationId` | string | Yes | The ID of the notification document |
| `clientUid` | string | Yes | The UID of the client |
| `readByClient` | boolean | Yes | Whether the client has read this notification |
| `readAt` | timestamp | No | When the notification was marked as read (null if unread) |

### Example Document

```json
{
  "notificationId": "tjEQCoNqoUTOFlHmQjXi",
  "clientUid": "ayoub@gmail.com",
  "readByClient": false,
  "readAt": null
}
```

After the client reads it:
```json
{
  "notificationId": "tjEQCoNqoUTOFlHmQjXi",
  "clientUid": "ayoub@gmail.com",
  "readByClient": true,
  "readAt": "2025-12-13T10:30:00.000Z"
}
```

## Updated Collection: `notifications`

### New Fields Added

| Field | Type | Target Types | Description |
|-------|------|--------------|-------------|
| `chat` | boolean | All | Whether this is a chat-related notification |
| `readByClient` | boolean | individual only | For individual notifications, tracks read status directly |
| `readBySupport` | boolean | support only | For support notifications, tracks read status (future use) |

### Field Usage by Target Type

#### 1. Individual Notifications (`target: "individual"`)
- **Use Case:** Support sends notification to specific client
- **Fields:**
  - `chat`: boolean (false for regular notifications)
  - `readByClient`: boolean (default: false)
- **Read Status:** Stored in both notification document AND `notificationReadStatus` collection

#### 2. Group Notifications (`target: "all"`, `"enVente"`, `"vendu"`)
- **Use Case:** Support sends notification to multiple clients
- **Fields:**
  - `chat`: boolean (always false)
  - NO `readByClient` field on main document
- **Read Status:** Stored ONLY in `notificationReadStatus` collection (one entry per client)

#### 3. Chat Notifications to Client (`target: "individual"` with `chat: true`)
- **Use Case:** Support sends chat message to client
- **Fields:**
  - `chat`: boolean (true)
  - `readByClient`: boolean (default: false)
- **Read Status:** Stored in both notification document AND `notificationReadStatus` collection

#### 4. Chat Notifications to Support (`target: "support"`)
- **Use Case:** Client sends chat message to support
- **Fields:**
  - `chat`: boolean (true)
  - `readBySupport`: boolean (default: false, for future use)
- **Read Status:** We don't track client read status for these

## Firestore Security Rules (Recommended)

```javascript
// Add to your firestore.rules file

match /notificationReadStatus/{docId} {
  // Clients can read their own read status
  allow read: if request.auth != null && 
              resource.data.clientUid == request.auth.uid;
  
  // Only backend functions can write
  allow write: if false;
}
```

## Indexing Recommendations

To optimize queries, create the following composite indexes:

### Index 1: Query notifications by client
- **Collection:** `notificationReadStatus`
- **Fields:**
  1. `clientUid` (Ascending)
  2. `readByClient` (Ascending)
  3. `__name__` (Ascending)

### Index 2: Query unread notifications by client
- **Collection:** `notificationReadStatus`
- **Fields:**
  1. `clientUid` (Ascending)
  2. `readByClient` (Ascending)
  3. `readAt` (Descending)

## Migration Notes

### For Existing Notifications

If you have existing notifications in your database, you'll need to:

1. **Add `chat` field to all existing notifications:**
   - Set to `false` for all existing notifications (they are not chat notifications)

2. **Add `readByClient` to individual notifications:**
   - Set to `true` for old notifications (assume already read)
   - Or set to `false` if you want users to see them as unread

3. **Create `notificationReadStatus` entries for group notifications:**
   - For each group notification, create entries for all clients who should have received it
   - Set `readByClient` to `true` (assume old notifications are read)

### Migration Script (Optional)

You can run this script in Firebase Console to migrate existing data:

```javascript
// Run in Firebase Console
const admin = require('firebase-admin');
const db = admin.firestore();

async function migrateNotifications() {
  const notifications = await db.collection('notifications').get();
  
  for (const notifDoc of notifications.docs) {
    const data = notifDoc.data();
    const updates = { chat: false };
    
    // Add readByClient for individual notifications
    if (data.target === 'individual') {
      updates.readByClient = true; // Mark old notifications as read
    }
    
    // Add readBySupport for support notifications
    if (data.target === 'support') {
      updates.readBySupport = true; // Mark old notifications as read
    }
    
    await notifDoc.ref.update(updates);
    console.log(`Updated notification ${notifDoc.id}`);
  }
  
  console.log('Migration complete!');
}

migrateNotifications();
```

## Testing Checklist

After deploying the updated Cloud Functions:

- [ ] Send individual notification - verify `readByClient: false` and `chat: false`
- [ ] Send chat message to client - verify `chat: true` and `readByClient: false`
- [ ] Send group notification - verify `notificationReadStatus` entries created for all clients
- [ ] Call `markNotificationReadByClient` - verify status updates correctly
- [ ] Call `getClientNotifications` - verify `readByClient` status returned correctly
- [ ] Check unread count in mobile app - verify only non-chat notifications counted
- [ ] Tap notification in app - verify marked as read

## Questions or Issues?

If you encounter any issues during setup or have questions about the structure, please consult the API documentation or contact the development team.


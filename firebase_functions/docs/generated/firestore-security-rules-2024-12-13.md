# Firestore Security Rules for Notification Read Status

## ⚠️ ACTION REQUIRED

You need to update your Firestore Security Rules to allow clients to read their notification data and read status.

## How to Update Security Rules

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **depot-camp---dev**
3. Go to **Firestore Database** → **Rules** tab
4. Add the rules below to your existing rules
5. Click **Publish**

## Security Rules to Add

Add these rules to your `firestore.rules` file:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // ... your existing rules ...

    // Notifications collection - clients can read notifications relevant to them
    match /notifications/{notificationId} {
      // Allow read for authenticated users (they'll filter on client side)
      allow read: if request.auth != null;
      
      // Only backend functions can write
      allow write: if false;
    }

    // Notification read status - clients can read and update their own status
    match /notificationReadStatus/{docId} {
      // Allow clients to read their own read status
      // Document ID format: {notificationId}_{clientUid}
      allow read: if request.auth != null && 
                     docId.matches('.*_' + request.auth.uid + '$');
      
      // Allow clients to update their own read status (when marking as read)
      allow update: if request.auth != null && 
                       docId.matches('.*_' + request.auth.uid + '$') &&
                       request.resource.data.clientUid == request.auth.uid;
      
      // Only backend functions can create/delete
      allow create, delete: if false;
    }

    // Chat collection - existing rules (keep as is)
    match /chat/{clientUid} {
      allow read: if request.auth != null && request.auth.uid == clientUid;
      allow write: if false;
      
      match /messages/{messageId} {
        allow read: if request.auth != null && request.auth.uid == clientUid;
        allow write: if false;
      }
    }

    // Clients collection - existing rules (keep as is)
    match /clients/{clientUid} {
      allow read: if request.auth != null && request.auth.uid == clientUid;
      allow write: if false;
    }
  }
}
```

## Explanation of Rules

### notifications Collection
- **Read**: Any authenticated user can read (client-side filtering applied)
- **Write**: Only Cloud Functions (prevents clients from creating fake notifications)

### notificationReadStatus Collection
- **Read**: Clients can only read documents where the document ID ends with their UID
  - Example: If clientUid is "abc123", they can read "notif1_abc123" but not "notif1_xyz789"
- **Update**: Clients can update their own read status (for marking as read)
- **Create/Delete**: Only Cloud Functions can create/delete

### Security Pattern
The document ID pattern `{notificationId}_{clientUid}` ensures:
- Each client can only access their own read status
- Regex `.*_' + request.auth.uid + '$'` matches docs ending with the client's UID

## Testing Security Rules

After updating, test with:

```javascript
// In Firestore Rules Playground
// Read own read status (should ALLOW)
get /databases/(default)/documents/notificationReadStatus/abc123_USER_UID

// Read someone else's read status (should DENY)
get /databases/(default)/documents/notificationReadStatus/abc123_OTHER_UID

// Update own read status (should ALLOW)
update /databases/(default)/documents/notificationReadStatus/abc123_USER_UID

// Create new read status from client (should DENY)
create /databases/(default)/documents/notificationReadStatus/abc123_USER_UID
```

## Alternative: Keep Using API

If you prefer NOT to update security rules, you can switch back to the API-based approach:

1. Revert the Firestore listener changes
2. Use `getClientNotifications()` API (which has server-side permissions)
3. Call it periodically or on app events

However, the **real-time listener approach with proper security rules** is recommended for:
- ✅ Instant updates
- ✅ Better UX
- ✅ Less API calls
- ✅ Consistent with chat architecture

## 🚨 IMPORTANT

**You MUST update the Firestore Security Rules before the app will work correctly.**

The current errors you're seeing are all permission denials because the rules don't allow client access to these collections yet.

## Next Steps

1. ✅ Update Firestore Security Rules (copy rules above)
2. ✅ Publish the rules in Firebase Console
3. ✅ Hot restart the app
4. ✅ Verify notifications load instantly
5. ✅ Test badge appears immediately

The code implementation is correct - it just needs the security rules to be updated!


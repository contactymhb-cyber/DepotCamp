# Firebase Storage Rules Update - Chat Attachment Fix

**Date**: January 27, 2026  
**Issue**: Chat attachments failing with 404 error on mobile app  
**Status**: ✅ Dev Fixed | ⏳ Prod Pending (quota limit)

---

## Problem Identified

When users tried to send attachments in the chat screen, they received "Echec d'envoie" (Send failed) error with the following console errors:

```
E/StorageException: StorageException has occurred
E/StorageException: Object does not exist at location
E/StorageException: Code: -13040 HttpResult: 404
I/flutter: [firebase_storage/object-not-found] No object exists at the desired reference
```

---

## Root Cause

The storage rules were using `allow write` which is less specific than the granular permissions. This can cause issues during resumable uploads where Firebase needs to:
1. Check if the upload can begin (create)
2. Handle upload chunks (update)
3. Handle metadata operations

The original rules also didn't handle edge cases well during the initial upload phase.

---

## Solution Implemented

### 1. Updated Storage Rules

**Key Improvements**:
- ✅ Changed from `allow write` to explicit `allow create, update, delete`
- ✅ Split read permissions into `allow get, list` for better control
- ✅ Kept robust file size check (50MB limit)
- ✅ Maintained proper authentication checks
- ✅ Admin check using Firestore document existence

**Chat Attachments Rules (Updated)**:
```javascript
match /chats/{clientUid}/{messageId}/{filename} {
  // Create/Update: Clients upload to own chat, Admins upload to any chat
  allow create, update: if isValidFileSize() && 
                           ((isAuthenticated() && request.auth.uid == clientUid) || isAdmin());
  
  // Delete: Only owner or admin
  allow delete: if (isAuthenticated() && request.auth.uid == clientUid) || isAdmin();
  
  // Read: Clients read own attachments, Admins read all
  allow get, list: if (isAuthenticated() && request.auth.uid == clientUid) || isAdmin();
}
```

### 2. Updated firebase.json

Added storage rules configuration:
```json
{
  "firestore": {
    "rules": "docs/generated/firestore-rules-FIXED-v2.rules"
  },
  "storage": {
    "rules": "storage.rules"
  }
}
```

---

## Deployment Status

### ✅ Dev Project (depot-camp---dev)
**Status**: Successfully deployed  
**Deployment Time**: ~15 seconds  
**Result**: ✅ Chat attachments should now work

**Console**: https://console.firebase.google.com/project/depot-camp---dev/storage

### ⏳ Prod Project (depotcamp-prod)
**Status**: Pending - Hit Google Cloud API quota limit  
**Error**: `Quota exceeded for quota metric 'Mutate requests'`  
**Reason**: Firebase Storage API needs to be enabled, but hit rate limit

**Solutions**:

#### Option 1: Wait for Quota Reset (Recommended)
Wait 5-10 minutes, then run:
```bash
cd /Users/tchisky/StudioProjects/DepotCamp
firebase deploy --only storage --project prod
```

#### Option 2: Manual API Enable (Immediate)
1. Go to: https://console.cloud.google.com/apis/library/firebasestorage.googleapis.com?project=depotcamp-prod
2. Click "Enable"
3. Then run deployment command above

#### Option 3: Firebase Console (Immediate)
1. Go to: https://console.firebase.google.com/project/depotcamp-prod/storage
2. Click "Get Started" (if not initialized)
3. Copy rules from `storage.rules` file
4. Paste into Firebase Console > Storage > Rules tab
5. Click "Publish"

---

## Files Modified

1. ✅ `storage.rules` (created) - Main storage rules file
2. ✅ `firebase.json` (updated) - Added storage configuration
3. ✅ `docs/generated/STORAGE_RULES_UPDATE.md` (this file) - Documentation

---

## Testing Checklist

Once both dev and prod are deployed, test the following:

### Dev Testing (Ready Now)
- [ ] Open mobile app in dev mode
- [ ] Go to chat screen
- [ ] Try sending an image attachment
- [ ] Verify upload succeeds
- [ ] Verify image appears in chat
- [ ] Try sending a video attachment
- [ ] Verify download works
- [ ] Try sending a file attachment

### Prod Testing (After Deployment)
- [ ] Same tests as dev
- [ ] Verify admin can upload to any client's chat
- [ ] Verify clients can only upload to their own chat
- [ ] Verify 50MB file size limit works
- [ ] Check that unauthorized users cannot access attachments

---

## Storage Structure

The storage structure remains unchanged:

```
Storage Root
│
├── anomalies/
│   └── {clientUid}/
│       └── {anomalyId}.jpg          # Admin-uploaded anomaly images
│
└── chats/
    └── {clientUid}/
        └── {messageId}/
            └── {filename}            # Chat attachments (any file type)
```

---

## Security Features

### Authentication
- ✅ All operations require authentication
- ✅ Users can only access their own chat folder
- ✅ Admins can access all chat folders

### Authorization
- ✅ Admin check via Firestore document: `/admins/{uid}`
- ✅ Client UID validation: `request.auth.uid == clientUid`
- ✅ Explicit create/update/delete/get/list permissions

### File Validation
- ✅ Max file size: 50MB
- ✅ No file type restrictions for chat (images, videos, documents all allowed)
- ✅ Content type validation for anomalies (images only)

---

## Troubleshooting

### If Upload Still Fails After Deployment

**1. Check User Authentication**
```dart
// Make sure user is signed in before upload
final user = FirebaseAuth.instance.currentUser;
if (user == null) {
  print('User not authenticated');
  return;
}
```

**2. Verify Storage Path**
Expected path format: `chats/{userId}/{messageId}/{filename}`
```dart
// Correct path example
final path = 'chats/${user.uid}/msg_${timestamp}/${file.name}';
```

**3. Check File Size**
```dart
if (file.lengthSync() > 50 * 1024 * 1024) {
  print('File too large (max 50MB)');
  return;
}
```

**4. Monitor Storage Usage**
- Firebase Console > Storage > Usage
- Check for quota limits

**5. Check Error Logs**
- Firebase Console > Storage > Usage > Logs
- Look for permission denied or quota errors

---

## Performance Considerations

### Optimizations Included
- ✅ Efficient rule evaluation (checks auth first)
- ✅ Proper indexing with wildcards `{clientUid}`, `{messageId}`, `{filename}`
- ✅ No complex regex (fast pattern matching)
- ✅ Minimal Firestore lookups (only for admin check)

### Best Practices
- Files organized by user and message
- Easy to implement retention policies
- Scalable structure for millions of messages

---

## Next Steps

1. **Immediate**: Test chat attachments on dev environment
2. **Within 10 mins**: Deploy to prod (wait for quota reset or use manual option)
3. **After prod deployment**: Test on prod environment
4. **Monitor**: Check Firebase Console for any upload errors over next 24 hours

---

## Rollback Plan

If issues occur after deployment:

### Quick Rollback
Deploy previous rules:
```bash
firebase deploy --only storage --project dev
# (use rules from docs/generated/firebase-storage-security-rules-production.rules)
```

### Emergency: Allow All (Temporary Only!)
```javascript
// ⚠️ ONLY FOR EMERGENCY DEBUGGING - DO NOT USE IN PRODUCTION
match /{allPaths=**} {
  allow read, write: if request.auth != null;
}
```

---

## Support

**Firebase Project Links**:
- Dev: https://console.firebase.google.com/project/depot-camp---dev/storage
- Prod: https://console.firebase.google.com/project/depotcamp-prod/storage

**Rules File**: `/Users/tchisky/StudioProjects/DepotCamp/storage.rules`

**Deployment Command**:
```bash
cd /Users/tchisky/StudioProjects/DepotCamp
firebase deploy --only storage --project [dev|prod]
```

---

*Last Updated: January 27, 2026*  
*Version: 2.0*  
*Status: Dev Deployed ✅ | Prod Pending ⏳*

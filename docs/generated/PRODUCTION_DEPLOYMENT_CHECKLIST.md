# Production Deployment Checklist
*Last Updated: December 13, 2024*

> **Important:** This document tracks all changes that need to be applied to the production Firebase project when deploying new features. Keep this updated as you make changes that affect the backend.

---

## Overview

This checklist ensures all backend changes from the **dev** Firebase project are properly deployed to the **prod** Firebase project before releasing new features to production.

---

## 1. Firebase Cloud Functions

### Functions to Deploy

Deploy these functions to production Firebase project:

```bash
# Navigate to functions directory
cd /Users/tchisky/StudioProjects/depotcamp_apis/functions

# Deploy all functions (or deploy individually)
firebase deploy --only functions --project prod
```

### 1.1 Updated Functions

| Function | File | Changes | Priority |
|----------|------|---------|----------|
| `sendMessage` | `sendMessage.js` | Added `chat`, `readByClient`, `readBySupport` flags | **CRITICAL** |
| `notifyClient` | `notifyClient.js` | Added `chat: false`, `readByClient: false`, creates `notificationReadStatus` entry | **CRITICAL** |
| `notifyGroup` | `notifyGroup.js` | Added `chat: false`, creates `notificationReadStatus` entries for all clients | **CRITICAL** |
| `getClientNotifications` | `getClientNotifications.js` | Fetches read status from `notificationReadStatus` collection | **CRITICAL** |

### 1.2 New Functions

| Function | File | Purpose | Priority |
|----------|------|---------|----------|
| `markNotificationReadByClient` | `markNotificationReadByClient.js` | Marks notifications as read | **CRITICAL** |

### Deployment Commands

**Deploy All:**
```bash
firebase deploy --only functions --project prod
```

**Deploy Specific Functions:**
```bash
firebase deploy --only functions:sendMessage --project prod
firebase deploy --only functions:notifyClient --project prod
firebase deploy --only functions:notifyGroup --project prod
firebase deploy --only functions:getClientNotifications --project prod
firebase deploy --only functions:markNotificationReadByClient --project prod
```

**Verification:**
```bash
# List deployed functions
firebase functions:list --project prod

# Check function logs
firebase functions:log --project prod
```

---

## 2. Firestore Database

### 2.1 New Collection Structure

**Collection Name:** `notificationReadStatus`

**Purpose:** Track which notifications have been read by each client

**Document Structure:**

Document ID: `{notificationId}_{clientUid}`

```javascript
{
  read: boolean,              // Whether notification is read
  clientUid: string,          // Client user ID
  notificationId: string,     // Notification ID
  timestamp: Timestamp        // When status was updated
}
```

**Example Document:**

```javascript
// Document ID: abc123_xyz789
{
  read: false,
  clientUid: "xyz789",
  notificationId: "abc123",
  timestamp: Timestamp(2024, 12, 13, 10, 30, 0)
}
```

### 2.2 Index Requirements

**Composite Indexes:**

No additional indexes required - document ID structure handles queries efficiently.

**Single Field Indexes:**

Default indexes are sufficient.

### 2.3 Data Migration

**Note:** No migration needed! Old notifications without read status will default to "read" in the app, preventing them from showing as unread.

---

## 3. Firestore Security Rules

### Update Security Rules

**Location:** Firebase Console → Firestore Database → Rules

**Add These Rules:**

```javascript
// Notification read status - per-client read tracking
match /notificationReadStatus/{docId} {
  // Allow clients to read their own read status
  // Document ID format: {notificationId}_{clientUid}
  allow read: if isAuthenticated() && 
                 docId.matches('.*_' + request.auth.uid + '$');
  
  // Allow clients to update their own read status (when marking as read)
  allow update: if isAuthenticated() && 
                   docId.matches('.*_' + request.auth.uid + '$') &&
                   request.resource.data.clientUid == request.auth.uid;
  
  // Only Cloud Functions can create and delete
  allow create, delete: if false;
}
```

**Full Rules File:**

See [firestore-security-rules-2024-12-13.md](./generated/firestore-security-rules-2024-12-13.md) for complete security rules including this addition.

**Deployment:**

1. Go to Firebase Console
2. Select **prod** project
3. Navigate to Firestore Database → Rules
4. Add the rules above to existing rules
5. Click "Publish"

**Verification:**

Test that:
- Clients can read their own notification status
- Clients can update their own notification status
- Clients cannot read other users' notification status
- Clients cannot create or delete status documents

---

## 4. Firebase Storage

### No Changes Required

Firebase Storage configuration remains unchanged. Existing rules for `/chats/{clientUid}/{messageId}/{filename}` are sufficient.

---

## 5. Environment Configuration

### Update Environment Variables (if any)

**Mobile App:**

No environment-specific configuration needed. The app automatically uses the Firebase project configured in:
- `android/app/google-services.json` (Android)
- `ios/Runner/GoogleService-Info.plist` (iOS)

**Firebase Functions:**

No additional environment variables needed for these features.

---

## 6. Testing in Production

### 6.1 Pre-Deployment Tests (in Dev)

- [x] All Firebase functions deployed to dev
- [x] Security rules applied to dev
- [x] Mobile app tested against dev Firebase
- [x] All features working correctly

### 6.2 Post-Deployment Tests (in Prod)

After deploying to production, test:

#### Notifications

- [ ] Send notification from backoffice to a test client
- [ ] Verify notification appears in app with "Nouveau" label
- [ ] Verify badge count shows correctly in drawer
- [ ] Tap notification → verify it marks as read
- [ ] Verify badge count decreases
- [ ] Send another notification → verify badge updates immediately
- [ ] Check Firestore: verify `notificationReadStatus` document created

#### Chat Messages

- [ ] Send chat message from client to support
- [ ] Verify message appears with blue bubble
- [ ] Verify date header shows correctly
- [ ] Upload an image → verify compact upload UI
- [ ] Cancel upload mid-progress → verify it stops and disappears
- [ ] Complete an upload → verify message appears
- [ ] Tap image → verify preview opens
- [ ] Test share button
- [ ] Test swipe-down to dismiss
- [ ] Test opening a file (PDF, etc.)

#### Backend Functions

- [ ] Check Firebase Functions logs for errors
- [ ] Monitor `notificationReadStatus` collection growth
- [ ] Verify CORS working correctly
- [ ] Check function execution times

### 6.3 Monitoring

**Firebase Console Checks:**

1. **Functions:**
   - Monitor invocation count
   - Check error rate
   - Review execution time

2. **Firestore:**
   - Monitor read/write operations
   - Check `notificationReadStatus` document count
   - Review query performance

3. **Analytics:**
   - Track notification engagement
   - Monitor app crashes
   - Check user retention

---

## 7. Rollback Plan

### If Issues Occur

**Step 1: Identify Issue**
- Check Firebase Functions logs
- Review app crash reports
- Monitor user complaints

**Step 2: Quick Fixes**

If minor issue:
- Hot-fix the affected function
- Deploy fix immediately
- Monitor resolution

**Step 3: Rollback (if needed)**

If critical issue:

```bash
# Rollback functions to previous version
firebase functions:delete markNotificationReadByClient --project prod

# Revert Firestore rules
# (manually in Firebase Console)

# Redeploy old app version
# (through app store channels)
```

**Step 4: Communication**
- Notify users if service interrupted
- Provide ETA for fix
- Document incident

---

## 8. Deployment Schedule

### Recommended Timeline

**Week Before Deployment:**
- [ ] Complete all dev testing
- [ ] Review this checklist
- [ ] Prepare rollback plan
- [ ] Schedule maintenance window (if needed)

**Deployment Day:**

**09:00** - Pre-deployment checks
- [ ] Verify dev environment stable
- [ ] Backup prod Firestore (if possible)
- [ ] Review team availability

**10:00** - Deploy Firebase Functions
- [ ] Deploy all functions
- [ ] Verify deployment success
- [ ] Check function logs

**10:30** - Update Firestore Rules
- [ ] Apply new security rules
- [ ] Test rule enforcement
- [ ] Verify client access

**11:00** - Deploy Mobile App
- [ ] Submit to app stores
- [ ] Monitor approval status

**11:30** - Initial Testing
- [ ] Run post-deployment tests
- [ ] Monitor error logs
- [ ] Check user reports

**12:00** - Monitor
- [ ] Continue monitoring for 24 hours
- [ ] Be ready for quick fixes
- [ ] Document any issues

---

## 9. Success Criteria

Deployment is considered successful when:

✅ All Firebase functions deployed without errors  
✅ Security rules active and working correctly  
✅ Mobile app released to app stores  
✅ Notifications appear with correct read status  
✅ Badge counts update in real-time  
✅ Chat features working (colors, upload, preview)  
✅ No increase in error rates  
✅ User feedback positive  
✅ Performance metrics within acceptable range  

---

## 10. Post-Deployment

### Week 1

- [ ] Monitor error rates daily
- [ ] Review user feedback
- [ ] Check performance metrics
- [ ] Document any issues

### Week 2-4

- [ ] Analyze notification engagement
- [ ] Review Firestore usage patterns
- [ ] Optimize if needed
- [ ] Plan next iteration

---

## 11. Contact Information

### Key Personnel

**Firebase Admin:**
- Email: [admin@depotcamp.com]
- Role: Manage Firebase projects, deploy functions

**Mobile Developer:**
- Email: [dev@depotcamp.com]
- Role: Deploy app updates, fix mobile issues

**Support Team:**
- Email: [support@depotcamp.com]
- Role: Monitor user reports, first response

### Emergency Contacts

- **Firebase Support:** https://firebase.google.com/support
- **On-Call Developer:** [phone number]

---

## 12. Change Log

| Date | Changes | Updated By |
|------|---------|------------|
| 2024-12-13 | Initial production checklist created | AI Assistant |
| | Added notification read status system | |
| | Added chat improvements (colors, grouping, upload) | |
| | Added media viewer features (share, swipe, download) | |
| | Fixed notification sound (playSound, enableVibration) | |
| | Added custom in-app notification with Overlay (no package) | |
| | Added flutter_ringtone_player for notification sound | |
| | Fixed: in-app notification context issue with navigator key | |
| | Removed: in_app_notification package (context issues) | |
| | Removed: app_widget.dart (unused) | |
| | | |

**When to Update This Document:**

Update this checklist whenever you make changes that affect:
- Firebase Cloud Functions
- Firestore structure or security rules
- Firebase Storage configuration
- Environment variables
- API endpoints
- Backend dependencies

---

## 13. Additional Resources

- [Complete Implementation Documentation](./generated/chat-and-notifications-complete-implementation-2024-12-13.md)
- [Firestore Security Rules](./generated/firestore-security-rules-2024-12-13.md)
- [Firebase Functions Guide](./generated/firebase-functions-deployment-guide-2024-12-13.md)
- [Firebase Console - Prod](https://console.firebase.google.com/project/depot-camp---prod)

---

**IMPORTANT REMINDERS:**

1. ⚠️ Always test in dev before deploying to prod
2. ⚠️ Never deploy on Friday or before holidays
3. ⚠️ Keep backups of working configurations
4. ⚠️ Have rollback plan ready
5. ⚠️ Monitor for 24 hours after deployment
6. ⚠️ Update this document as you make changes!

---

**End of Checklist**


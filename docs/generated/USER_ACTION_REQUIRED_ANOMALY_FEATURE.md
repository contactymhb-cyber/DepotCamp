# Action Required - Anomaly Feature Deployment

## Overview

The anomaly feature has been fully implemented in the mobile app and Firebase Functions. To complete the deployment, you need to perform the following actions.

## ✅ Completed (No Action Required)

The following has been implemented and is ready:

- ✅ Mobile app feature (domain, data, presentation layers)
- ✅ Firebase Functions (addAnomaly, updateAnomaly, deleteAnomaly, markAnomalyAsRead)
- ✅ Push notification handling
- ✅ Real-time Firestore listeners
- ✅ Navigation integration
- ✅ Dependency injection setup
- ✅ Documentation (backoffice & mobile app)

## 📋 Actions Required from You

### 1. Deploy Firebase Functions

Navigate to the `depotcamp_apis` directory and deploy the new functions:

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis

# Deploy all functions (includes the new anomaly functions)
firebase deploy --only functions

# Or deploy specific anomaly functions only:
firebase deploy --only functions:addAnomaly,functions:updateAnomaly,functions:deleteAnomaly,functions:markAnomalyAsRead
```

**Expected Output:**
```
✔ functions[addAnomaly(us-central1)] Successful create operation.
✔ functions[updateAnomaly(us-central1)] Successful create operation.
✔ functions[deleteAnomaly(us-central1)] Successful create operation.
✔ functions[markAnomalyAsRead(us-central1)] Successful create operation.
```

### 2. Update Firestore Security Rules

**Location:** Firebase Console > Firestore Database > Rules

**File:** `docs/generated/FIRESTORE_SECURITY_RULES_WITH_ANOMALIES.rules`

**Steps:**
1. Open Firebase Console: https://console.firebase.google.com
2. Select your project
3. Go to Firestore Database > Rules
4. Copy the contents of `FIRESTORE_SECURITY_RULES_WITH_ANOMALIES.rules`
5. Paste into the rules editor
6. Click "Publish"

**What's New:**
- Added `anomalies` collection rules
- Clients can read their own anomalies
- Clients can update only `readByClient` field
- Create/delete only via Cloud Functions

### 3. Update Firebase Storage Rules (If Not Already Configured)

**Location:** Firebase Console > Storage > Rules

Add rule for anomaly images:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    // Existing rules...
    
    // Anomaly images - NEW
    match /anomalies/{clientUid}/{imageId} {
      // Admins can write (upload images)
      allow write: if request.auth != null && 
                      request.auth.token.admin == true;
      
      // Clients can read their own anomaly images
      allow read: if request.auth != null && 
                     request.auth.uid == clientUid;
      
      // Admins can read all anomaly images
      allow read: if request.auth != null && 
                     request.auth.token.admin == true;
    }
  }
}
```

### 4. Build and Deploy Mobile App

Rebuild the mobile app to include the new features:

```bash
cd /Users/tchisky/StudioProjects/DepotCamp

# Clean build
flutter clean

# Get dependencies
flutter pub get

# Build for Android
flutter build apk --release

# Or build for iOS
flutter build ios --release

# Or build for both
flutter build apk --release && flutter build ios --release
```

Distribute the new version to users through your usual channels (Play Store, App Store, Firebase App Distribution, etc.).

### 5. Replace Logo Placeholder

**File:** `lib/anomaly/presentation/screens/anomaly_screen.dart`

**Line 109-113:**

```dart
Image.asset(
  "assets/images/people.png", // ← REPLACE THIS
  height: 120.h,
  width: 120.w,
  fit: BoxFit.contain,
),
```

**Action:**
1. Add your anomaly logo image to `assets/images/`
2. Update the asset path in the code above
3. Update `pubspec.yaml` if needed (though `assets/images/` is likely already included)

**Recommended image specs:**
- Format: PNG with transparency
- Size: 240x240px (for @2x resolution)
- Style: Should match app branding

### 6. Implement Backoffice UI

Follow the guide in:
`/Users/tchisky/StudioProjects/depotcamp_backoffice/ANOMALY_FEATURE_IMPLEMENTATION_GUIDE.md`

**Summary of what to implement:**
- Add "Anomalies" tab to client details page
- Create Add/Edit/Delete anomaly dialogs
- Implement image upload to Firebase Storage
- Call Firebase Functions for anomaly operations
- Display anomalies list with read/unread status

## 🧪 Testing Checklist

After completing the above actions, test the feature:

### Backend Testing

- [ ] Deploy Firebase Functions successfully
- [ ] Test `addAnomaly` function from backoffice
- [ ] Verify notification is sent to client
- [ ] Test `updateAnomaly` function
- [ ] Test `deleteAnomaly` function
- [ ] Test `markAnomalyAsRead` function

### Mobile App Testing

- [ ] Open anomaly screen
- [ ] Verify empty state shows when no anomalies
- [ ] Create anomaly from backoffice
- [ ] Verify push notification received on mobile
- [ ] Click notification → app opens to anomaly screen
- [ ] Verify anomaly appears in list
- [ ] Tap anomaly → marks as read
- [ ] Tap camera icon → image viewer opens
- [ ] Test image zoom in/out
- [ ] Test refresh button (1-3s fake loading)
- [ ] Update anomaly from backoffice → verify real-time update in app
- [ ] Delete anomaly from backoffice → verify removed from app

### Edge Cases

- [ ] Test with 20 anomalies (limit)
- [ ] Try to create 21st anomaly (should fail)
- [ ] Test with client who has no FCM token
- [ ] Test with invalid image URL
- [ ] Test with very long anomaly title
- [ ] Test offline behavior

## 📊 Monitoring

After deployment, monitor:

1. **Firebase Functions Logs:**
   - Check for errors in function execution
   - Monitor function invocation count
   - Check latency metrics

2. **Firestore Usage:**
   - Monitor anomalies collection size
   - Check read/write operations count

3. **Storage Usage:**
   - Monitor anomaly images storage size
   - Check bandwidth usage

4. **Push Notifications:**
   - Monitor notification delivery rate
   - Check for failed notifications

## 🆘 Troubleshooting

### Functions not deploying

**Issue:** `firebase deploy --only functions` fails

**Solution:**
1. Check `functions/package.json` is valid
2. Run `cd functions && npm install` first
3. Verify Firebase CLI is up to date: `npm install -g firebase-tools`
4. Check Firebase project is selected: `firebase use`

### Notifications not working

**Issue:** Clients don't receive notifications

**Solution:**
1. Verify FCM token exists in `fcmTokens` collection
2. Check Firebase Cloud Messaging is enabled in console
3. Review notification permissions on mobile device
4. Check function logs for notification sending errors

### Images not uploading

**Issue:** Image upload fails from backoffice

**Solution:**
1. Check Firebase Storage rules allow admin writes
2. Verify Storage bucket exists and is configured
3. Check image file size (recommend max 5MB)
4. Review browser console for errors

### Rules not updating

**Issue:** Security rules show as unchanged

**Solution:**
1. Wait a few minutes for rules to propagate
2. Clear browser cache
3. Test from incognito/private window
4. Check rules syntax is valid in console

## 📞 Support

If you encounter any issues:

1. Check the documentation:
   - `ANOMALY_FEATURE_IMPLEMENTATION_GUIDE.md` (backoffice)
   - `ANOMALY_FEATURE_MOBILE_APP_IMPLEMENTATION.md` (mobile)

2. Review Firebase Console logs:
   - Functions logs
   - Firestore logs
   - Storage logs

3. Check mobile app console logs

4. If issues persist, document:
   - What you did
   - Expected behavior
   - Actual behavior
   - Error messages
   - Screenshots if applicable

## ✅ Completion Checklist

Mark off each item as you complete it:

- [ ] Firebase Functions deployed
- [ ] Firestore rules updated
- [ ] Storage rules updated
- [ ] Mobile app rebuilt and deployed
- [ ] Logo placeholder replaced
- [ ] Backoffice UI implemented
- [ ] Testing completed (all checklist items passed)
- [ ] Monitoring set up
- [ ] Feature announced to users

## 🎉 Success!

Once all actions are completed and testing passes, the anomaly feature will be fully operational!

Users will be able to:
- Receive instant notifications of new anomalies
- View anomaly details and images
- Track read/unread status
- Stay informed about their vehicle's condition

Admins will be able to:
- Document vehicle anomalies efficiently
- Communicate issues to clients instantly
- Track client acknowledgment
- Manage up to 20 anomalies per client

---

**Estimated Time:** 2-4 hours (including testing)

**Priority:** High (core feature for client communication)

**Status:** Ready for deployment 🚀

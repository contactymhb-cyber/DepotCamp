# Firebase Storage Rules - Quick Deployment Guide

**Date:** 2026-01-10  
**Status:** Ready for Production ✅

---

## 🚀 Quick Deploy (5 Minutes)

### Option 1: Deploy via Firebase Console (Recommended)

1. **Open Firebase Console**
   - Go to: https://console.firebase.google.com
   - Select project: **DepotCamp**

2. **Navigate to Storage Rules**
   - Click **Storage** in left sidebar
   - Click **Rules** tab

3. **Copy & Paste Rules**
   - Open file: `/Users/tchisky/StudioProjects/DepotCamp/docs/generated/firebase-storage-security-rules-production.rules`
   - Copy entire contents
   - Paste into Firebase Console editor

4. **Publish**
   - Click **Publish** button
   - Confirm deployment

5. **Verify**
   - Check that timestamp shows current time
   - Rules should now be active

**Done! ✅**

---

### Option 2: Deploy via Firebase CLI

```bash
# Navigate to project directory
cd /Users/tchisky/StudioProjects/DepotCamp

# Update firebase.json (if needed)
# Add this to firebase.json:
{
  "storage": {
    "rules": "docs/generated/firebase-storage-security-rules-production.rules"
  }
}

# Deploy
firebase deploy --only storage

# Verify
firebase storage:get
```

**Done! ✅**

---

## 📋 What These Rules Do

### ✅ **Anomalies** (`anomalies/{clientUid}/{imageId}`)

- **Who can upload:** Admins only
- **Who can read:** Client (own images) + Admins (all images)
- **File types:** Images only (.jpg, .png, .gif, etc.)
- **Max size:** 50MB

### ✅ **Chat Attachments** (`chats/{clientUid}/{messageId}/{filename}`)

- **Who can upload:** Clients (own chat) + Admins (any chat)
- **Who can read:** Clients (own chat) + Admins (all chats)
- **File types:** Images, videos, documents, any file
- **Max size:** 50MB

### ✅ **Admin Authorization**

- Admins are identified by checking if their UID exists in the `admins` Firestore collection
- **No custom claims used** (different from typical Firebase setups)

---

## ⚠️ Important: Firestore Rules Requirement

For the storage rules to work, your Firestore rules **must** allow reading the `admins` collection.

**Verify this is in your Firestore rules:**

```javascript
match /admins/{adminId} {
  allow read: if request.auth != null && request.auth.uid == adminId;
}
```

If this rule is missing, admin uploads will fail with "permission denied" errors.

---

## 🧪 Quick Test After Deployment

### Test 1: Admin Upload Anomaly (Should Work ✅)

```dart
// As admin user
await FirebaseStorage.instance
  .ref('anomalies/testClient123/test.jpg')
  .putFile(imageFile);
```

**Expected:** Upload succeeds

---

### Test 2: Client Read Own Anomaly (Should Work ✅)

```dart
// As client (UID = testClient123)
final url = await FirebaseStorage.instance
  .ref('anomalies/testClient123/test.jpg')
  .getDownloadURL();
```

**Expected:** Returns download URL

---

### Test 3: Client Upload Anomaly (Should Fail ❌)

```dart
// As client
await FirebaseStorage.instance
  .ref('anomalies/testClient123/test2.jpg')
  .putFile(imageFile);
```

**Expected:** Permission denied (only admins can upload anomalies)

---

### Test 4: Client Upload Chat Attachment (Should Work ✅)

```dart
// As client (UID = testClient123)
await FirebaseStorage.instance
  .ref('chats/testClient123/msg456/photo.jpg')
  .putFile(imageFile);
```

**Expected:** Upload succeeds

---

## 🔍 Troubleshooting

### Issue: Admin Cannot Upload Anomaly Images

**Check:**
1. Admin UID exists as document in `admins` Firestore collection?
2. Firestore rules allow reading `admins` collection?
3. File is an image (not PDF or other)?
4. File is under 50MB?

**Fix:**
```dart
// Verify admin document exists
await FirebaseFirestore.instance
  .collection('admins')
  .doc(adminUid)
  .set({'email': 'admin@example.com'});
```

---

### Issue: Client Cannot Read Own Anomaly

**Check:**
1. Client UID matches the `{clientUid}` in the path?
2. Client is authenticated?
3. File exists at that path?

**Fix:**
```dart
// Verify UID matches
final currentUid = FirebaseAuth.instance.currentUser!.uid;
final imagePath = 'anomalies/$currentUid/image.jpg'; // UID must match!
```

---

### Issue: Chat Upload Fails

**Check:**
1. Client uploading to their own folder? (`chats/{theirOwnUid}/...`)
2. File under 50MB?
3. User authenticated?

**Fix:**
```dart
// Use authenticated user's UID
final uid = FirebaseAuth.instance.currentUser!.uid;
final path = 'chats/$uid/msg123/file.jpg'; // Correct
// NOT: 'chats/someOtherUid/msg123/file.jpg' ❌
```

---

## 📚 Full Documentation

For comprehensive documentation, see:

**File:** `/Users/tchisky/StudioProjects/DepotCamp/docs/generated/FIREBASE_STORAGE_RULES_DOCUMENTATION.md`

**Includes:**
- Complete rules explanation
- Access control matrices
- All test cases
- Detailed troubleshooting
- Security considerations

---

## ✅ Deployment Checklist

- [ ] Rules file reviewed
- [ ] Deployed to Firebase (Console or CLI)
- [ ] Verified deployment timestamp
- [ ] Tested admin anomaly upload
- [ ] Tested client anomaly read
- [ ] Tested chat attachment upload
- [ ] Monitored logs for errors
- [ ] Documented any issues

---

## 📞 Support

If you encounter issues after deployment:

1. Check Firebase Console → Storage → Usage for errors
2. Review Cloud Functions logs (if storage triggered by functions)
3. Enable debug logging in your app
4. Refer to full documentation (see above)

---

**Last Updated:** 2026-01-10  
**Status:** Production Ready ✅  
**Project:** DepotCamp


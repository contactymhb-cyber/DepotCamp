# Firebase Storage Security Rules - Production Documentation

**Date:** 2026-01-10  
**Project:** DepotCamp  
**Type:** Security Configuration  
**Status:** Production Ready ✅

---

## Overview

This document provides comprehensive documentation for the Firebase Storage security rules for the DepotCamp project. These rules control access to files stored in Firebase Storage, including anomaly images and chat attachments.

---

## Table of Contents

1. [Storage Structure](#storage-structure)
2. [Authorization Model](#authorization-model)
3. [Helper Functions](#helper-functions)
4. [Anomalies Storage Rules](#anomalies-storage-rules)
5. [Chat Attachments Storage Rules](#chat-attachments-storage-rules)
6. [Security Considerations](#security-considerations)
7. [Testing Guide](#testing-guide)
8. [Deployment Instructions](#deployment-instructions)
9. [Troubleshooting](#troubleshooting)

---

## Storage Structure

The Firebase Storage is organized into the following structure:

```
/
├── anomalies/
│   └── {clientUid}/
│       └── {anomalyId}.jpg          # Anomaly images
│
└── chats/
    └── {clientUid}/
        └── {messageId}/
            ├── image.jpg            # Chat image attachments
            ├── video.mp4            # Chat video attachments
            ├── thumbnail_xyz.jpg    # Video thumbnails
            └── document.pdf         # Chat file attachments
```

### Path Descriptions

#### 1. Anomalies Path: `anomalies/{clientUid}/{imageId}`

- **Purpose:** Store vehicle anomaly images detected by admins
- **Uploaded by:** Admins only (from backoffice Flutter app)
- **File types:** Images only (.jpg, .png, .gif, etc.)
- **Read access:** Client (own images) + Admins (all images)
- **Max files per client:** 20 (enforced in Cloud Functions)
- **File size limit:** 50MB

#### 2. Chat Attachments Path: `chats/{clientUid}/{messageId}/{filename}`

- **Purpose:** Store chat message attachments between clients and support
- **Uploaded by:** Clients (mobile app) + Admins (backoffice)
- **File types:** Images, videos, documents, any file type
- **Read access:** Client (own attachments) + Admins (all attachments)
- **File size limit:** 50MB

---

## Authorization Model

### Admin Identification

**Important:** Unlike typical Firebase implementations, this project does **NOT** use custom claims to identify admins.

Instead, admins are identified by checking if their UID exists as a document in the `admins` Firestore collection:

```javascript
function isAdmin() {
  return request.auth != null &&
    firestore.exists(/databases/(default)/documents/admins/$(request.auth.uid));
}
```

**How it works:**
1. User authenticates with Firebase Auth
2. Storage rules query Firestore to check if `/admins/{uid}` document exists
3. If document exists → User is admin
4. If document doesn't exist → User is regular client

**Performance Consideration:**  
The `firestore.exists()` call in storage rules does count toward Firestore reads, but is cached for the duration of the request. This is negligible for most use cases.

### User Roles

| Role | Identification | Capabilities |
|------|----------------|--------------|
| **Admin** | Document exists in `admins` collection | - Upload/delete anomaly images<br>- Upload to any chat<br>- Read all files |
| **Client** | Authenticated user (not in admins) | - Upload to own chat<br>- Read own anomaly images<br>- Read own chat attachments |
| **Unauthenticated** | No `request.auth` | No access to any files |

---

## Helper Functions

The storage rules use the following helper functions:

### 1. `isAdmin()`

**Purpose:** Check if the authenticated user is an admin

```javascript
function isAdmin() {
  return request.auth != null &&
    firestore.exists(/databases/(default)/documents/admins/$(request.auth.uid));
}
```

**Returns:** `true` if user's UID exists in the `admins` Firestore collection

---

### 2. `isAuthenticated()`

**Purpose:** Check if the user is authenticated

```javascript
function isAuthenticated() {
  return request.auth != null;
}
```

**Returns:** `true` if user has a valid Firebase Auth token

---

### 3. `isValidFileSize()`

**Purpose:** Enforce 50MB file size limit

```javascript
function isValidFileSize() {
  return request.resource.size <= 50 * 1024 * 1024;
}
```

**Returns:** `true` if file size is ≤ 50MB

---

### 4. `isImage()`

**Purpose:** Check if the file is an image

```javascript
function isImage() {
  return request.resource.contentType.matches('image/.*');
}
```

**Returns:** `true` if content type starts with `image/`

**Supported formats:** JPEG, PNG, GIF, WebP, etc.

---

### 5. `isVideo()`

**Purpose:** Check if the file is a video

```javascript
function isVideo() {
  return request.resource.contentType.matches('video/.*');
}
```

**Returns:** `true` if content type starts with `video/`

**Supported formats:** MP4, MOV, AVI, etc.

---

## Anomalies Storage Rules

### Path Pattern

```
anomalies/{clientUid}/{imageId}
```

### Rules

```javascript
match /anomalies/{clientUid}/{imageId} {
  // Admins can write (create, update, delete) anomaly images
  allow write: if isAdmin() && isImage() && isValidFileSize();
  
  // Clients can read their own anomaly images
  allow read: if isAuthenticated() && request.auth.uid == clientUid;
  
  // Admins can read all anomaly images
  allow read: if isAdmin();
}
```

### Access Matrix

| Action | Client (Own) | Client (Other) | Admin | Unauthenticated |
|--------|--------------|----------------|-------|-----------------|
| **Upload** | ❌ | ❌ | ✅ (images only) | ❌ |
| **Read** | ✅ | ❌ | ✅ | ❌ |
| **Update** | ❌ | ❌ | ✅ (images only) | ❌ |
| **Delete** | ❌ | ❌ | ✅ | ❌ |

### Validation Rules

| Validation | Description |
|------------|-------------|
| **Authentication** | User must be authenticated |
| **Admin check** | Only admins can upload/delete |
| **Content type** | Must be an image (image/*) |
| **File size** | Must be ≤ 50MB |
| **Path ownership** | Clients can only read their own files |

### Example Usage

#### Upload Anomaly Image (Admin - Backoffice)

```dart
// From depotcamp_backoffice/lib/ui/widgets/dialog_add_anomaly.dart
final remotePath = 'anomalies/${widget.client.id}/$anomalyId.jpg';

final imageUrl = await _storageService.uploadBytes(
  bytes: _imageBytes!,
  remotePath: remotePath,
  fileName: _imageName!,
  onProgress: (progress) {
    setState(() => _uploadProgress = progress);
  },
);
```

✅ **Allowed:** Admin uploading to `anomalies/clientUid123/anomaly456.jpg`  
❌ **Denied:** Client trying to upload to `anomalies/clientUid123/anomaly789.jpg`

#### Read Anomaly Image (Client - Mobile App)

```dart
// From mobile app - reading image URL from Firestore
final anomalyImageUrl = anomaly.imageUrl; // Firebase Storage URL
// Client can load this image if it's in their own folder
```

✅ **Allowed:** Client reading `anomalies/clientUid123/anomaly456.jpg` (own UID)  
❌ **Denied:** Client reading `anomalies/otherClientUid/anomaly999.jpg` (other client's UID)

---

## Chat Attachments Storage Rules

### Path Pattern

```
chats/{clientUid}/{messageId}/{filename}
```

### Rules

```javascript
match /chats/{clientUid}/{messageId}/{filename} {
  // Write: Clients can upload to own chat, Admins to any chat
  allow write: if isValidFileSize() && 
                  ((isAuthenticated() && request.auth.uid == clientUid) || isAdmin());
  
  // Read: Clients can read own attachments, Admins can read all
  allow read: if (isAuthenticated() && request.auth.uid == clientUid) || isAdmin();
}
```

### Access Matrix

| Action | Client (Own) | Client (Other) | Admin | Unauthenticated |
|--------|--------------|----------------|-------|-----------------|
| **Upload** | ✅ (≤50MB) | ❌ | ✅ (≤50MB) | ❌ |
| **Read** | ✅ | ❌ | ✅ | ❌ |
| **Update** | ✅ (≤50MB) | ❌ | ✅ (≤50MB) | ❌ |
| **Delete** | ✅ | ❌ | ✅ | ❌ |

### Validation Rules

| Validation | Description |
|------------|-------------|
| **Authentication** | User must be authenticated |
| **Path ownership** | Clients can only access their own chat folder |
| **Admin access** | Admins can access any chat folder |
| **File size** | Must be ≤ 50MB |
| **Content type** | No restrictions (images, videos, documents, etc.) |

### Supported File Types

| Type | Extensions | Use Case |
|------|-----------|----------|
| **Images** | .jpg, .jpeg, .png, .gif, .webp | Photo messages |
| **Videos** | .mp4, .mov, .avi, .webm | Video messages |
| **Thumbnails** | .jpg, .png | Video preview thumbnails |
| **Documents** | .pdf, .doc, .docx, .txt | File attachments |
| **Other** | Any | General file sharing |

### Example Usage

#### Upload Chat Image (Client - Mobile App)

```dart
// Mobile app uploading chat image
final remotePath = 'chats/$clientUid/$messageId/photo.jpg';

await storageRef.child(remotePath).putFile(imageFile);
```

✅ **Allowed:** Client uploading to `chats/clientUid123/msg456/photo.jpg` (own UID)  
❌ **Denied:** Client uploading to `chats/otherClientUid/msg456/photo.jpg` (other client's UID)

#### Upload Chat Attachment (Admin - Backoffice)

```dart
// From depotcamp_backoffice/lib/state/client/client_cubit.dart
final remotePath = 'chats/$clientUid/$messageId/${attachment.fileName}';

downloadUrl = await _storageService.uploadBytes(
  bytes: attachment.bytes,
  remotePath: remotePath,
  fileName: attachment.fileName,
  onProgress: (progress) => /* ... */,
);
```

✅ **Allowed:** Admin uploading to any client's chat folder  
✅ **Allowed:** Admin uploading to `chats/anyClientUid/msg789/document.pdf`

#### Upload Video Thumbnail (Backoffice)

```dart
// From depotcamp_backoffice - uploading video thumbnail
final thumbnailPath = 'chats/$clientUid/$messageId/thumbnail_$messageId.jpg';

final thumbnailUrl = await _storageService.uploadBytes(
  bytes: thumbnailBytes,
  remotePath: thumbnailPath,
  fileName: 'thumbnail.jpg',
  onProgress: (progress) => /* ... */,
);
```

✅ **Allowed:** Thumbnail saved in same folder as video

---

## Security Considerations

### 1. Firestore-Based Admin Check

**Pros:**
- ✅ No need to manage custom claims
- ✅ Easy to add/remove admins (just add/delete Firestore document)
- ✅ Immediate effect (no token refresh required)

**Cons:**
- ⚠️ Slightly more expensive (Firestore read on each authorization check)
- ⚠️ Requires Firestore to be accessible for storage rules to work

**Best Practice:** Ensure Firestore rules allow reading from the `admins` collection:

```javascript
match /admins/{adminId} {
  allow read: if request.auth != null && request.auth.uid == adminId;
}
```

### 2. File Size Limit

The 50MB limit is enforced at the storage level. This prevents:
- ❌ Excessive storage costs
- ❌ Long upload times
- ❌ Client app crashes from large files

**For larger files:** Consider implementing chunked uploads or using Firebase Storage emulator for testing.

### 3. Content Type Validation

**Anomalies:** Strict validation (images only) prevents malicious file uploads disguised as images.

**Chat Attachments:** No content type restriction allows flexibility for document sharing, but be aware of:
- Potential security risks (executable files, scripts)
- Consider scanning files server-side for malware
- Educate users not to open suspicious files

### 4. Path-Based Authorization

The rules use path parameters (`{clientUid}`) to enforce ownership. This is secure because:
- ✅ Clients cannot manipulate the path in storage rules
- ✅ Rules are evaluated server-side
- ✅ `request.auth.uid` is tamper-proof (from Firebase Auth token)

### 5. Default Deny Rule

```javascript
match /{allPaths=**} {
  allow read, write: if false;
}
```

This catches any paths not explicitly defined and denies access. This is a security best practice.

---

## Testing Guide

### Prerequisites

1. Firebase project with Storage and Firestore enabled
2. Test users:
   - Admin user (UID exists in `admins` collection)
   - Regular client user (authenticated, not in `admins`)
   - Unauthenticated request

### Test Cases

#### Test 1: Admin Upload Anomaly Image

**Setup:**
- Authenticate as admin user
- Prepare a valid image file (< 50MB)

**Action:**
```dart
await storage.ref('anomalies/client123/anomaly456.jpg').putFile(imageFile);
```

**Expected Result:** ✅ Upload succeeds

---

#### Test 2: Admin Upload Non-Image to Anomalies

**Setup:**
- Authenticate as admin user
- Prepare a PDF file

**Action:**
```dart
await storage.ref('anomalies/client123/document.pdf').putFile(pdfFile);
```

**Expected Result:** ❌ Upload fails (content type not image)

---

#### Test 3: Client Upload Anomaly Image

**Setup:**
- Authenticate as regular client
- Prepare a valid image file

**Action:**
```dart
await storage.ref('anomalies/client123/anomaly789.jpg').putFile(imageFile);
```

**Expected Result:** ❌ Upload fails (only admins can write)

---

#### Test 4: Client Read Own Anomaly

**Setup:**
- Authenticate as client (UID = client123)
- Anomaly image exists at `anomalies/client123/anomaly456.jpg`

**Action:**
```dart
final url = await storage.ref('anomalies/client123/anomaly456.jpg').getDownloadURL();
```

**Expected Result:** ✅ Read succeeds

---

#### Test 5: Client Read Other Client's Anomaly

**Setup:**
- Authenticate as client (UID = client123)
- Anomaly image exists at `anomalies/otherClient456/anomaly789.jpg`

**Action:**
```dart
final url = await storage.ref('anomalies/otherClient456/anomaly789.jpg').getDownloadURL();
```

**Expected Result:** ❌ Read fails (can only read own anomalies)

---

#### Test 6: Client Upload Chat Attachment

**Setup:**
- Authenticate as client (UID = client123)
- Prepare any file (image, video, or document) < 50MB

**Action:**
```dart
await storage.ref('chats/client123/msg456/photo.jpg').putFile(file);
```

**Expected Result:** ✅ Upload succeeds

---

#### Test 7: Client Upload to Other Client's Chat

**Setup:**
- Authenticate as client (UID = client123)
- Try uploading to another client's chat folder

**Action:**
```dart
await storage.ref('chats/otherClient456/msg789/photo.jpg').putFile(file);
```

**Expected Result:** ❌ Upload fails (can only write to own chat)

---

#### Test 8: Admin Upload to Any Chat

**Setup:**
- Authenticate as admin
- Prepare any file < 50MB

**Action:**
```dart
await storage.ref('chats/anyClient123/msg456/document.pdf').putFile(file);
```

**Expected Result:** ✅ Upload succeeds

---

#### Test 9: Admin Read All Chat Attachments

**Setup:**
- Authenticate as admin
- Chat attachment exists at `chats/client123/msg456/photo.jpg`

**Action:**
```dart
final url = await storage.ref('chats/client123/msg456/photo.jpg').getDownloadURL();
```

**Expected Result:** ✅ Read succeeds

---

#### Test 10: File Size Limit Enforcement

**Setup:**
- Authenticate as client or admin
- Prepare a file > 50MB

**Action:**
```dart
await storage.ref('chats/client123/msg456/largefile.mp4').putFile(largeFile);
```

**Expected Result:** ❌ Upload fails (exceeds 50MB limit)

---

#### Test 11: Unauthenticated Access

**Setup:**
- No authentication

**Action:**
```dart
await storage.ref('anomalies/client123/anomaly456.jpg').getDownloadURL();
```

**Expected Result:** ❌ Access denied

---

### Testing with Firebase Emulator

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Initialize emulator
firebase init emulators

# Start emulator
firebase emulators:start

# Run tests against emulator
# Use Firebase Emulator Suite UI at http://localhost:4000
```

---

## Deployment Instructions

### Step 1: Review the Rules File

Open the file:
```
/Users/tchisky/StudioProjects/DepotCamp/docs/generated/firebase-storage-security-rules-production.rules
```

### Step 2: Deploy via Firebase Console (Recommended for Production)

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: **DepotCamp**
3. Navigate to **Storage** → **Rules** tab
4. Copy the contents of `firebase-storage-security-rules-production.rules`
5. Paste into the Firebase Console editor
6. Click **Publish**

### Step 3: Deploy via Firebase CLI (Alternative)

```bash
# Navigate to project directory
cd /Users/tchisky/StudioProjects/DepotCamp

# Login to Firebase
firebase login

# Deploy storage rules only
firebase deploy --only storage
```

**Note:** Ensure your `firebase.json` is configured:

```json
{
  "storage": {
    "rules": "docs/generated/firebase-storage-security-rules-production.rules"
  }
}
```

### Step 4: Verify Deployment

After deployment, verify the rules are active:

1. Check Firebase Console → Storage → Rules
2. Verify the timestamp shows the latest deployment
3. Run test cases to confirm rules are working

### Step 5: Monitor for Errors

Watch for permission denied errors in:
- Firebase Console → Storage → Usage
- App error logs (Crashlytics)
- Cloud Functions logs (if storage operations are triggered)

---

## Troubleshooting

### Issue 1: Admin Cannot Upload Anomaly Images

**Symptoms:**
- Admin receives permission denied error
- Upload fails despite being authenticated as admin

**Possible Causes:**
1. Admin UID not in `admins` Firestore collection
2. Firestore rules blocking `admins` collection read
3. Invalid file type (not an image)
4. File exceeds 50MB

**Solutions:**
```dart
// 1. Verify admin document exists
final adminDoc = await FirebaseFirestore.instance
  .collection('admins')
  .doc(adminUid)
  .get();
print('Admin exists: ${adminDoc.exists}');

// 2. Check Firestore rules allow reading admins collection
// In firestore.rules:
match /admins/{adminId} {
  allow read: if request.auth != null && request.auth.uid == adminId;
}

// 3. Verify file content type
print('Content type: ${file.mimeType}'); // Should be image/*

// 4. Check file size
print('File size: ${file.size} bytes'); // Should be <= 50MB
```

---

### Issue 2: Client Cannot Read Own Anomaly Images

**Symptoms:**
- Client receives 403 permission denied when loading anomaly image
- Image URL is valid but inaccessible

**Possible Causes:**
1. `clientUid` in path doesn't match authenticated user's UID
2. Client is not authenticated
3. Image doesn't exist at that path

**Solutions:**
```dart
// 1. Verify UID matches
final currentUid = FirebaseAuth.instance.currentUser?.uid;
final imageUid = // Extract from image path: anomalies/THIS_UID/image.jpg
print('Current UID: $currentUid');
print('Image UID: $imageUid');
// These must match!

// 2. Verify authentication
final user = FirebaseAuth.instance.currentUser;
print('User authenticated: ${user != null}');

// 3. Check if file exists
try {
  final ref = FirebaseStorage.instance.ref(imagePath);
  final metadata = await ref.getMetadata();
  print('File exists: ${metadata.name}');
} catch (e) {
  print('File not found: $e');
}
```

---

### Issue 3: Chat Attachment Upload Fails

**Symptoms:**
- Client or admin cannot upload chat attachment
- Error: Permission denied

**Possible Causes:**
1. Client trying to upload to another client's chat folder
2. File exceeds 50MB
3. User not authenticated
4. Path format incorrect

**Solutions:**
```dart
// 1. Verify path ownership
final currentUid = FirebaseAuth.instance.currentUser!.uid;
final chatPath = 'chats/$currentUid/msgId/file.jpg'; // Must match current UID

// 2. Check file size
if (file.size > 50 * 1024 * 1024) {
  print('ERROR: File too large (${file.size} bytes)');
  // Compress or reject file
}

// 3. Verify authentication
final isAuthenticated = FirebaseAuth.instance.currentUser != null;
print('Authenticated: $isAuthenticated');

// 4. Verify path format
// Correct: chats/{clientUid}/{messageId}/{filename}
// Wrong: chats/{filename}
```

---

### Issue 4: "Firestore document does not exist" Error

**Symptoms:**
- Storage rules fail with error about Firestore document not found
- Admin check failing

**Possible Causes:**
1. Firestore rules don't allow reading `admins` collection
2. Admin document doesn't exist in Firestore
3. Firestore path incorrect in storage rules

**Solutions:**
```javascript
// 1. Update Firestore rules to allow admin lookup
// In firestore.rules:
match /admins/{adminId} {
  allow read: if request.auth != null && request.auth.uid == adminId;
  // OR allow read: if request.auth != null; // Less restrictive
}

// 2. Verify admin document exists
await FirebaseFirestore.instance
  .collection('admins')
  .doc(adminUid)
  .set({
    email: 'admin@example.com',
    createdAt: FieldValue.serverTimestamp(),
  });

// 3. Verify storage rules path
// Correct: /databases/(default)/documents/admins/$(request.auth.uid)
// Wrong: /databases/default/documents/admins/$(request.auth.uid)
```

---

### Issue 5: Rules Updated But Not Working

**Symptoms:**
- Deployed new rules via Firebase Console
- Rules still behaving like old version

**Possible Causes:**
1. Rules not actually deployed
2. Browser caching old rules
3. Using emulator instead of production

**Solutions:**
```bash
# 1. Verify rules are deployed
firebase storage:get

# 2. Clear browser cache
# Chrome: Ctrl+Shift+Delete → Clear cached images and files

# 3. Check environment
print('Using emulator: ${Firebase.apps.first.options.storageBucket.contains("localhost")}');

# 4. Force refresh rules
firebase deploy --only storage --force
```

---

### Issue 6: Large File Upload Slow or Fails

**Symptoms:**
- File upload takes very long time
- Upload fails midway through
- File is close to 50MB limit

**Solutions:**
```dart
// 1. Implement upload progress tracking
final uploadTask = storageRef.putFile(file);
uploadTask.snapshotEvents.listen((snapshot) {
  final progress = snapshot.bytesTransferred / snapshot.totalBytes;
  print('Upload progress: ${(progress * 100).toStringAsFixed(1)}%');
});

// 2. Compress large files before upload
// For images:
import 'package:image/image.dart' as img;
final compressedImage = img.encodeJpg(originalImage, quality: 85);

// For videos:
// Use video_compress package or server-side compression

// 3. Implement retry logic
int retries = 0;
while (retries < 3) {
  try {
    await storageRef.putFile(file);
    break; // Success
  } catch (e) {
    retries++;
    await Future.delayed(Duration(seconds: 2 * retries));
  }
}
```

---

## Summary

### Key Features

- ✅ **Admin authorization via Firestore** (no custom claims)
- ✅ **Path-based ownership** (clients can only access their own files)
- ✅ **50MB file size limit** (prevents excessive storage costs)
- ✅ **Content type validation for anomalies** (images only)
- ✅ **Flexible chat attachments** (images, videos, documents)
- ✅ **Admin access to all files** (for support and management)
- ✅ **Default deny rule** (secure by default)

### Storage Paths

| Path | Purpose | Uploaded By | Read Access | Write Access |
|------|---------|-------------|-------------|--------------|
| `anomalies/{clientUid}/{imageId}` | Anomaly images | Admins | Client (own) + Admins | Admins |
| `chats/{clientUid}/{messageId}/{filename}` | Chat attachments | Clients + Admins | Client (own) + Admins | Client (own) + Admins |

### File Size Limits

- **All files:** 50MB maximum
- **Enforced at:** Storage rules level
- **Applies to:** Anomalies and chat attachments

### Content Type Restrictions

- **Anomalies:** Images only (image/*)
- **Chat attachments:** No restrictions

---

## Related Documentation

- **Firestore Rules:** `/docs/generated/FIRESTORE_SECURITY_RULES_WITH_ANOMALIES.rules`
- **Anomaly Feature:** `/docs/generated/ANOMALY_FEATURE_IMPLEMENTATION_SUMMARY.md`
- **Chat Attachments:** `/docs/backend/chat-attachments-api-changes.md`

---

## Deployment Checklist

- [ ] Review storage rules file
- [ ] Test rules with emulator (optional)
- [ ] Deploy to Firebase Console or via CLI
- [ ] Verify deployment timestamp in console
- [ ] Run manual tests (admin upload, client read, etc.)
- [ ] Monitor error logs for 24 hours
- [ ] Document any issues or adjustments

---

*Rules last updated: 2026-01-10*  
*Documented by: AI Assistant*  
*Project: DepotCamp*


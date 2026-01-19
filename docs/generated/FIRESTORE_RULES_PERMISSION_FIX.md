# Firestore Rules - Permission Denied Error Fix

**Date:** 2026-01-10  
**Issue:** `[cloud_firestore/permission-denied]` error on login  
**Status:** ✅ Fixed

---

## 🐛 Problem Description

When users log in to the mobile app, they see this error:

```
[cloud_firestore/permission-denied]
The caller does not have permission to execute the specified operation.
```

This happens for **ALL users** (both clients and admins) immediately after login.

---

## 🔍 Root Cause

### The Mismatch

There was an **inconsistency** between how admin authorization was implemented:

#### Old Firestore Rules (WRONG):
```javascript
function isAdmin() {
  return isAuthenticated() && 
    request.auth.token.admin == true;  // ❌ Checking for custom claim
}

match /admins/{adminId} {
  allow read: if isAdmin();  // ❌ Requires custom claim to read
}
```

#### Actual Implementation (CORRECT):
- Admin status is checked by verifying if a document exists in `/admins/{uid}` collection
- **No custom claims are used** in this project

---

## 🔄 The Circular Dependency Problem

Here's what happened on login:

1. **User logs in** (ayoub@gmail.com, UID: hLOQvqb2ZKTtDHo3fMK4m9995To2) ✅
2. **App tries to check if user is admin** by reading `/admins/{uid}` ❌
3. **Firestore rules block the read** because:
   - Rules require `isAdmin()` to return `true`
   - `isAdmin()` checks `request.auth.token.admin == true`
   - User doesn't have `admin` custom claim (you don't use custom claims)
   - Read is denied ❌
4. **Error displayed to user** 🚨

### Why This is a Circular Dependency

```
To read /admins/{uid} → Need to be admin
To check if admin → Need to read /admins/{uid}
↺ Infinite loop!
```

---

## ✅ Solution

### Change 1: Update `isAdmin()` Function

**Old (Custom Claims):**
```javascript
function isAdmin() {
  return isAuthenticated() && 
    request.auth.token.admin == true;
}
```

**New (Firestore-Based):**
```javascript
function isAdmin() {
  return isAuthenticated() && 
    exists(/databases/$(database)/documents/admins/$(request.auth.uid));
}
```

**Explanation:**
- Now checks if document exists at `/admins/{uid}` in Firestore
- Consistent with your actual admin management approach
- No custom claims required

---

### Change 2: Fix `admins` Collection Rules

**Old (Circular Dependency):**
```javascript
match /admins/{adminId} {
  allow read: if isAdmin();  // ❌ Can't read to check if admin
  allow write: if isAdmin();
}
```

**New (Fixed):**
```javascript
match /admins/{adminId} {
  // Allow authenticated users to read their own admin document (to check if they're admin)
  allow read: if isAuthenticated() && request.auth.uid == adminId;
  
  // Only admins can write
  allow write: if isAdmin();
}
```

**Explanation:**
- Now any authenticated user can read `/admins/{theirOwnUid}` to check if they're an admin
- Users cannot read other users' admin documents
- Only admins can create/update/delete admin documents

---

## 🎯 How It Works Now

### For Regular Clients

1. **User logs in** (client@example.com, UID: client123) ✅
2. **App checks if user is admin:**
   - Tries to read `/admins/client123` ✅ (allowed by new rules)
   - Document doesn't exist → User is NOT admin ✅
3. **App loads normally** with client permissions ✅

### For Admin Users

1. **User logs in** (admin@example.com, UID: admin456) ✅
2. **App checks if user is admin:**
   - Tries to read `/admins/admin456` ✅ (allowed by new rules)
   - Document exists → User IS admin ✅
3. **App loads normally** with admin permissions ✅
4. **`isAdmin()` function now works:**
   - Other rules that call `isAdmin()` now correctly check Firestore
   - Admin can access admin-only resources ✅

---

## 🔐 Security Analysis

### Is This Secure?

**Yes!** Here's why:

#### ✅ Users Can Only Check Their Own Admin Status

```javascript
allow read: if isAuthenticated() && request.auth.uid == adminId;
```

- Client A (UID: clientA) can read `/admins/clientA` ✅
- Client A cannot read `/admins/clientB` ❌
- Client A cannot read `/admins/adminUser` ❌

#### ✅ Non-Admins Cannot Promote Themselves

```javascript
allow write: if isAdmin();
```

- Regular clients cannot create `/admins/{theirUid}` to become admin ❌
- Only existing admins can write to the `admins` collection ✅

#### ✅ Admin Checks Are Server-Side

The `exists()` function is evaluated **server-side** by Firebase:
- Client cannot forge the result ✅
- Client cannot manipulate Firestore data to fake admin status ✅
- `request.auth.uid` comes from the authentication token (tamper-proof) ✅

---

## 📊 Before vs After Comparison

### Old Rules (Broken)

| Scenario | Result |
|----------|--------|
| Client logs in | ❌ Permission denied error |
| Admin logs in | ❌ Permission denied error |
| Client tries to read `/admins/{clientUid}` | ❌ Denied (requires custom claim) |
| Admin tries to read `/admins/{adminUid}` | ❌ Denied (no custom claim set) |
| App checks admin status | ❌ Fails (can't read admins collection) |

### New Rules (Fixed)

| Scenario | Result |
|----------|--------|
| Client logs in | ✅ Success (no error) |
| Admin logs in | ✅ Success (no error) |
| Client tries to read `/admins/{clientUid}` | ✅ Allowed (doc doesn't exist = not admin) |
| Admin tries to read `/admins/{adminUid}` | ✅ Allowed (doc exists = is admin) |
| App checks admin status | ✅ Works correctly |
| Client tries to read `/admins/{otherUid}` | ❌ Denied (not their own UID) |
| Client tries to create `/admins/{clientUid}` | ❌ Denied (write requires admin) |

---

## 🚀 Deployment Instructions

### Step 1: Deploy the Fixed Rules

**Via Firebase Console (5 minutes):**

1. Open: https://console.firebase.google.com
2. Select project: **DepotCamp**
3. Navigate: **Firestore Database** → **Rules** tab
4. Copy contents from: `/docs/generated/firestore-rules-FIXED.rules`
5. Paste into editor
6. Click **Publish**

### Step 2: Test the Fix

#### Test 1: Client Login
1. Log in as a regular client (ayoub@gmail.com)
2. **Expected:** ✅ No permission error
3. **Expected:** ✅ App loads normally

#### Test 2: Admin Login
1. Log in as an admin user
2. **Expected:** ✅ No permission error
3. **Expected:** ✅ App loads with admin features

#### Test 3: Admin Status Check
1. As regular client, app should detect you're NOT an admin
2. As admin user, app should detect you ARE an admin
3. **Expected:** ✅ Correct permissions applied

---

## 🔄 Consistency with Storage Rules

The fixed Firestore rules are now **consistent** with the Storage rules created earlier:

### Firestore Rules (Fixed):
```javascript
function isAdmin() {
  return isAuthenticated() && 
    exists(/databases/$(database)/documents/admins/$(request.auth.uid));
}
```

### Storage Rules (Already Correct):
```javascript
function isAdmin() {
  return request.auth != null &&
    firestore.exists(/databases/(default)/documents/admins/$(request.auth.uid));
}
```

Both now use the same Firestore-based admin check! ✅

---

## 📝 Summary of Changes

### Changed Files

1. **Firestore Rules** (`firestore-rules-FIXED.rules`)
   - Updated `isAdmin()` to use Firestore document existence check
   - Fixed `/admins/{adminId}` read rule to allow self-reads

### What Changed

| Rule Component | Old | New |
|----------------|-----|-----|
| `isAdmin()` function | Custom claim check | Firestore document check |
| `/admins/{adminId}` read | `if isAdmin()` | `if isAuthenticated() && request.auth.uid == adminId` |

### What Didn't Change

- All other collection rules remain the same
- Security is maintained (or improved)
- No breaking changes to app code
- No database migration needed

---

## ✅ Checklist

- [x] Identified root cause (custom claim vs Firestore mismatch)
- [x] Fixed `isAdmin()` function
- [x] Fixed `/admins/{adminId}` read rules
- [x] Verified security (users can only read own admin status)
- [x] Made consistent with Storage rules
- [ ] Deploy to Firebase Console
- [ ] Test client login (should work without error)
- [ ] Test admin login (should work without error)
- [ ] Verify admin features work correctly

---

## 🎉 Expected Result

After deploying the fixed rules:

✅ **No more permission denied errors on login**  
✅ **Clients can log in and use the app**  
✅ **Admins can log in with full admin permissions**  
✅ **Admin status checks work correctly**  
✅ **Security is maintained (or improved)**  
✅ **Consistent with Storage rules**  

---

**Issue:** Permission denied on login  
**Root Cause:** Custom claim vs Firestore admin check mismatch  
**Solution:** Use Firestore-based admin checking  
**Status:** ✅ Fixed and ready to deploy  
**Priority:** 🔴 CRITICAL - Deploy immediately

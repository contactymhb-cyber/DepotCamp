# Firebase JWT Authentication Implementation Guide

**Project:** DepotCamp APIs  
**Date:** December 23, 2025  
**Purpose:** Implement JWT Bearer Token authentication across all Firebase Cloud Functions, Mobile App, and Backoffice

---

## Table of Contents

1. [Overview](#overview)
2. [Token Validity Information](#token-validity-information)
3. [Current Security Status](#current-security-status)
4. [Architecture Overview](#architecture-overview)
5. [Step-by-Step Implementation](#step-by-step-implementation)
   - [Step 1: Firebase Console Configuration](#step-1-firebase-console-configuration)
   - [Step 2: Create Authentication Middleware](#step-2-create-authentication-middleware)
   - [Step 3: Create Admin Claim Helper](#step-3-create-admin-claim-helper)
   - [Step 4: Update Cloud Functions](#step-4-update-cloud-functions)
   - [Step 5: Mobile App Implementation](#step-5-mobile-app-implementation)
   - [Step 6: Backoffice Implementation](#step-6-backoffice-implementation)
   - [Step 7: Token Auto-Refresh Strategy](#step-7-token-auto-refresh-strategy)
   - [Step 8: Set Initial Admin User](#step-8-set-initial-admin-user)
6. [API Categories & Authentication Requirements](#api-categories--authentication-requirements)
7. [Testing Strategy](#testing-strategy)
8. [Deployment Checklist](#deployment-checklist)
9. [Troubleshooting](#troubleshooting)

---

## Overview

### Current Situation
**ALL 21 Firebase Cloud Functions currently have NO authentication or authorization.** Anyone with the function URLs can:
- Create, update, or delete anomalies
- Manipulate offers for any client
- Create or cancel scheduled notifications
- Access any client's data

### Solution
Implement **Firebase ID Token (JWT) authentication** with:
- Bearer token verification on all endpoints
- Role-based access control (Admin vs Client)
- Custom claims for admin privileges
- Automatic token refresh mechanism

### Why Firebase ID Tokens?
- ✅ Built-in, secure, and battle-tested
- ✅ Automatically handled by Firebase Admin SDK
- ✅ Integrates seamlessly with Firebase Auth
- ✅ Supports custom claims for roles
- ✅ Auto-refresh mechanism built into SDKs

---

## Token Validity Information

### Firebase Authentication Token Types

| Token Type | Default Validity | Maximum Validity | Refresh Behavior | Use Case |
|------------|------------------|------------------|------------------|----------|
| **ID Token** | 1 hour | **1 hour (fixed)** | Auto-refresh by SDK | API authentication |
| **Refresh Token** | No expiration | **No expiration** | Automatic by SDK | Long-lived sessions |
| **Session Cookie** | Custom | **14 days** | Server-managed | Web SSR only |
| **Custom Token** | 1 hour | **1 hour (fixed)** | Manual creation | Service accounts |

### Token Expiration Strategy

```
┌──────────────────────────────────────────────────────────────┐
│                    User Session Timeline                      │
├──────────────────────────────────────────────────────────────┤
│                                                               │
│  Login → Get ID Token (1hr) + Refresh Token (no expiration) │
│     │                                                         │
│     ├─ 50 min ──→ Auto-refresh ID Token (stays signed in)    │
│     │                                                         │
│     ├─ 50 min ──→ Auto-refresh ID Token (stays signed in)    │
│     │                                                         │
│     ├─ 50 min ──→ Auto-refresh ID Token (stays signed in)    │
│     │                                                         │
│     └─ Continues indefinitely until user signs out           │
│                                                               │
└──────────────────────────────────────────────────────────────┘
```

### Maximum Session Duration (Updated)

**✅ GOOD NEWS: Users can stay signed in indefinitely!**

1. **ID Tokens**: Expire after 1 hour (Firebase limitation, cannot be changed)
2. **Refresh Tokens**: **No expiration** - remain valid indefinitely until:
   - User manually signs out
   - Password is changed
   - Account is disabled/deleted
   - Token is explicitly revoked

3. **Strategy**: 
   - Implement client-side auto-refresh every 50 minutes
   - Firebase SDK automatically uses refresh token to get new ID token
   - No configuration needed in Firebase Console

---

## Current Security Status

### APIs WITHOUT Authentication (21 total)

| # | Function | Current Status | Risk Level | Required Auth |
|---|----------|----------------|------------|---------------|
| 1 | `acceptOffer.js` | ❌ No auth | 🔴 High | Client/Admin |
| 2 | `activateOffer.js` | ❌ No auth | 🔴 High | Admin only |
| 3 | `addAnomaly.js` | ❌ No auth | 🔴 High | Admin only |
| 4 | `autoCancelScheduledNotification.js` | ❌ No auth | 🟡 Medium | Cloud Tasks |
| 5 | `cancelScheduledNotification.js` | ❌ No auth | 🔴 High | Client/Admin |
| 6 | `checkOffersScheduler.js` | ❌ No auth | 🟢 Low | Scheduler |
| 7 | `checkScheduledNotificationsScheduler.js` | ❌ No auth | 🟢 Low | Scheduler |
| 8 | `createScheduledNotification.js` | ❌ No auth | 🔴 High | Admin only |
| 9 | `deleteAnomaly.js` | ❌ No auth | 🔴 High | Admin only |
| 10 | `deleteScheduledNotification.js` | ❌ No auth | 🔴 High | Admin only |
| 11 | `getActiveOffer.js` | ❌ No auth | 🟡 Medium | Client/Admin |
| 12 | `getAllClientOffers.js` | ❌ No auth | 🟡 Medium | Client/Admin |
| 13 | `getClientAnomalies.js` | ❌ No auth | 🟡 Medium | Client/Admin |
| 14 | `getClientScheduledNotifications.js` | ❌ No auth | 🟡 Medium | Client/Admin |
| 15 | `rejectOffer.js` | ❌ No auth | 🔴 High | Client/Admin |
| 16 | `sendOfferReminder.js` | ❌ No auth | 🟡 Medium | Cloud Tasks |
| 17 | `triggerOfferActivation.js` | ❌ No auth | 🟡 Medium | Cloud Tasks |
| 18 | `triggerScheduledNotification.js` | ❌ No auth | 🟡 Medium | Cloud Tasks |
| 19 | `updateAnomaly.js` | ❌ No auth | 🔴 High | Admin only |
| 20 | `updateOffer.js` | ❌ No auth | 🔴 High | Admin only |
| 21 | `updateScheduledNotification.js` | ❌ No auth | 🔴 High | Admin only |

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                      Authentication Flow                         │
└─────────────────────────────────────────────────────────────────┘

Mobile App / Backoffice
        │
        │ 1. User signs in with email/password
        ▼
Firebase Authentication
        │
        │ 2. Returns ID Token (JWT) + Refresh Token
        ▼
Client stores token
        │
        │ 3. Make API request with Bearer token
        ▼
Cloud Function
        │
        ├──→ authenticate() middleware
        │    │
        │    ├─→ Extract token from Authorization header
        │    ├─→ Verify token with Firebase Admin
        │    ├─→ Extract uid, email, custom claims
        │    └─→ Attach to req.user
        │
        ├──→ requireAdmin() or requireOwnerOrAdmin()
        │    │
        │    └─→ Check permissions
        │
        └──→ Execute function logic

        
┌─────────────────────────────────────────────────────────────────┐
│                    Custom Claims Structure                       │
└─────────────────────────────────────────────────────────────────┘

Decoded Token:
{
  "uid": "abc123xyz",
  "email": "admin@depotcamp.fr",
  "email_verified": true,
  "isAdmin": true,  ← Custom claim set via setCustomUserClaims()
  "iat": 1640000000,
  "exp": 1640003600,
  "aud": "your-project-id",
  "iss": "https://securetoken.google.com/your-project-id"
}
```

---

## Step-by-Step Implementation

---

### Step 1: Understand Firebase Token Behavior ⚠️ IMPORTANT UPDATE

#### ⚠️ There is NO "User session duration" setting in Firebase Console!

Based on the latest Firebase documentation (December 2025), here's how Firebase Authentication actually works:

#### 1.1 Firebase Token Types Explained

**ID Tokens (JWTs used for API authentication):**
- ✅ Expire after **1 hour** (fixed, cannot be changed)
- ✅ Used to authenticate API requests
- ✅ Automatically refreshed by Firebase SDKs when expired

**Refresh Tokens (used to get new ID tokens):**
- ✅ **No expiration by default** in modern Firebase
- ✅ Stored securely by Firebase SDKs (not accessible to your code)
- ✅ Used automatically to refresh ID tokens
- ✅ Remain valid indefinitely until:
  - User signs out
  - User is deleted
  - Password is changed
  - Account is disabled
  - Token is explicitly revoked via Admin SDK

**Session Cookies (optional, for web SSR only):**
- Maximum: **14 days**
- Must be created programmatically via Admin SDK
- NOT needed for this implementation

#### 1.2 What You Need to Do

**✅ NOTHING in Firebase Console regarding session duration!**

The default Firebase behavior is already optimal:
- Users stay signed in indefinitely (until they sign out)
- Firebase SDKs automatically manage refresh tokens in the background
- Your app just needs to implement auto-refresh of ID tokens (every 50 minutes)

#### 1.3 Verify Firebase Authentication is Enabled

1. Go to **Firebase Console** → Your Project
2. Navigate to **Authentication** → **Sign-in method**
3. Ensure **Email/Password** is enabled
4. Create test users if needed

**That's it! No other Firebase Console configuration needed.**

#### 1.4 Understanding the Auto-Refresh Strategy

```
User Signs In
     ↓
Gets ID Token (1hr) + Refresh Token (no expiration)
     ↓
App uses ID Token for API requests
     ↓
Every 50 minutes: SDK auto-refreshes ID Token using Refresh Token
     ↓
User stays authenticated indefinitely (until manual sign out)
```

---

### Step 2: Create Authentication Middleware

Create a new middleware file to handle authentication across all functions.

**File: `functions/middleware/authenticate.js`** (NEW FILE)

```javascript
const admin = require("firebase-admin");

/**
 * Middleware to verify Firebase ID token from Authorization header
 * Extracts uid and custom claims (isAdmin, etc.)
 * 
 * Usage:
 *   await new Promise((resolve, reject) => {
 *     authenticate(req, res, (err) => {
 *       if (err) reject(err);
 *       else resolve();
 *     });
 *   }).catch(() => { return; });
 * 
 * After successful authentication, req.user will contain:
 *   - uid: User ID
 *   - email: User email
 *   - isAdmin: Boolean (custom claim)
 *   - emailVerified: Boolean
 */
async function authenticate(req, res, next) {
  try {
    // Get token from Authorization header
    const authHeader = req.headers.authorization;
    
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return res.status(401).json({
        error: "Non autorisé",
        details: "Token d'authentification manquant ou invalide",
      });
    }

    const token = authHeader.split("Bearer ")[1];

    if (!token) {
      return res.status(401).json({
        error: "Non autorisé",
        details: "Token manquant",
      });
    }

    // Verify the token using Firebase Admin
    const decodedToken = await admin.auth().verifyIdToken(token);
    
    // Attach user info to request object
    req.user = {
      uid: decodedToken.uid,
      email: decodedToken.email,
      isAdmin: decodedToken.isAdmin || false, // Custom claim
      emailVerified: decodedToken.email_verified,
    };

    console.log(`✅ Authenticated user: ${req.user.email} (uid: ${req.user.uid})`);

    next();
  } catch (error) {
    console.error("Authentication error:", error);
    
    // Specific error handling
    if (error.code === "auth/id-token-expired") {
      return res.status(401).json({
        error: "Token expiré",
        details: "Veuillez vous reconnecter",
        code: "TOKEN_EXPIRED",
      });
    }
    
    if (error.code === "auth/argument-error") {
      return res.status(401).json({
        error: "Token invalide",
        details: "Format du token incorrect",
        code: "INVALID_TOKEN",
      });
    }
    
    return res.status(401).json({
      error: "Non autorisé",
      details: "Token invalide",
      code: "AUTHENTICATION_FAILED",
    });
  }
}

/**
 * Middleware to check if authenticated user is an admin
 * Must be used AFTER authenticate() middleware
 * 
 * Usage:
 *   await new Promise((resolve, reject) => {
 *     requireAdmin(req, res, (err) => {
 *       if (err) reject(err);
 *       else resolve();
 *     });
 *   }).catch(() => { return; });
 */
function requireAdmin(req, res, next) {
  if (!req.user) {
    return res.status(401).json({
      error: "Non autorisé",
      details: "Authentification requise",
      code: "AUTHENTICATION_REQUIRED",
    });
  }

  if (!req.user.isAdmin) {
    console.log(`❌ Access denied: ${req.user.email} is not an admin`);
    return res.status(403).json({
      error: "Accès refusé",
      details: "Droits administrateur requis",
      code: "ADMIN_REQUIRED",
    });
  }

  console.log(`✅ Admin access granted: ${req.user.email}`);
  next();
}

/**
 * Middleware to check if user is accessing their own resource OR is an admin
 * Must be used AFTER authenticate() middleware
 * 
 * Checks clientUid from req.body or req.query
 * 
 * Usage:
 *   await new Promise((resolve, reject) => {
 *     requireOwnerOrAdmin(req, res, (err) => {
 *       if (err) reject(err);
 *       else resolve();
 *     });
 *   }).catch(() => { return; });
 */
function requireOwnerOrAdmin(req, res, next) {
  if (!req.user) {
    return res.status(401).json({
      error: "Non autorisé",
      details: "Authentification requise",
      code: "AUTHENTICATION_REQUIRED",
    });
  }

  // Get clientUid from body or query
  const clientUid = req.body.clientUid || req.query.clientUid;
  
  if (!clientUid) {
    return res.status(400).json({
      error: "clientUid requis",
      code: "CLIENT_UID_REQUIRED",
    });
  }

  // Allow if user is admin OR if accessing their own resource
  if (req.user.isAdmin || req.user.uid === clientUid) {
    console.log(`✅ Access granted: ${req.user.email} ${req.user.isAdmin ? '(admin)' : '(owner)'}`);
    next();
  } else {
    console.log(`❌ Access denied: ${req.user.email} attempted to access ${clientUid}'s resources`);
    return res.status(403).json({
      error: "Accès refusé",
      details: "Vous ne pouvez accéder qu'à vos propres ressources",
      code: "ACCESS_DENIED",
    });
  }
}

/**
 * Helper function to wrap async middleware
 * Simplifies error handling in Cloud Functions
 */
function asyncMiddleware(middleware) {
  return (req, res, next) => {
    Promise.resolve(middleware(req, res, next)).catch(next);
  };
}

module.exports = {
  authenticate,
  requireAdmin,
  requireOwnerOrAdmin,
  asyncMiddleware,
};
```

---

### Step 3: Create Admin Claim Helper

Create a function to set admin privileges on user accounts.

**File: `functions/setAdminClaim.js`** (NEW FILE)

```javascript
/* eslint-disable max-len */
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * Admin-only function to set admin claim on a user account
 * 
 * ⚠️ SECURITY NOTE: This function should be called ONCE to create the first admin,
 * then disabled or protected. After the first admin is created, use a secure
 * admin panel to manage other admins.
 * 
 * Usage:
 *   POST https://your-region-your-project.cloudfunctions.net/setAdminClaim
 *   Body: { "uid": "user-uid-to-make-admin" }
 * 
 * To get a user's UID:
 *   - Firebase Console → Authentication → Users → Click user → Copy UID
 * 
 * @param {string} uid - The Firebase Auth UID of the user to make admin
 * @returns {Object} Success message
 */
exports.setAdminClaim = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");
  
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {uid} = req.body;
    
    if (!uid) {
      return res.status(400).json({
        error: "uid requis",
        details: "Veuillez fournir l'UID de l'utilisateur",
      });
    }

    // Verify user exists
    try {
      await admin.auth().getUser(uid);
    } catch (error) {
      return res.status(404).json({
        error: "Utilisateur non trouvé",
        details: `Aucun utilisateur avec l'UID: ${uid}`,
      });
    }

    // Set custom admin claim
    await admin.auth().setCustomUserClaims(uid, {
      isAdmin: true,
    });

    console.log(`✅ Admin claim set for user: ${uid}`);

    // User must sign out and sign in again for claims to take effect
    return res.status(200).json({
      success: true,
      message: `User ${uid} is now an admin. User must sign out and sign in again for changes to take effect.`,
      uid: uid,
    });
  } catch (error) {
    console.error("Error setting admin claim:", error);
    return res.status(500).json({
      error: "Erreur serveur",
      details: error.message,
    });
  }
});

/**
 * Function to remove admin claim from a user
 * 
 * Usage:
 *   POST https://your-region-your-project.cloudfunctions.net/removeAdminClaim
 *   Body: { "uid": "user-uid-to-remove-admin" }
 */
exports.removeAdminClaim = functions.https.onRequest(async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {uid} = req.body;
    
    if (!uid) {
      return res.status(400).json({error: "uid requis"});
    }

    // Remove admin claim
    await admin.auth().setCustomUserClaims(uid, {
      isAdmin: false,
    });

    console.log(`✅ Admin claim removed for user: ${uid}`);

    return res.status(200).json({
      success: true,
      message: `Admin privileges removed from user ${uid}`,
      uid: uid,
    });
  } catch (error) {
    console.error("Error removing admin claim:", error);
    return res.status(500).json({
      error: "Erreur serveur",
      details: error.message,
    });
  }
});

/**
 * Function to check if a user has admin claim
 * 
 * Usage:
 *   GET https://your-region-your-project.cloudfunctions.net/checkAdminClaim?uid=USER_UID
 */
exports.checkAdminClaim = functions.https.onRequest(async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "GET");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "GET") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  try {
    const {uid} = req.query;
    
    if (!uid) {
      return res.status(400).json({error: "uid requis"});
    }

    const user = await admin.auth().getUser(uid);
    const isAdmin = user.customClaims?.isAdmin === true;

    return res.status(200).json({
      uid: uid,
      email: user.email,
      isAdmin: isAdmin,
    });
  } catch (error) {
    console.error("Error checking admin claim:", error);
    return res.status(500).json({
      error: "Erreur serveur",
      details: error.message,
    });
  }
});
```

---

### Step 4: Update Cloud Functions

Now update each Cloud Function to use the authentication middleware.

#### 4.1 Update `index.js` to export new functions

**File: `functions/index.js`** (UPDATE)

```javascript
// ... existing exports ...

// Add new admin management functions
exports.setAdminClaim = require("./setAdminClaim").setAdminClaim;
exports.removeAdminClaim = require("./setAdminClaim").removeAdminClaim;
exports.checkAdminClaim = require("./setAdminClaim").checkAdminClaim;

// Update existing exports with authentication
exports.acceptOffer = require("./acceptOffer").acceptOffer;
exports.activateOffer = require("./activateOffer").activateOffer;
exports.addAnomaly = require("./addAnomaly").addAnomaly;
exports.autoCancelScheduledNotification = require("./autoCancelScheduledNotification").autoCancelScheduledNotification;
exports.cancelScheduledNotification = require("./cancelScheduledNotification").cancelScheduledNotification;
exports.checkOffersScheduler = require("./checkOffersScheduler").checkOffersScheduler;
exports.checkScheduledNotificationsScheduler = require("./checkScheduledNotificationsScheduler").checkScheduledNotificationsScheduler;
exports.createScheduledNotification = require("./createScheduledNotification").createScheduledNotification;
exports.deleteAnomaly = require("./deleteAnomaly").deleteAnomaly;
exports.deleteScheduledNotification = require("./deleteScheduledNotification").deleteScheduledNotification;
exports.getActiveOffer = require("./getActiveOffer").getActiveOffer;
exports.getAllClientOffers = require("./getAllClientOffers").getAllClientOffers;
exports.getClientAnomalies = require("./getClientAnomalies").getClientAnomalies;
exports.getClientScheduledNotifications = require("./getClientScheduledNotifications").getClientScheduledNotifications;
exports.rejectOffer = require("./rejectOffer").rejectOffer;
exports.sendOfferReminder = require("./sendOfferReminder").sendOfferReminder;
exports.triggerOfferActivation = require("./triggerOfferActivation").triggerOfferActivation;
exports.triggerScheduledNotification = require("./triggerScheduledNotification").triggerScheduledNotification;
exports.updateAnomaly = require("./updateAnomaly").updateAnomaly;
exports.updateOffer = require("./updateOffer").updateOffer;
exports.updateScheduledNotification = require("./updateScheduledNotification").updateScheduledNotification;
```

#### 4.2 Pattern for Admin-Only Functions

**Example: `functions/addAnomaly.js`** (UPDATE)

```javascript
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {authenticate, requireAdmin} = require("./middleware/authenticate");

// Initialize admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const messaging = admin.messaging();

exports.addAnomaly = functions.https.onRequest(async (req, res) => {
  // Enable CORS
  res.set("Access-Control-Allow-Origin", "*");

  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization"); // ✅ Added Authorization
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  // Only allow POST requests
  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  // ✅ ADD AUTHENTICATION CHECK
  await new Promise((resolve, reject) => {
    authenticate(req, res, (err) => {
      if (err) reject(err);
      else resolve();
    });
  }).catch(() => {
    return; // Response already sent by middleware
  });

  // ✅ ADD ADMIN CHECK
  await new Promise((resolve, reject) => {
    requireAdmin(req, res, (err) => {
      if (err) reject(err);
      else resolve();
    });
  }).catch(() => {
    return; // Response already sent by middleware
  });

  // ✅ Now req.user.uid and req.user.email are available
  try {
    // Validate required fields
    const {clientUid, clientEmail, title, imageUrl, createdBy} = req.body;

    if (!clientUid || !clientEmail || !title || !imageUrl) {
      return res.status(400).json({
        error: "Champs manquants",
        details: "clientUid, clientEmail, title, imageUrl sont requis",
      });
    }

    // ... rest of existing code ...
    // Update createdBy to use authenticated admin email
    const anomalyData = {
      title,
      imageUrl,
      clientEmail,
      clientUid,
      readByClient: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      createdBy: createdBy || req.user.email, // ✅ Use authenticated admin email
      createdByUid: req.user.uid, // ✅ Track who created it
    };

    // ... rest of existing code ...
  } catch (error) {
    console.error("Error in addAnomaly:", error);
    return res.status(500).json({
      error: "Erreur lors de la création de l'anomalie",
      details: error.message,
    });
  }
});
```

#### 4.3 Pattern for Client/Owner Functions

**Example: `functions/getActiveOffer.js`** (UPDATE)

```javascript
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const {authenticate, requireOwnerOrAdmin} = require("./middleware/authenticate");

exports.getActiveOffer = functions.https.onRequest(async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "GET");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization"); // ✅ Added Authorization
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }
  
  if (req.method !== "GET") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  // ✅ ADD AUTHENTICATION CHECK
  await new Promise((resolve, reject) => {
    authenticate(req, res, (err) => {
      if (err) reject(err);
      else resolve();
    });
  }).catch(() => {
    return;
  });

  // ✅ CHECK OWNER OR ADMIN
  await new Promise((resolve, reject) => {
    requireOwnerOrAdmin(req, res, (err) => {
      if (err) reject(err);
      else resolve();
    });
  }).catch(() => {
    return;
  });

  try {
    const {clientUid} = req.query;

    if (!clientUid) {
      return res.status(400).json({error: "clientUid requis"});
    }

    // ... rest of existing code ...
  } catch (error) {
    console.error("Error:", error);
    return res.status(500).json({error: "Erreur serveur", details: error.message});
  }
});
```

#### 4.4 Pattern for Cloud Tasks Triggered Functions

For functions triggered by Cloud Tasks (not direct HTTP calls), you can add optional authentication or task-specific verification.

**Example: `functions/sendOfferReminder.js`** (UPDATE - Optional)

```javascript
const functions = require("firebase-functions");
const admin = require("firebase-admin");

/**
 * This function is triggered by Cloud Tasks, not direct HTTP calls
 * You can optionally verify it's coming from Cloud Tasks
 */
exports.sendOfferReminder = functions.https.onRequest(async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  
  if (req.method === "OPTIONS") {
    res.set("Access-Control-Allow-Methods", "POST");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Max-Age", "3600");
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    return res.status(405).json({error: "Méthode non autorisée"});
  }

  // ✅ OPTIONAL: Verify request is from Cloud Tasks
  // const taskHeader = req.headers["x-cloudtasks-taskname"];
  // if (!taskHeader) {
  //   console.log("❌ Not a valid Cloud Tasks request");
  //   return res.status(403).json({error: "Forbidden"});
  // }

  try {
    const {offerId, clientUid} = req.body;
    // ... rest of existing code ...
  } catch (error) {
    console.error("Error:", error);
    return res.status(500).json({error: "Erreur serveur", details: error.message});
  }
});
```

---

### Step 5: Mobile App Implementation (Flutter)

Update the mobile app to handle Firebase Authentication and send tokens with requests.

#### 5.1 Add Required Dependencies

**File: `pubspec.yaml`** (UPDATE)

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Firebase
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
  
  # HTTP
  http: ^1.1.0
  
  # State Management (if not already added)
  provider: ^6.1.0
```

#### 5.2 Create Authentication Service

**File: `lib/services/auth_service.dart`** (CREATE)

```dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  /// Get ID Token (JWT)
  /// Firebase automatically handles token refresh
  /// Set forceRefresh to true to get a fresh token
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('⚠️ No user signed in');
        return null;
      }
      
      // Get ID token (Firebase auto-refreshes if expired)
      final token = await user.getIdToken(forceRefresh);
      
      if (forceRefresh) {
        print('✅ Token refreshed for user: ${user.email}');
      }
      
      return token;
    } catch (e) {
      print('❌ Error getting ID token: $e');
      return null;
    }
  }

  /// Get ID Token Result (includes custom claims like isAdmin)
  Future<IdTokenResult?> getIdTokenResult({bool forceRefresh = false}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      
      return await user.getIdTokenResult(forceRefresh);
    } catch (e) {
      print('❌ Error getting ID token result: $e');
      return null;
    }
  }

  /// Check if current user is an admin
  Future<bool> isAdmin() async {
    try {
      final tokenResult = await getIdTokenResult(forceRefresh: true);
      final isAdmin = tokenResult?.claims?['isAdmin'] == true;
      
      print('👤 User admin status: $isAdmin');
      return isAdmin;
    } catch (e) {
      print('❌ Error checking admin status: $e');
      return false;
    }
  }

  /// Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      print('🔐 Signing in user: $email');
      
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('✅ Sign in successful: ${userCredential.user?.email}');
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('❌ Sign in error: ${e.code} - ${e.message}');
      
      // Provide user-friendly error messages
      switch (e.code) {
        case 'user-not-found':
          throw Exception('Aucun compte trouvé avec cet email');
        case 'wrong-password':
          throw Exception('Mot de passe incorrect');
        case 'invalid-email':
          throw Exception('Email invalide');
        case 'user-disabled':
          throw Exception('Ce compte a été désactivé');
        case 'too-many-requests':
          throw Exception('Trop de tentatives. Réessayez plus tard');
        default:
          throw Exception('Erreur de connexion: ${e.message}');
      }
    } catch (e) {
      print('❌ Unexpected sign in error: $e');
      throw Exception('Erreur de connexion');
    }
  }

  /// Create account with email and password
  Future<UserCredential> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      print('📝 Creating account for: $email');
      
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('✅ Account created: ${userCredential.user?.email}');
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('❌ Create account error: ${e.code} - ${e.message}');
      
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception('Un compte existe déjà avec cet email');
        case 'invalid-email':
          throw Exception('Email invalide');
        case 'weak-password':
          throw Exception('Mot de passe trop faible');
        default:
          throw Exception('Erreur de création de compte: ${e.message}');
      }
    } catch (e) {
      print('❌ Unexpected create account error: $e');
      throw Exception('Erreur de création de compte');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      print('👋 Signing out user: ${_auth.currentUser?.email}');
      await _auth.signOut();
      print('✅ Sign out successful');
    } catch (e) {
      print('❌ Sign out error: $e');
      throw Exception('Erreur de déconnexion');
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      print('❌ Password reset error: ${e.code}');
      throw Exception('Erreur d\'envoi de l\'email');
    }
  }

  /// Reload user data (to get updated custom claims)
  Future<void> reloadUser() async {
    try {
      await _auth.currentUser?.reload();
      print('✅ User data reloaded');
    } catch (e) {
      print('❌ Error reloading user: $e');
    }
  }
}
```

#### 5.3 Create API Service with Authentication

**File: `lib/services/api_service.dart`** (CREATE)

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';

class ApiService {
  final AuthService _authService;
  final String baseUrl = 'https://us-central1-your-project-id.cloudfunctions.net';

  ApiService(this._authService);

  /// Make an authenticated HTTP request
  Future<http.Response> authenticatedRequest(
    String endpoint,
    String method, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
    bool retryOnce = true,
  }) async {
    try {
      // Get fresh token
      final token = await _authService.getIdToken();
      
      if (token == null) {
        throw Exception('User not authenticated. Please sign in.');
      }

      // Build URL
      var uri = Uri.parse('$baseUrl/$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      // Prepare headers
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      print('🌐 ${method.toUpperCase()} $uri');

      // Make request
      http.Response response;
      
      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      print('📡 Response: ${response.statusCode}');

      // Handle token expiration
      if (response.statusCode == 401 && retryOnce) {
        print('🔄 Token expired, refreshing and retrying...');
        
        // Force refresh token
        final newToken = await _authService.getIdToken(forceRefresh: true);
        
        if (newToken != null) {
          // Retry request with new token (retryOnce = false to prevent infinite loop)
          return await authenticatedRequest(
            endpoint,
            method,
            body: body,
            queryParams: queryParams,
            retryOnce: false,
          );
        } else {
          throw Exception('Unable to refresh authentication token');
        }
      }

      return response;
    } catch (e) {
      print('❌ API request error: $e');
      rethrow;
    }
  }

  /// Helper: Parse JSON response
  Map<String, dynamic> _parseResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Request failed');
    }
  }

  // ==================== OFFER APIs ====================

  /// Get active offer for a client
  Future<Map<String, dynamic>> getActiveOffer(String clientUid) async {
    final response = await authenticatedRequest(
      'getActiveOffer',
      'GET',
      queryParams: {'clientUid': clientUid},
    );
    return _parseResponse(response);
  }

  /// Get all offers for a client
  Future<List<dynamic>> getAllClientOffers(String clientUid) async {
    final response = await authenticatedRequest(
      'getAllClientOffers',
      'GET',
      queryParams: {'clientUid': clientUid},
    );
    final data = _parseResponse(response);
    return data['offers'] ?? [];
  }

  /// Accept an offer
  Future<Map<String, dynamic>> acceptOffer({
    required String clientUid,
    required String offerId,
  }) async {
    final response = await authenticatedRequest(
      'acceptOffer',
      'POST',
      body: {
        'clientUid': clientUid,
        'offerId': offerId,
      },
    );
    return _parseResponse(response);
  }

  /// Reject an offer
  Future<Map<String, dynamic>> rejectOffer({
    required String clientUid,
    required String offerId,
  }) async {
    final response = await authenticatedRequest(
      'rejectOffer',
      'POST',
      body: {
        'clientUid': clientUid,
        'offerId': offerId,
      },
    );
    return _parseResponse(response);
  }

  // ==================== ANOMALY APIs ====================

  /// Get anomalies for a client
  Future<List<dynamic>> getClientAnomalies(String clientUid) async {
    final response = await authenticatedRequest(
      'getClientAnomalies',
      'GET',
      queryParams: {'clientUid': clientUid},
    );
    final data = _parseResponse(response);
    return data['data'] ?? [];
  }

  /// Add anomaly (admin only)
  Future<Map<String, dynamic>> addAnomaly({
    required String clientUid,
    required String clientEmail,
    required String title,
    required String imageUrl,
  }) async {
    final response = await authenticatedRequest(
      'addAnomaly',
      'POST',
      body: {
        'clientUid': clientUid,
        'clientEmail': clientEmail,
        'title': title,
        'imageUrl': imageUrl,
      },
    );
    return _parseResponse(response);
  }

  /// Update anomaly (admin only)
  Future<Map<String, dynamic>> updateAnomaly({
    required String anomalyId,
    String? title,
    String? imageUrl,
  }) async {
    final response = await authenticatedRequest(
      'updateAnomaly',
      'POST',
      body: {
        'anomalyId': anomalyId,
        if (title != null) 'title': title,
        if (imageUrl != null) 'imageUrl': imageUrl,
      },
    );
    return _parseResponse(response);
  }

  /// Delete anomaly (admin only)
  Future<Map<String, dynamic>> deleteAnomaly(String anomalyId) async {
    final response = await authenticatedRequest(
      'deleteAnomaly',
      'POST',
      body: {'anomalyId': anomalyId},
    );
    return _parseResponse(response);
  }

  // ==================== NOTIFICATION APIs ====================

  /// Get scheduled notifications for a client
  Future<List<dynamic>> getClientScheduledNotifications(String clientUid) async {
    final response = await authenticatedRequest(
      'getClientScheduledNotifications',
      'GET',
      queryParams: {'clientUid': clientUid},
    );
    final data = _parseResponse(response);
    return data['notifications'] ?? [];
  }

  /// Create scheduled notification (admin only)
  Future<Map<String, dynamic>> createScheduledNotification({
    required String clientUid,
    required String title,
    required String body,
    required String type,
    required String scheduleTime, // ISO 8601 format
  }) async {
    final response = await authenticatedRequest(
      'createScheduledNotification',
      'POST',
      body: {
        'clientUid': clientUid,
        'title': title,
        'body': body,
        'type': type,
        'scheduleTime': scheduleTime,
      },
    );
    return _parseResponse(response);
  }

  /// Update scheduled notification (admin only)
  Future<Map<String, dynamic>> updateScheduledNotification({
    required String notificationId,
    required String clientUid,
    String? title,
    String? body,
    String? type,
    String? scheduleTime,
  }) async {
    final response = await authenticatedRequest(
      'updateScheduledNotification',
      'POST',
      body: {
        'notificationId': notificationId,
        'clientUid': clientUid,
        if (title != null) 'title': title,
        if (body != null) 'body': body,
        if (type != null) 'type': type,
        if (scheduleTime != null) 'scheduleTime': scheduleTime,
      },
    );
    return _parseResponse(response);
  }

  /// Cancel scheduled notification
  Future<Map<String, dynamic>> cancelScheduledNotification({
    required String notificationId,
    required String clientUid,
  }) async {
    final response = await authenticatedRequest(
      'cancelScheduledNotification',
      'POST',
      body: {
        'notificationId': notificationId,
        'clientUid': clientUid,
      },
    );
    return _parseResponse(response);
  }

  /// Delete scheduled notification
  Future<Map<String, dynamic>> deleteScheduledNotification({
    required String notificationId,
    required String clientUid,
  }) async {
    final response = await authenticatedRequest(
      'deleteScheduledNotification',
      'POST',
      body: {
        'notificationId': notificationId,
        'clientUid': clientUid,
      },
    );
    return _parseResponse(response);
  }
}
```

#### 5.4 Setup Dependency Injection

**File: `lib/main.dart`** (UPDATE)

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth Service
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        // API Service (depends on AuthService)
        ProxyProvider<AuthService, ApiService>(
          update: (_, authService, __) => ApiService(authService),
        ),
      ],
      child: MaterialApp(
        title: 'DepotCamp',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: AuthWrapper(),
      ),
    );
  }
}

/// Wrapper to handle auth state and route to appropriate screen
class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        // User is signed in
        if (snapshot.hasData && snapshot.data != null) {
          return HomeScreen();
        }
        
        // User is not signed in
        return LoginScreen();
      },
    );
  }
}
```

#### 5.5 Create Login Screen Example

**File: `lib/screens/login_screen.dart`** (CREATE)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      await authService.signInWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      // Navigation handled by AuthWrapper
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Icon(
                    Icons.local_shipping,
                    size: 80,
                    color: Theme.of(context).primaryColor,
                  ),
                  SizedBox(height: 16),
                  
                  // Title
                  Text(
                    'DepotCamp',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 48),
                  
                  // Email field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre email';
                      }
                      if (!value.contains('@')) {
                        return 'Email invalide';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                  
                  // Password field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre mot de passe';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24),
                  
                  // Error message
                  if (_errorMessage != null) ...[
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                    ),
                    SizedBox(height: 16),
                  ],
                  
                  // Sign in button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _signIn,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Se connecter',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

### Step 6: Backoffice Implementation (Web - React/Vue/Angular)

I'll provide examples for React. Adapt as needed for your framework.

#### 6.1 Install Dependencies

```bash
npm install firebase
```

#### 6.2 Create Firebase Configuration

**File: `src/config/firebase.js`** (CREATE)

```javascript
import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';

const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "your-project.firebaseapp.com",
  projectId: "your-project-id",
  storageBucket: "your-project.appspot.com",
  messagingSenderId: "123456789",
  appId: "your-app-id"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);

// Initialize Firebase Authentication
export const auth = getAuth(app);

export default app;
```

#### 6.3 Create Authentication Service

**File: `src/services/authService.js`** (CREATE)

```javascript
import { 
  getAuth, 
  signInWithEmailAndPassword,
  signOut as firebaseSignOut,
  onAuthStateChanged 
} from 'firebase/auth';
import { auth } from '../config/firebase';

class AuthService {
  constructor() {
    this.auth = auth;
    this.currentUser = null;
    this.idToken = null;
    this.tokenRefreshInterval = null;
    
    // Listen to auth state changes
    onAuthStateChanged(this.auth, async (user) => {
      this.currentUser = user;
      if (user) {
        await this.refreshToken();
        this.startTokenRefresh();
      } else {
        this.idToken = null;
        this.stopTokenRefresh();
      }
    });
  }

  /**
   * Get ID token (auto-refreshed by Firebase)
   * @param {boolean} forceRefresh - Force token refresh
   * @returns {Promise<string>} ID token
   */
  async getIdToken(forceRefresh = false) {
    if (!this.currentUser) {
      throw new Error('User not authenticated');
    }
    
    try {
      this.idToken = await this.currentUser.getIdToken(forceRefresh);
      console.log('✅ ID token retrieved');
      return this.idToken;
    } catch (error) {
      console.error('❌ Error getting ID token:', error);
      throw error;
    }
  }

  /**
   * Refresh token
   */
  async refreshToken() {
    console.log('🔄 Refreshing token...');
    return await this.getIdToken(true);
  }

  /**
   * Start auto token refresh (every 50 minutes)
   */
  startTokenRefresh() {
    if (this.tokenRefreshInterval) return;
    
    // Refresh every 50 minutes (before 1-hour expiry)
    this.tokenRefreshInterval = setInterval(async () => {
      try {
        await this.refreshToken();
        console.log('🔄 Token auto-refreshed');
      } catch (error) {
        console.error('❌ Auto-refresh failed:', error);
      }
    }, 50 * 60 * 1000); // 50 minutes
    
    console.log('⏰ Token auto-refresh started');
  }

  /**
   * Stop auto token refresh
   */
  stopTokenRefresh() {
    if (this.tokenRefreshInterval) {
      clearInterval(this.tokenRefreshInterval);
      this.tokenRefreshInterval = null;
      console.log('⏰ Token auto-refresh stopped');
    }
  }

  /**
   * Get ID token result (includes custom claims)
   */
  async getIdTokenResult(forceRefresh = false) {
    if (!this.currentUser) {
      throw new Error('User not authenticated');
    }
    
    return await this.currentUser.getIdTokenResult(forceRefresh);
  }

  /**
   * Check if user is admin
   */
  async isAdmin() {
    try {
      const tokenResult = await this.getIdTokenResult(true);
      const isAdmin = tokenResult.claims.isAdmin === true;
      console.log('👤 User admin status:', isAdmin);
      return isAdmin;
    } catch (error) {
      console.error('❌ Error checking admin status:', error);
      return false;
    }
  }

  /**
   * Sign in with email and password
   */
  async signIn(email, password) {
    try {
      console.log('🔐 Signing in user:', email);
      
      const userCredential = await signInWithEmailAndPassword(
        this.auth,
        email,
        password
      );
      
      console.log('✅ Sign in successful:', userCredential.user.email);
      
      // Check if user is admin (for backoffice)
      const isAdmin = await this.isAdmin();
      if (!isAdmin) {
        await this.signOut();
        throw new Error('Accès refusé: droits administrateur requis');
      }
      
      return userCredential.user;
    } catch (error) {
      console.error('❌ Sign in error:', error);
      
      // User-friendly error messages
      let message = 'Erreur de connexion';
      
      switch (error.code) {
        case 'auth/user-not-found':
          message = 'Aucun compte trouvé avec cet email';
          break;
        case 'auth/wrong-password':
          message = 'Mot de passe incorrect';
          break;
        case 'auth/invalid-email':
          message = 'Email invalide';
          break;
        case 'auth/user-disabled':
          message = 'Ce compte a été désactivé';
          break;
        case 'auth/too-many-requests':
          message = 'Trop de tentatives. Réessayez plus tard';
          break;
        default:
          message = error.message || 'Erreur de connexion';
      }
      
      throw new Error(message);
    }
  }

  /**
   * Sign out
   */
  async signOut() {
    try {
      console.log('👋 Signing out user:', this.currentUser?.email);
      await firebaseSignOut(this.auth);
      this.currentUser = null;
      this.idToken = null;
      this.stopTokenRefresh();
      console.log('✅ Sign out successful');
    } catch (error) {
      console.error('❌ Sign out error:', error);
      throw new Error('Erreur de déconnexion');
    }
  }

  /**
   * Send password reset email
   */
  async sendPasswordResetEmail(email) {
    try {
      await this.auth.sendPasswordResetEmail(email);
      console.log('✅ Password reset email sent to:', email);
    } catch (error) {
      console.error('❌ Password reset error:', error);
      throw new Error('Erreur d\'envoi de l\'email');
    }
  }

  /**
   * Get current user
   */
  getCurrentUser() {
    return this.currentUser;
  }
}

// Export singleton instance
export default new AuthService();
```

#### 6.4 Create API Service

**File: `src/services/apiService.js`** (CREATE)

```javascript
import authService from './authService';

const BASE_URL = 'https://us-central1-your-project-id.cloudfunctions.net';

class ApiService {
  /**
   * Make an authenticated HTTP request
   */
  async authenticatedRequest(
    endpoint,
    method = 'GET',
    body = null,
    queryParams = null,
    retryOnce = true
  ) {
    try {
      // Get fresh token
      const token = await authService.getIdToken();
      
      if (!token) {
        throw new Error('User not authenticated');
      }

      // Build URL
      let url = `${BASE_URL}/${endpoint}`;
      if (queryParams) {
        const params = new URLSearchParams(queryParams);
        url += `?${params.toString()}`;
      }

      // Prepare options
      const options = {
        method,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token}`,
        },
      };

      if (body && (method === 'POST' || method === 'PUT')) {
        options.body = JSON.stringify(body);
      }

      console.log(`🌐 ${method} ${url}`);

      // Make request
      let response = await fetch(url, options);

      console.log(`📡 Response: ${response.status}`);

      // Handle token expiration
      if (response.status === 401 && retryOnce) {
        console.log('🔄 Token expired, refreshing and retrying...');
        
        // Try refreshing token once
        const newToken = await authService.getIdToken(true);
        options.headers['Authorization'] = `Bearer ${newToken}`;
        
        // Retry request (retryOnce = false to prevent infinite loop)
        response = await fetch(url, options);
      }

      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.error || error.details || 'Request failed');
      }

      return await response.json();
    } catch (error) {
      console.error('❌ API request error:', error);
      throw error;
    }
  }

  // ==================== OFFER APIs ====================

  async getActiveOffer(clientUid) {
    return await this.authenticatedRequest(
      'getActiveOffer',
      'GET',
      null,
      { clientUid }
    );
  }

  async getAllClientOffers(clientUid) {
    return await this.authenticatedRequest(
      'getAllClientOffers',
      'GET',
      null,
      { clientUid }
    );
  }

  async activateOffer(clientUid, offerId) {
    return await this.authenticatedRequest('activateOffer', 'POST', {
      clientUid,
      offerId,
    });
  }

  async updateOffer(offerId, clientUid, updates) {
    return await this.authenticatedRequest('updateOffer', 'POST', {
      offerId,
      clientUid,
      ...updates,
    });
  }

  // ==================== ANOMALY APIs ====================

  async getClientAnomalies(clientUid) {
    return await this.authenticatedRequest(
      'getClientAnomalies',
      'GET',
      null,
      { clientUid }
    );
  }

  async addAnomaly(clientUid, clientEmail, title, imageUrl) {
    const user = authService.getCurrentUser();
    return await this.authenticatedRequest('addAnomaly', 'POST', {
      clientUid,
      clientEmail,
      title,
      imageUrl,
      createdBy: user?.email || 'Admin',
    });
  }

  async updateAnomaly(anomalyId, title, imageUrl) {
    return await this.authenticatedRequest('updateAnomaly', 'POST', {
      anomalyId,
      title,
      imageUrl,
    });
  }

  async deleteAnomaly(anomalyId) {
    return await this.authenticatedRequest('deleteAnomaly', 'POST', {
      anomalyId,
    });
  }

  // ==================== NOTIFICATION APIs ====================

  async getClientScheduledNotifications(clientUid) {
    return await this.authenticatedRequest(
      'getClientScheduledNotifications',
      'GET',
      null,
      { clientUid }
    );
  }

  async createScheduledNotification(clientUid, title, body, type, scheduleTime) {
    return await this.authenticatedRequest('createScheduledNotification', 'POST', {
      clientUid,
      title,
      body,
      type,
      scheduleTime,
    });
  }

  async updateScheduledNotification(notificationId, clientUid, updates) {
    return await this.authenticatedRequest('updateScheduledNotification', 'POST', {
      notificationId,
      clientUid,
      ...updates,
    });
  }

  async cancelScheduledNotification(notificationId, clientUid) {
    return await this.authenticatedRequest('cancelScheduledNotification', 'POST', {
      notificationId,
      clientUid,
    });
  }

  async deleteScheduledNotification(notificationId, clientUid) {
    return await this.authenticatedRequest('deleteScheduledNotification', 'POST', {
      notificationId,
      clientUid,
    });
  }
}

export default new ApiService();
```

#### 6.5 Create Login Component (React)

**File: `src/components/Login.jsx`** (CREATE)

```jsx
import React, { useState } from 'react';
import authService from '../services/authService';

function Login({ onLoginSuccess }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();
    
    if (!email || !password) {
      setError('Veuillez remplir tous les champs');
      return;
    }

    setLoading(true);
    setError('');

    try {
      await authService.signIn(email, password);
      
      // Check admin status
      const isAdmin = await authService.isAdmin();
      
      if (isAdmin) {
        onLoginSuccess?.();
      } else {
        setError('Accès refusé: droits administrateur requis');
        await authService.signOut();
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="login-container">
      <div className="login-card">
        <h1>DepotCamp Backoffice</h1>
        <p>Connexion administrateur</p>
        
        <form onSubmit={handleSubmit}>
          <div className="form-group">
            <label htmlFor="email">Email</label>
            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="admin@depotcamp.fr"
              required
            />
          </div>

          <div className="form-group">
            <label htmlFor="password">Mot de passe</label>
            <input
              id="password"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••"
              required
            />
          </div>

          {error && (
            <div className="error-message">
              {error}
            </div>
          )}

          <button 
            type="submit" 
            className="btn-primary"
            disabled={loading}
          >
            {loading ? 'Connexion...' : 'Se connecter'}
          </button>
        </form>
      </div>
    </div>
  );
}

export default Login;
```

#### 6.6 Create Auth Context/Provider (React)

**File: `src/contexts/AuthContext.jsx`** (CREATE)

```jsx
import React, { createContext, useState, useEffect, useContext } from 'react';
import authService from '../services/authService';

const AuthContext = createContext({});

export const useAuth = () => useContext(AuthContext);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Listen to auth state changes
    const unsubscribe = authService.auth.onAuthStateChanged(async (firebaseUser) => {
      if (firebaseUser) {
        // Verify admin status
        const isAdmin = await authService.isAdmin();
        
        if (isAdmin) {
          setUser(firebaseUser);
        } else {
          setUser(null);
          await authService.signOut();
        }
      } else {
        setUser(null);
      }
      
      setLoading(false);
    });

    return unsubscribe;
  }, []);

  const value = {
    user,
    loading,
    signIn: authService.signIn.bind(authService),
    signOut: authService.signOut.bind(authService),
  };

  return (
    <AuthContext.Provider value={value}>
      {!loading && children}
    </AuthContext.Provider>
  );
}
```

#### 6.7 Create App Component with Auth (React)

**File: `src/App.jsx`** (UPDATE)

```jsx
import React from 'react';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import Login from './components/Login';
import Dashboard from './components/Dashboard';

function AppContent() {
  const { user } = useAuth();

  return (
    <div className="app">
      {user ? <Dashboard /> : <Login />}
    </div>
  );
}

function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}

export default App;
```

---

### Step 7: Token Auto-Refresh Strategy

#### 7.1 Mobile App (Flutter) - Auto Refresh

**File: `lib/services/token_refresh_service.dart`** (CREATE)

```dart
import 'dart:async';
import 'auth_service.dart';

class TokenRefreshService {
  final AuthService _authService;
  Timer? _refreshTimer;

  TokenRefreshService(this._authService);

  /// Start automatic token refresh
  /// Refreshes every 50 minutes (before 1-hour expiry)
  void start() {
    if (_refreshTimer != null && _refreshTimer!.isActive) {
      print('⚠️ Token refresh already running');
      return;
    }

    _refreshTimer = Timer.periodic(
      Duration(minutes: 50),
      (_) async {
        try {
          await _authService.getIdToken(forceRefresh: true);
          print('🔄 Token auto-refreshed');
        } catch (e) {
          print('❌ Failed to auto-refresh token: $e');
        }
      },
    );

    print('⏰ Token auto-refresh started (every 50 minutes)');
  }

  /// Stop automatic token refresh
  void stop() {
    if (_refreshTimer != null) {
      _refreshTimer!.cancel();
      _refreshTimer = null;
      print('⏰ Token auto-refresh stopped');
    }
  }

  /// Cleanup
  void dispose() {
    stop();
  }
}
```

**Update: `lib/main.dart`**

```dart
import 'services/token_refresh_service.dart';

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late TokenRefreshService _tokenRefreshService;

  @override
  void initState() {
    super.initState();
    
    final authService = AuthService();
    _tokenRefreshService = TokenRefreshService(authService);
    
    // Start auto-refresh when user signs in
    authService.authStateChanges.listen((user) {
      if (user != null) {
        _tokenRefreshService.start();
      } else {
        _tokenRefreshService.stop();
      }
    });
  }

  @override
  void dispose() {
    _tokenRefreshService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ... rest of build method
  }
}
```

#### 7.2 Web Backoffice - Already Implemented

The auto-refresh is already implemented in `authService.js` via `startTokenRefresh()` and `stopTokenRefresh()` methods.

---

### Step 8: Set Initial Admin User

#### 8.1 Deploy Functions

```bash
cd functions
firebase deploy --only functions:setAdminClaim,functions:removeAdminClaim,functions:checkAdminClaim
```

#### 8.2 Create First Admin

**Method 1: Using curl**

```bash
# Get the UID of the user from Firebase Console → Authentication → Users
# Then run:

curl -X POST \
  https://us-central1-your-project-id.cloudfunctions.net/setAdminClaim \
  -H 'Content-Type: application/json' \
  -d '{"uid": "YOUR_FIRST_ADMIN_USER_UID"}'
```

**Method 2: Using Postman**

```
POST https://us-central1-your-project-id.cloudfunctions.net/setAdminClaim
Headers:
  Content-Type: application/json
Body:
{
  "uid": "YOUR_FIRST_ADMIN_USER_UID"
}
```

**Method 3: Using Firebase Console + Node.js Script**

Create a one-time script:

```javascript
// setInitialAdmin.js
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const EMAIL_TO_MAKE_ADMIN = 'admin@depotcamp.fr';

async function setAdminClaim() {
  try {
    // Get user by email
    const user = await admin.auth().getUserByEmail(EMAIL_TO_MAKE_ADMIN);
    
    // Set custom claim
    await admin.auth().setCustomUserClaims(user.uid, {
      isAdmin: true
    });
    
    console.log(`✅ Admin claim set for ${EMAIL_TO_MAKE_ADMIN} (${user.uid})`);
    console.log('User must sign out and sign in again for changes to take effect.');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error);
    process.exit(1);
  }
}

setAdminClaim();
```

Run it:

```bash
node setInitialAdmin.js
```

#### 8.3 Verify Admin Status

```bash
curl "https://us-central1-your-project-id.cloudfunctions.net/checkAdminClaim?uid=YOUR_USER_UID"
```

#### 8.4 User Must Sign Out and Sign In

⚠️ **IMPORTANT**: After setting admin claims, the user MUST sign out and sign in again for the claims to take effect.

---

## API Categories & Authentication Requirements

### Admin-Only APIs (requireAdmin)

These APIs require admin privileges:

1. ✅ `activateOffer` - Manual offer activation
2. ✅ `addAnomaly` - Create anomaly
3. ✅ `createScheduledNotification` - Schedule notification
4. ✅ `deleteAnomaly` - Delete anomaly
5. ✅ `deleteScheduledNotification` - Delete notification
6. ✅ `updateAnomaly` - Update anomaly
7. ✅ `updateOffer` - Update offer details
8. ✅ `updateScheduledNotification` - Update notification

### Client/Owner APIs (requireOwnerOrAdmin)

These APIs allow users to access their own data, or admins to access any data:

1. ✅ `acceptOffer` - Accept own offer
2. ✅ `rejectOffer` - Reject own offer
3. ✅ `cancelScheduledNotification` - Cancel own notification
4. ✅ `getActiveOffer` - Get own active offer
5. ✅ `getAllClientOffers` - Get own offers
6. ✅ `getClientAnomalies` - Get own anomalies
7. ✅ `getClientScheduledNotifications` - Get own notifications

### Internal/Scheduled (No Auth Required)

These are triggered by Cloud Scheduler or Cloud Tasks, not by users:

1. ⚙️ `autoCancelScheduledNotification` - Cloud Tasks
2. ⚙️ `checkOffersScheduler` - Cloud Scheduler (Pub/Sub)
3. ⚙️ `checkScheduledNotificationsScheduler` - Cloud Scheduler (Pub/Sub)
4. ⚙️ `sendOfferReminder` - Cloud Tasks
5. ⚙️ `triggerOfferActivation` - Cloud Tasks
6. ⚙️ `triggerScheduledNotification` - Cloud Tasks

---

## Testing Strategy

### 1. Test Authentication Middleware

```bash
# Test without token (should fail with 401)
curl https://us-central1-your-project.cloudfunctions.net/getActiveOffer?clientUid=test123

# Test with invalid token (should fail with 401)
curl -H "Authorization: Bearer invalid_token" \
  https://us-central1-your-project.cloudfunctions.net/getActiveOffer?clientUid=test123

# Test with valid token (should succeed)
curl -H "Authorization: Bearer YOUR_VALID_TOKEN" \
  https://us-central1-your-project.cloudfunctions.net/getActiveOffer?clientUid=YOUR_UID
```

### 2. Test Admin Authorization

```bash
# Non-admin trying to add anomaly (should fail with 403)
curl -X POST \
  -H "Authorization: Bearer NON_ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"clientUid":"test","clientEmail":"test@test.com","title":"Test","imageUrl":"https://test.com/image.jpg"}' \
  https://us-central1-your-project.cloudfunctions.net/addAnomaly

# Admin adding anomaly (should succeed)
curl -X POST \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"clientUid":"test","clientEmail":"test@test.com","title":"Test","imageUrl":"https://test.com/image.jpg"}' \
  https://us-central1-your-project.cloudfunctions.net/addAnomaly
```

### 3. Test Owner Access Control

```bash
# User A trying to access User B's offers (should fail with 403)
curl -H "Authorization: Bearer USER_A_TOKEN" \
  "https://us-central1-your-project.cloudfunctions.net/getActiveOffer?clientUid=USER_B_UID"

# User A accessing their own offers (should succeed)
curl -H "Authorization: Bearer USER_A_TOKEN" \
  "https://us-central1-your-project.cloudfunctions.net/getActiveOffer?clientUid=USER_A_UID"

# Admin accessing User B's offers (should succeed)
curl -H "Authorization: Bearer ADMIN_TOKEN" \
  "https://us-central1-your-project.cloudfunctions.net/getActiveOffer?clientUid=USER_B_UID"
```

### 4. Test Token Expiration

1. Get a valid token
2. Wait for it to expire (or manually set a short expiration for testing)
3. Make a request with expired token
4. Verify it returns 401 with "TOKEN_EXPIRED" code
5. Verify client auto-refreshes and retries

### 5. Test Mobile App

1. Sign in with valid credentials
2. Verify token is stored
3. Make API calls
4. Verify Authorization header is sent
5. Sign out
6. Verify token is cleared
7. Verify API calls fail without authentication

### 6. Test Backoffice

1. Sign in with admin credentials
2. Verify admin check works
3. Make API calls to admin-only endpoints
4. Verify responses
5. Test token auto-refresh (wait 50+ minutes or mock timer)

---

## Deployment Checklist

### Pre-Deployment

- [ ] Create `middleware/authenticate.js`
- [ ] Create `setAdminClaim.js`
- [ ] Update all 21 Cloud Functions with authentication
- [ ] Update `index.js` with new exports
- [ ] Test locally with Firebase Emulator
- [ ] Review all CORS headers (ensure Authorization is in Allow-Headers)

### Firebase Configuration

- [ ] ~~Set user session duration~~ **NOT NEEDED** - Refresh tokens don't expire by default
- [ ] Verify Email/Password authentication is enabled in Firebase Console
- [ ] Create initial admin user in Firebase Authentication

### Functions Deployment

```bash
# Deploy all functions
firebase deploy --only functions

# Or deploy specific functions
firebase deploy --only functions:setAdminClaim,functions:authenticate
```

### Set Initial Admin

- [ ] Deploy `setAdminClaim` function
- [ ] Get UID of first admin user
- [ ] Call `setAdminClaim` with admin UID
- [ ] Verify admin claim with `checkAdminClaim`
- [ ] Test admin can access admin-only endpoints

### Mobile App Deployment

- [ ] Update Firebase config in mobile app
- [ ] Implement AuthService
- [ ] Implement ApiService with token handling
- [ ] Test sign in flow
- [ ] Test API calls with authentication
- [ ] Test token auto-refresh
- [ ] Build and deploy to stores

### Backoffice Deployment

- [ ] Update Firebase config in web app
- [ ] Implement authService.js
- [ ] Implement apiService.js
- [ ] Test sign in flow (admin check)
- [ ] Test API calls with authentication
- [ ] Test token auto-refresh
- [ ] Build and deploy to hosting

### Post-Deployment Testing

- [ ] Test all admin APIs
- [ ] Test all client APIs
- [ ] Test unauthorized access (should fail)
- [ ] Test token expiration handling
- [ ] Test auto-refresh mechanism
- [ ] Monitor logs for authentication errors

### Security Hardening

- [ ] Disable or protect `setAdminClaim` function
- [ ] Set up admin management UI in backoffice
- [ ] Enable Firebase App Check (optional, advanced)
- [ ] Review and update CORS policies if needed
- [ ] Set up monitoring and alerts for failed auth attempts

---

## Troubleshooting

### Issue: "Token expired" errors immediately after sign in

**Solution**: 
- Check your system clock is synchronized
- Verify Firebase project time zone settings
- Clear browser/app cache

### Issue: Custom claims not working

**Solution**:
- User must sign out and sign in again after claims are set
- Force token refresh: `getIdToken(forceRefresh: true)`
- Verify claims with `checkAdminClaim` function

### Issue: CORS errors in browser

**Solution**:
- Ensure `Authorization` is in Access-Control-Allow-Headers
- Check OPTIONS method is handled correctly
- Verify `Access-Control-Allow-Origin` is set to "*" or your domain

### Issue: "User not authenticated" errors

**Solution**:
- Check Authorization header format: `Bearer <token>`
- Verify token hasn't expired
- Check Firebase Auth is properly initialized
- Verify user is signed in before making requests

### Issue: Auto-refresh not working

**Solution**:
- Verify auto-refresh timer is started after sign in
- Check console logs for refresh errors
- Ensure user hasn't been signed out
- Verify refresh token hasn't expired (90 days)

### Issue: Admin check failing

**Solution**:
- Verify custom claim was set: use `checkAdminClaim`
- User must sign out/in after claim is set
- Force token refresh: `getIdToken(forceRefresh: true)`
- Check Firebase Console for user's custom claims

### Issue: Cloud Tasks functions still accessible publicly

**Solution**: This is expected. Cloud Tasks functions don't need user authentication but you can:
- Verify requests come from Cloud Tasks using headers
- Use Cloud Tasks service account authentication
- Keep these functions internal (don't expose URLs publicly)

### Getting User Token for Testing

**Mobile (Flutter)**:
```dart
final token = await FirebaseAuth.instance.currentUser?.getIdToken();
print('Token: $token');
```

**Web (JavaScript)**:
```javascript
const token = await firebase.auth().currentUser.getIdToken();
console.log('Token:', token);
```

**Firebase CLI**:
```bash
firebase login
firebase auth:export users.json
# Then sign in and get token from browser DevTools → Application → IndexedDB
```

---

## Additional Security Considerations

### 1. Enable Firebase App Check (Recommended)

Firebase App Check helps protect your backend resources from abuse:

```bash
# Install App Check
npm install firebase/app-check

# Enable in Firebase Console
# Add to your app initialization
```

### 2. Rate Limiting

Consider implementing rate limiting for sensitive endpoints:

```javascript
// Example using express-rate-limit (if using Express)
const rateLimit = require("express-rate-limit");

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
});
```

### 3. IP Whitelisting for Admin Functions

For production, consider whitelisting admin IPs for sensitive functions like `setAdminClaim`.

### 4. Audit Logging

Log all admin actions for security auditing:

```javascript
// Add to admin functions
await admin.firestore().collection('auditLogs').add({
  action: 'addAnomaly',
  performedBy: req.user.email,
  performedByUid: req.user.uid,
  timestamp: admin.firestore.FieldValue.serverTimestamp(),
  details: {/* action details */}
});
```

### 5. Regular Security Reviews

- Review admin users quarterly
- Monitor failed authentication attempts
- Check for unusual API usage patterns
- Update dependencies regularly

---

## Summary

### Token Validity Settings

| Setting | Value | Location |
|---------|-------|----------|
| ID Token | 1 hour (fixed) | Automatic (Firebase default) |
| Refresh Token | **No expiration** | Automatic (Firebase default) |
| Auto-refresh Interval | 50 minutes | App code (client-side) |

**Note:** No Firebase Console configuration needed! Refresh tokens remain valid indefinitely until user signs out or token is revoked.

### Implementation Status

After implementing this guide, you will have:

✅ Secure JWT authentication on all 21 APIs  
✅ Role-based access control (Admin vs Client)  
✅ Custom claims for admin privileges  
✅ Automatic token refresh mechanism (50-minute intervals)  
✅ **Indefinite session duration** (refresh tokens don't expire until user signs out)  
✅ Complete authentication flow in mobile app  
✅ Complete authentication flow in backoffice  
✅ Proper error handling for expired/invalid tokens  
✅ Owner-based access control (users can only access their own data)  
✅ Admin management functions  

### Next Steps

1. ✅ Create middleware files
2. ✅ Deploy admin management functions
3. ✅ Set first admin user
4. ✅ Update all 21 Cloud Functions
5. ✅ Update mobile app
6. ✅ Update backoffice
7. ✅ Test thoroughly
8. ✅ Deploy to production
9. ✅ Monitor and maintain

---

**Document Version:** 1.0  
**Last Updated:** December 23, 2025  
**Maintained By:** Development Team

For questions or issues, please contact the development team.


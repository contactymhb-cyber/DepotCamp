# Scheduled Offers - Complete Deployment Guide

## 🎯 Overview

This guide will help you deploy and configure the scheduled offer activation feature. When an offer is scheduled (either on creation or via edit), it will automatically:

1. ✅ Activate the offer at the scheduled time
2. ✅ Send FCM notification to the client
3. ✅ Schedule reminder notification 20h after activation (4h before expiration)
4. ✅ Auto-reject offer 24h after activation if no action taken

---

## 📋 Prerequisites

- Firebase CLI installed (`npm install -g firebase-tools`)
- Logged into Firebase (`firebase login`)
- Firebase project initialized
- Cloud Tasks API enabled (for precise scheduling)

---

## 🚀 Step-by-Step Deployment

### Step 1: Create Required Firestore Indexes

**Index 1: For Scheduled Offers Query**

**Direct Link** (replace `YOUR_PROJECT_ID` with your actual project ID):
```
https://console.firebase.google.com/project/YOUR_PROJECT_ID/firestore/indexes?create_composite=Cl1wcm9qZWN0cy9ZT1VSX1BST0pFQ1RfSUQvZGF0YWJhc2VzLyhkZWZhdWx0KS9jb2xsZWN0aW9uR3JvdXBzL2NsaWVudHNPZmZlcnMvaW5kZXhlcy9fEAEaCgoGc3RhdHVzEAEaDwoLc2NoZWR1bGVUaW1lEAEaDAoIX19uYW1lX18QAQ
```

**Or create manually:**
1. Go to Firebase Console → Firestore → Indexes
2. Click "Create Index"
3. Collection: `clientsOffers`
4. Add fields:
   - `status` - Ascending
   - `scheduleTime` - Ascending
5. Query scope: Collection
6. Click "Create Index"
7. **Wait 5-15 minutes** for index to build (status will show green checkmark when ready)

---

### Step 2: Enable Cloud Tasks API

1. Go to: https://console.cloud.google.com/apis/library/cloudtasks.googleapis.com?project=YOUR_PROJECT_ID
2. Click "Enable"
3. Wait for API to be enabled (~1 minute)

---

### Step 3: Deploy Functions

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis/functions

# Install dependencies (if not already done)
npm install

# Deploy all offer-related functions
firebase deploy --only functions:createOffer,functions:updateOffer,functions:activateOffer,functions:triggerOfferActivation,functions:sendOfferReminder,functions:rejectOffer,functions:checkOffersScheduler,functions:getAllClientOffers

# Or deploy all functions
firebase deploy --only functions
```

**Expected output:**
```
✔  functions[createOffer]: Successful update operation.
✔  functions[updateOffer]: Successful create operation.
✔  functions[activateOffer]: Successful update operation.
✔  functions[triggerOfferActivation]: Successful create operation.
✔  functions[sendOfferReminder]: Successful create operation.
✔  functions[rejectOffer]: Successful update operation.
✔  functions[checkOffersScheduler]: Successful update operation.
✔  functions[getAllClientOffers]: Successful update operation.
```

---

### Step 4: Verify Deployment

#### 4.1 Check Functions in Console
Go to: https://console.firebase.google.com/project/YOUR_PROJECT_ID/functions/list

Verify these functions are deployed:
- ✅ `checkOffersScheduler` (PubSub, runs every 1 minute)
- ✅ `triggerOfferActivation` (HTTP)
- ✅ `sendOfferReminder` (HTTP)
- ✅ `createOffer` (HTTP)
- ✅ `updateOffer` (HTTP)
- ✅ `activateOffer` (HTTP)
- ✅ `rejectOffer` (HTTP)
- ✅ `getAllClientOffers` (HTTP)

#### 4.2 Check Scheduler Logs
Go to: https://console.firebase.google.com/project/YOUR_PROJECT_ID/functions/logs

Filter by: `checkOffersScheduler`

You should see logs every ~1 minute:
```
🔄 Running checkOffersScheduler...
Found X scheduled offers ready to activate
✅ checkOffersScheduler completed: Scheduled: 0, Active: 0
```

If you see errors like:
```
❌ The query requires an index
```
→ The Firestore index isn't ready yet. Wait and check again.

---

## 🧪 Testing the Feature

### Test 1: Create Scheduled Offer

1. Go to your Flutter backoffice app
2. Select a client
3. Go to Offers tab
4. Click "Créer une offre"
5. Fill in:
   - Price: 39000
   - Title: "Test Scheduled Offer"
   - Body: "This is a test"
6. Check "Planifier l'activation"
7. Select a time **2 minutes from now**
8. Click "Créer"

**Expected behavior:**
- Offer created with status "En attente"
- Card shows "Planifiée pour: [your selected time]"

### Test 2: Wait for Automatic Activation

**Wait 2 minutes** (the scheduled time)

**What should happen:**
1. Within 1 minute of scheduled time, offer status changes to "Active"
2. FCM notification sent to client
3. Offer card shows:
   - Status: "Active" (blue)
   - "Activée" date
   - "Expire" date (24h from activation)

**Check logs:**
```
Go to Firebase Console → Functions → Logs
Filter by: checkOffersScheduler

You should see:
🔔 Auto-activating scheduled offer: [offerId]
📧 Sent to X devices
✅ Reminder and expiration tasks created
✅ Scheduled offer [offerId] activated
```

### Test 3: Verify Reminder and Expiration Tasks

**To verify tasks were created:**

1. Go to: https://console.cloud.google.com/cloudtasks/queue/locations/us-central1/queues/default?project=YOUR_PROJECT_ID

2. You should see two tasks:
   - `offer-reminder-[offerId]-[timestamp]` - scheduled for 20h from now
   - `offer-expire-[offerId]-[timestamp]` - scheduled for 24h from now

**Note:** Tasks disappear after execution, so if you don't see them immediately, they may have already run (if you scheduled for a very short time).

---

## 🔍 Troubleshooting

### Issue 1: Scheduled Offer Not Activating

**Symptoms:**
- Scheduled time has passed
- Offer still shows "En attente"

**Checks:**
1. ✅ Is Firestore index created and active (green checkmark)?
   - Go to: Firebase Console → Firestore → Indexes
   
2. ✅ Is `checkOffersScheduler` deployed and running?
   - Check: Firebase Console → Functions → Logs
   - Should see logs every minute
   
3. ✅ Is the offer in Firestore?
   - Go to: Firestore → `clientsOffers` collection
   - Find your offer
   - Check fields:
     - `status`: "pending"
     - `scheduleTime`: Should be a Timestamp value (not null)
     
4. ✅ Check for errors in logs:
   - Firebase Console → Functions → Logs
   - Filter by: `checkOffersScheduler`
   - Look for errors

**Common Errors:**

| Error | Cause | Solution |
|-------|-------|----------|
| "The query requires an index" | Index not created | Create index, wait 5-15 min |
| "Function not found" | Not deployed | Run `firebase deploy --only functions:checkOffersScheduler` |
| No logs at all | Scheduler not running | Redeploy: `firebase deploy --only functions:checkOffersScheduler` |
| "scheduleTime is not a timestamp" | Wrong data type | Check Firestore, should be Timestamp not String |

---

### Issue 2: Notification Not Sent

**Symptoms:**
- Offer activates
- Client doesn't receive notification

**Checks:**
1. ✅ Does client have valid FCM token?
   - Check: Firestore → `fcmTokens` collection
   - Filter by: `uid == [clientUid]`
   
2. ✅ Check notification logs:
   - Firebase Console → Functions → Logs
   - Filter by: `triggerOfferActivation` or `checkOffersScheduler`
   - Look for: `📧 Sent to X devices`
   
3. ✅ Is notification saved to history?
   - Firestore → `notifications` collection
   - Look for recent notification with:
     - `type`: "offer"
     - `client`: [clientUid]
     - `fcmSent`: true

---

### Issue 3: Reminder Not Sent

**Symptoms:**
- Offer activated
- 20 hours passed
- No reminder notification

**Checks:**
1. ✅ Check if reminder task was created:
   - Cloud Console → Cloud Tasks
   - Look for: `offer-reminder-[offerId]`
   
2. ✅ Check reminder logs at the expected time:
   - Firebase Console → Functions → Logs
   - Filter by: `sendOfferReminder`
   - Time range: Around 20h after activation

---

### Issue 4: Offer Not Auto-Rejected

**Symptoms:**
- 24 hours passed since activation
- Offer still shows "Active"

**Checks:**
1. ✅ Check if expiration task was created:
   - Cloud Console → Cloud Tasks
   - Look for: `offer-expire-[offerId]`
   
2. ✅ Check rejection logs at the expected time:
   - Firebase Console → Functions → Logs
   - Filter by: `rejectOffer`
   - Time range: Around 24h after activation

3. ✅ Verify fallback scheduler ran:
   - Firebase Console → Functions → Logs
   - Filter by: `checkOffersScheduler`
   - Look for: "Auto-rejecting expired offer"

---

## 🎓 How It Works

### Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     SCHEDULED OFFER FLOW                     │
└─────────────────────────────────────────────────────────────┘

1. ADMIN CREATES OFFER WITH SCHEDULE
   ↓
   createOffer.js
   - Saves offer to Firestore
   - Creates Cloud Task for activation at scheduleTime
   ↓
   
2. SCHEDULED TIME ARRIVES
   ↓
   Cloud Task triggers → triggerOfferActivation.js
   OR (fallback)
   checkOffersScheduler.js (runs every 1 min)
   ↓
   - Changes status to "active"
   - Sets activatedAt, expiresAt timestamps
   - Sends FCM notification to client
   - Saves notification to history
   - Creates 2 new Cloud Tasks:
     * Reminder task (20h from now)
     * Expiration task (24h from now)
   ↓
   
3. AFTER 20 HOURS
   ↓
   Cloud Task triggers → sendOfferReminder.js
   - Sends reminder FCM notification
   - Updates reminderSentAt
   ↓
   
4. AFTER 24 HOURS (if no client action)
   ↓
   Cloud Task triggers → rejectOffer.js
   OR (fallback)
   checkOffersScheduler.js
   - Changes status to "rejected"
   - Sets actionTakenAt timestamp
   - Saves to history
```

### Key Components

1. **Cloud Tasks** (Primary)
   - Precise scheduling at exact timestamp
   - Reliable, managed by Google Cloud

2. **PubSub Scheduler** (Fallback)
   - `checkOffersScheduler` runs every 1 minute
   - Catches offers missed by Cloud Tasks
   - Handles edge cases

3. **Firestore Triggers** (None)
   - We deliberately DON'T use Firestore triggers
   - Scheduling requires time-based execution
   - Cloud Tasks + PubSub are better suited

---

## 📊 Monitoring

### Key Metrics to Watch

1. **Scheduled Offers Activated**
   - Firebase Console → Functions → Logs
   - Filter: `checkOffersScheduler` + "Auto-activating"
   - Metric: Count per day

2. **Reminders Sent**
   - Filter: `sendOfferReminder` + "Reminder sent"
   - Metric: Count per day

3. **Auto-Rejections**
   - Filter: `checkOffersScheduler` + "Auto-rejecting"
   - Metric: Count per day

4. **Failed Activations**
   - Filter: `checkOffersScheduler` + "Error"
   - Alert if > 0

---

## ✅ Success Checklist

Before marking deployment as complete:

- [ ] Firestore index created and active (green checkmark)
- [ ] Cloud Tasks API enabled
- [ ] All 8 functions deployed successfully
- [ ] `checkOffersScheduler` shows logs every minute
- [ ] Test offer scheduled and activated automatically
- [ ] FCM notification received by test client
- [ ] Cloud Tasks created for reminder and expiration
- [ ] Offer data includes `scheduleTime` field
- [ ] No errors in function logs
- [ ] Frontend shows "Planifiée pour" on scheduled offers

---

## 🔗 Useful Links

- **Firebase Console Functions:** https://console.firebase.google.com/project/YOUR_PROJECT_ID/functions/list
- **Firebase Console Logs:** https://console.firebase.google.com/project/YOUR_PROJECT_ID/functions/logs
- **Firestore Console:** https://console.firebase.google.com/project/YOUR_PROJECT_ID/firestore/data
- **Cloud Tasks Console:** https://console.cloud.google.com/cloudtasks?project=YOUR_PROJECT_ID
- **Cloud Tasks API:** https://console.cloud.google.com/apis/library/cloudtasks.googleapis.com?project=YOUR_PROJECT_ID

---

**Document Version:** 1.0  
**Last Updated:** December 16, 2024  
**Author:** AI Assistant

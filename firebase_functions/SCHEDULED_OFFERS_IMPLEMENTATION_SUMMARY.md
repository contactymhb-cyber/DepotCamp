# Scheduled Offers - Implementation Summary

## ✅ What Was Implemented

The scheduled offer activation feature is now fully implemented with the following capabilities:

### When an Offer is Scheduled (on creation or edit):

1. **✅ Automatic Activation at Scheduled Time**
   - Offer status changes from "pending" to "active"
   - `activatedAt` and `expiresAt` timestamps set
   - Handled by: `triggerOfferActivation.js` (Cloud Task) + `checkOffersScheduler.js` (fallback)

2. **✅ FCM Notification Sent to Client**
   - Notification sent with offer details
   - Saved to `notifications` collection with history
   - Client app receives notification and can view offer

3. **✅ Auto-Reject Scheduled at 24h**
   - Cloud Task created to call `rejectOffer.js` at exactlyactivatedAt + 24 hours
   - Fallback: `checkOffersScheduler.js` checks every minute for expired offers
   - Offer status changes to "rejected"
   - History entry created

4. **✅ Reminder Notification at 4h Before Expiration**
   - Cloud Task created to call `sendOfferReminder.js` at activatedAt + 20 hours (= 4h before expiration)
   - Sends reminder FCM notification with same offer details
   - Only sent if offer is still "active" (not already accepted/rejected)

---

## 📂 Files Created/Modified

### Backend Functions (8 files):

1. **`createOffer.js`** ✅ Updated
   - Now handles `scheduleTime` parameter
   - Creates Cloud Task for activation if scheduled
   - Stores `activationTaskName` for later cancellation

2. **`updateOffer.js`** ✅ Created
   - Allows updating offer including schedule time
   - Cancels old tasks, creates new ones if schedule changes
   - Only for pending offers

3. **`activateOffer.js`** ✅ Updated
   - Cancels any existing scheduled tasks (manual override)
   - Creates reminder and expiration tasks for all activations
   - Saves notification to history with ID in FCM payload

4. **`triggerOfferActivation.js`** ✅ Created
   - HTTP endpoint triggered by Cloud Task at scheduled time
   - Performs all 4 requirements (activate, notify, schedule tasks)
   - Saves notification to history before sending

5. **`sendOfferReminder.js`** ✅ Created
   - HTTP endpoint triggered by Cloud Task at 20h after activation
   - Sends reminder notification
   - Updates `reminderSentAt` timestamp

6. **`rejectOffer.js`** ✅ Existing (used for auto-reject)
   - Called by expiration Cloud Task at 24h
   - Sets status to "rejected"
   - Saves to history

7. **`checkOffersScheduler.js`** ✅ Updated
   - Runs every 1 minute as fallback
   - Checks for scheduled offers ready to activate
   - Checks for active offers needing reminders
   - Checks for expired offers needing rejection
   - **FIXED:** Now properly queries with null check

8. **`getAllClientOffers.js`** ✅ Updated
   - Now includes `scheduleTime` in response
   - **FIXED:** Was missing this field, causing UI to not show schedule

### Frontend (7 files):

1. **`offer.dart`** ✅ Updated
   - Added `scheduleTime` field with fromJson/toJson

2. **`environment.dart`** ✅ Updated
   - Added `apiUpdateOffer` endpoint

3. **`admin_repository.dart`** ✅ Updated
   - Added `scheduleTime` parameter to `createOffer`
   - Created `updateOffer` method

4. **`client_cubit.dart`** ✅ Updated
   - Updated `createOffer` to pass `scheduleTime`
   - Created `updateOffer` method

5. **`dialog_create_offer.dart`** ✅ Updated
   - Added "Planifier l'activation" checkbox
   - Added date/time picker
   - Converts local time to UTC before sending

6. **`dialog_edit_offer.dart`** ✅ Created
   - Full edit dialog with schedule management
   - Only allows editing pending offers
   - Shows warning if offer can't be edited

7. **`offer_list_item.dart`** ✅ Updated
   - Shows "Planifiée pour" date (blue) for scheduled offers
   - Added "Modifier" button for pending offers
   - Converts UTC to local time for display

---

## 🔧 Key Fixes Applied

### Issue 1: Scheduler Query Failed
**Problem:** Query `where("scheduleTime", "<=", now)` failed when scheduleTime was null

**Solution:** Added null check in code:
```javascript
// Skip offers without scheduleTime
if (!offer.scheduleTime) {
  continue;
}
```

### Issue 2: scheduleTime Not Returned
**Problem:** `getAllClientOffers` API wasn't returning `scheduleTime` field

**Solution:** Added to response:
```javascript
scheduleTime: offer.scheduleTime?.toDate().toISOString(),
```

### Issue 3: Missing Notification History ID
**Problem:** FCM notifications for scheduled notifications didn't include history ID for mobile app to mark as read

**Solution:** Save notification to history BEFORE sending FCM, include ID in payload:
```javascript
data: {
  type: notification.type,
  notificationId: historyNotificationId,  // Added this
  clientUid: clientUid,
}
```

---

## 🚀 What You Need to Do Now

### 1. Create Firestore Index (CRITICAL - 5-15 min)

**For `depot-camp` project, use this direct link:**
```
https://console.firebase.google.com/project/depot-camp/firestore/indexes?create_composite=Cl1wcm9qZWN0cy9kZXBvdC1jYW1wL2RhdGFiYXNlcy8oZGVmYXVsdCkvY29sbGVjdGlvbkdyb3Vwcy9jbGllbnRzT2ZmZXJzL2luZGV4ZXMvXxABGgoKBnN0YXR1cxABGg8KC3NjaGVkdWxlVGltZRABGgwKCF9fbmFtZV9fEAE
```

Or create manually:
- Collection: `clientsOffers`
- Fields: `status` (ASC) + `scheduleTime` (ASC)

**Wait for green checkmark before proceeding!**

### 2. Enable Cloud Tasks API

```
https://console.cloud.google.com/apis/library/cloudtasks.googleapis.com?project=depot-camp
```

Click "Enable"

### 3. Deploy Functions

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis

# Deploy all functions
firebase deploy --only functions

# Or deploy specific functions
firebase deploy --only functions:createOffer,functions:updateOffer,functions:activateOffer,functions:triggerOfferActivation,functions:sendOfferReminder,functions:checkOffersScheduler,functions:getAllClientOffers
```

### 4. Test

1. Create an offer with schedule 2 minutes in future
2. Wait 2 minutes
3. Check if offer automatically activates

---

## 📊 How to Verify It's Working

### Check 1: Scheduler is Running

**Firebase Console → Functions → Logs**

Filter by: `checkOffersScheduler`

Expected every minute:
```
🔄 Running checkOffersScheduler...
Found 0 scheduled offers ready to activate
✅ checkOffersScheduler completed
```

### Check 2: Scheduled Offer Activates

After scheduled time, in logs:
```
🔔 Auto-activating scheduled offer: [offerId]
📧 Sent to X devices
✅ Reminder and expiration tasks created
```

### Check 3: Tasks Created

**Cloud Console → Cloud Tasks**

URL: https://console.cloud.google.com/cloudtasks/queue/locations/us-central1/queues/default?project=depot-camp

You should see:
- `offer-reminder-[offerId]-[timestamp]`
- `offer-expire-[offerId]-[timestamp]`

---

## 🎯 Expected Behavior

### Scenario: Create Scheduled Offer for 21:30

**21:28:** Create offer, schedule for 21:30  
**21:29:** Offer shows "En attente", "Planifiée pour: 16/12/2025 à 21:30"  
**21:30:** ⏰ Scheduled time arrives  
**21:31:** (within 1 min) Offer activated by scheduler  
- Status changes to "Active"
- FCM notification sent
- Shows "Activée: 16/12/2025 à 21:31"
- Shows "Expire: 17/12/2025 à 21:31" (24h later)

**17:31 next day** (+20h): 📧 Reminder notification sent  
**21:31 next day** (+24h): ❌ Auto-rejected if no client action

---

## 📝 Documentation

Created comprehensive guides:
1. **`DEPLOYMENT_GUIDE_SCHEDULED_OFFERS.md`** - Step-by-step deployment
2. **`SCHEDULED_OFFERS_TROUBLESHOOTING.md`** - Common issues and fixes
3. **`SCHEDULED_OFFERS_IMPLEMENTATION_SUMMARY.md`** (this file)

---

## ✅ Verification Checklist

Before considering deployment complete:

- [ ] Firestore index created (green checkmark)
- [ ] Cloud Tasks API enabled
- [ ] All functions deployed successfully
- [ ] `checkOffersScheduler` logs show every minute
- [ ] Test offer scheduled
- [ ] Test offer activated automatically within 1 minute of scheduled time
- [ ] FCM notification received
- [ ] Cloud Tasks created for reminder and expiration
- [ ] Frontend shows "Planifiée pour" on scheduled offers
- [ ] Can edit scheduled offers before activation
- [ ] No errors in function logs

---

**Implementation Date:** December 16, 2024  
**Status:** ✅ Complete - Ready for Deployment  
**Next Steps:** Deploy and test according to deployment guide

# Scheduled Offers Troubleshooting Guide

## Issue: Scheduled offers not activating automatically

### Required Steps to Fix:

## 1️⃣ Create Firestore Composite Index

**CRITICAL:** The query requires a composite index that may not exist yet.

**Direct Link to Create Index:**
```
https://console.firebase.google.com/project/YOUR_PROJECT_ID/firestore/indexes?create_composite=Cl1wcm9qZWN0cy9kZXBvdC1jYW1wL2RhdGFiYXNlcy8oZGVmYXVsdCkvY29sbGVjdGlvbkdyb3Vwcy9jbGllbnRzT2ZmZXJzL2luZGV4ZXMvXxABGgoKBnN0YXR1cxABGg8KC3NjaGVkdWxlVGltZRABGgwKCF9fbmFtZV9fEAE
```

**Or Create Manually:**
1. Go to: https://console.firebase.google.com/project/YOUR_PROJECT_ID/firestore/indexes
2. Click "Create Index"
3. Collection: `clientsOffers`
4. Add fields:
   - `status` - Ascending
   - `scheduleTime` - Ascending
5. Click "Create Index"
6. **Wait 5-10 minutes** for index to build

---

## 2️⃣ Deploy the Scheduler Function

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis/functions

# Deploy the scheduler
firebase deploy --only functions:checkOffersScheduler

# Or deploy all functions
firebase deploy --only functions
```

---

## 3️⃣ Verify Deployment

### Check Firebase Console Logs:
1. Go to: https://console.firebase.google.com/project/YOUR_PROJECT_ID/functions/logs
2. Filter by: `checkOffersScheduler`
3. You should see logs every 1 minute like:
   ```
   🔄 Running checkOffersScheduler...
   Found X scheduled offers ready to activate
   ```

### If you DON'T see logs:
- The function isn't deployed or isn't running
- Run: `firebase deploy --only functions:checkOffersScheduler`

### If you see error: "The query requires an index":
- The Firestore index isn't created yet
- Follow step 1️⃣ above

---

## 4️⃣ Manual Trigger (For Testing)

You can manually trigger the scheduler to test:

```bash
# Get the function URL
firebase functions:config:get

# Manually trigger (requires authentication)
curl -X POST https://YOUR-REGION-YOUR-PROJECT.cloudfunctions.net/checkOffersScheduler
```

---

## 5️⃣ Check Current Scheduled Offers

Go to Firestore Console:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/firestore/data/clientsOffers

Filter:
- `status` == `pending`
- `scheduleTime` exists

Check if your offer has:
- `status`: "pending"
- `scheduleTime`: A timestamp value (not null)

---

## Expected Behavior:

Once properly configured:
1. Every 1 minute, `checkOffersScheduler` runs
2. It finds offers where:
   - `status` == "pending"
   - `scheduleTime` <= current time
3. Activates each offer:
   - Sets status to "active"
   - Sends FCM notification
   - Creates reminder (20h later)
   - Creates expiration task (24h later)

---

## Quick Fix for Your Current Offer:

If the scheduler isn't working yet, you can manually activate the offer:
1. Click "Activer manuellement" button on the offer card
2. This will immediately activate it and send the notification

---

## Debug Checklist:

- [ ] Firestore composite index created and built
- [ ] `checkOffersScheduler` function deployed
- [ ] Function shows in Firebase Console Functions list
- [ ] Logs show scheduler running every minute
- [ ] Offer has `scheduleTime` field in Firestore
- [ ] Current time is past the `scheduleTime`

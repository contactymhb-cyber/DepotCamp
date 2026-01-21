# Offers Scheduler - How It Works

**Last Updated:** December 15, 2024

---

## Overview

The offers feature uses **Firebase's built-in Cloud Scheduler** to automatically handle reminder notifications and offer expirations. **No manual Cloud Scheduler setup is needed** - it's automatically deployed with your Firebase Functions.

---

## Architecture

### Simple & Automatic

```
activateOffer API
    ↓
  Sets expiresAt = now + 24h
    ↓
Firebase Scheduler (runs every 15 min)
    ↓
  Checks all active offers
    ↓
  ┌─────────────────┬──────────────────┐
  │                 │                  │
4h before      At expiration    No action
  │                 │                  │
Send reminder   Auto-reject       Continue
```

---

## How It Works

### 1. When Offer is Activated (`activateOffer.js`)

```javascript
// Example: Activated at 10:00 AM on Dec 15
const activatedAt = admin.firestore.Timestamp.now(); // 10:00 AM
const expiresAt = new admin.firestore.Timestamp(
    activatedAt.seconds + (24 * 60 * 60), // +24 hours
    activatedAt.nanoseconds,
); // expiresAt = 10:00 AM on Dec 16

await offerRef.update({
  status: "active",
  activatedAt,    // Dec 15, 10:00 AM
  expiresAt,      // Dec 16, 10:00 AM
});
```

**No scheduling needed here!** Just set the expiration time.

---

### 2. Automated Checking (`checkOffersScheduler.js`)

**Deployment:**
```javascript
exports.checkOffersScheduler = functions.pubsub.schedule("every 15 minutes")
```

This function is **automatically scheduled by Firebase** when you deploy:
```bash
firebase deploy --only functions
```

**It runs every 15 minutes** (e.g., 10:00, 10:15, 10:30, 10:45, etc.)

---

### 3. What Happens Every 15 Minutes

The scheduler queries all active offers and for each one:

#### A. Check for Expiration (Auto-Reject)

```javascript
if (offer.expiresAt.seconds <= now.seconds) {
  // Offer has expired!
  await offerRef.update({
    status: "rejected",
    actionTakenAt: now
  });
  // Create history entry
  // ...
}
```

**Example Timeline:**
- Activated: Dec 15, 10:00 AM
- Expires: Dec 16, 10:00 AM
- Scheduler runs at: Dec 16, 10:00 AM (or within 15 min after)
- Action: **Auto-reject** (if client hasn't accepted/rejected)

#### B. Check for 4-Hour Reminder

```javascript
const fourHoursLater = now + 4 hours;

if (!offer.reminderSentAt &&
    offer.expiresAt.seconds <= fourHoursLater.seconds &&
    offer.expiresAt.seconds > now.seconds) {
  // Expires within next 4 hours AND not expired yet
  // AND no reminder sent
  await sendFCMNotification(...);
  await offerRef.update({ reminderSentAt: now });
}
```

**Example Timeline:**
- Activated: Dec 15, 10:00 AM
- Expires: Dec 16, 10:00 AM
- **4h before expiration: Dec 16, 6:00 AM**
- Scheduler runs at: Dec 16, 6:00 AM (or within 15 min after)
- Action: **Send reminder notification**

---

## Timeline Example

Let's say an offer is activated at **10:00 AM on Monday**:

| Time | Scheduler Runs | Action |
|------|----------------|--------|
| Mon 10:00 AM | - | ✅ Offer activated (expires Tue 10:00 AM) |
| Mon 10:15 AM | ✅ | Check: Not time for reminder yet (22h remaining) |
| Mon 10:30 AM | ✅ | Check: Not time for reminder yet |
| ... | ✅ | Checks every 15 min, no action |
| **Tue 6:00 AM** | ✅ | **🔔 REMINDER SENT** (4h remaining) |
| Tue 6:15 AM | ✅ | Check: Reminder already sent |
| ... | ✅ | Checks every 15 min, no action |
| **Tue 10:00 AM** | ✅ | **⏰ AUTO-REJECT** (expired) |

---

## Why This Approach?

### ✅ Advantages:

1. **Simple Setup**: No manual Cloud Scheduler or Pub/Sub configuration
2. **Automatic Deployment**: Deploys with `firebase deploy --only functions`
3. **Cost Effective**: Single scheduled function checks all offers
4. **Reliable**: Firebase manages the scheduling infrastructure
5. **Easy to Debug**: All logic in one place

### ❌ Disadvantages:

1. **15-Minute Granularity**: Actions happen within 15 minutes of target time
   - Reminder sent between 4h-3h45m before expiration
   - Auto-rejection happens between 0h-15m after expiration
2. **Not Precise**: If you need exact-minute scheduling, this won't work

**For this use case (24h offers), 15-minute granularity is perfect!**

---

## Alternative Approach (Not Used)

If you needed **per-offer scheduling** (exact-minute precision):

```javascript
// When activating offer, schedule 2 Cloud Tasks:
const tasks = getCloudTasksClient();

// Task 1: Send reminder at exact time (20h from now)
await tasks.createTask({
  scheduleTime: activatedAt + 20h,
  httpRequest: {
    url: 'https://.../sendOfferReminder',
    body: { offerId }
  }
});

// Task 2: Auto-reject at exact time (24h from now)
await tasks.createTask({
  scheduleTime: activatedAt + 24h,
  httpRequest: {
    url: 'https://.../autoRejectOffer',
    body: { offerId }
  }
});
```

**Why we didn't use this:**
- More complex setup
- More expensive (2 tasks per offer)
- Unnecessary precision for 24-hour offers
- Harder to cancel tasks if client acts early

---

## Monitoring

### View Scheduler Logs

```bash
# View all scheduler executions
firebase functions:log --only checkOffersScheduler

# Real-time logs
firebase functions:log --only checkOffersScheduler --tail
```

### Expected Log Output

```
🔄 Running checkOffersScheduler...
Found 3 active offers

📧 Sending 4h reminder for offer: abc123 (3.8h remaining)
✅ Reminder sent successfully for offer abc123

⏰ Auto-rejecting expired offer: def456
✅ Offer def456 auto-rejected and added to history

✅ checkOffersScheduler completed: Processed 3 active offers
```

---

## Testing the Scheduler

### 1. Manual Trigger (Firebase Console)

1. Go to Firebase Console → Functions
2. Find `checkOffersScheduler`
3. Click "Run Now"

### 2. Local Testing

```bash
# Install Firebase emulator
npm install -g firebase-tools

# Run emulator
firebase emulators:start --only functions,firestore

# Trigger scheduler manually
curl -X POST http://localhost:5001/{project-id}/us-central1/checkOffersScheduler
```

### 3. Create Test Offer with Short Expiration

```javascript
// Temporarily modify activateOffer.js for testing
const expiresAt = new admin.firestore.Timestamp(
    activatedAt.seconds + (10 * 60), // 10 minutes instead of 24 hours
    activatedAt.nanoseconds,
);
```

Then:
1. Activate offer
2. Wait 6 minutes → Reminder should be sent
3. Wait 10 minutes → Offer should be auto-rejected

**Don't forget to change back to 24 hours!**

---

## Deployment

### Deploy Scheduler

```bash
cd functions
firebase deploy --only functions:checkOffersScheduler
```

### Verify Deployment

```bash
# List all scheduled functions
firebase functions:list | grep scheduled

# Check logs
firebase functions:log --only checkOffersScheduler --lines 20
```

---

## Troubleshooting

### Scheduler Not Running

**Check deployment:**
```bash
firebase functions:list | grep checkOffersScheduler
```

Should show: `✓ checkOffersScheduler [scheduled]`

**Check logs for errors:**
```bash
firebase functions:log --only checkOffersScheduler
```

### Reminders Not Sending

**Common issues:**
1. FCM tokens don't exist for client
2. Offer already has `reminderSentAt` set
3. Offer expired before reminder time

**Debug:**
```javascript
// Add debug logs to checkOffersScheduler.js
console.log(`Offer ${offer.offerId} - Expires: ${offer.expiresAt.toDate()}`);
console.log(`Now: ${now.toDate()}`);
console.log(`Four hours later: ${fourHoursLater.toDate()}`);
console.log(`Reminder sent: ${offer.reminderSentAt}`);
```

### Offers Not Auto-Rejecting

**Common issues:**
1. `expiresAt` not set correctly
2. Scheduler not deployed
3. Firestore rules preventing updates

**Verify offer data:**
```bash
# Check offer in Firestore
# expiresAt should be 24h after activatedAt
```

---

## Cost Estimation

**Firebase Functions Pricing:**
- Scheduled functions: 2,000,000 free invocations/month
- After: $0.40 per million invocations

**Our Usage:**
- 1 function × 4 times/hour × 24 hours × 30 days = **2,880 invocations/month**
- **Well within free tier!**

---

## Summary

✅ **No manual setup required**  
✅ **Automatic with Firebase deploy**  
✅ **Handles reminders and auto-rejection**  
✅ **15-minute check interval**  
✅ **Cost-effective and reliable**  

The scheduler architecture is **simple, automatic, and perfect** for 24-hour offers!

---

**Questions?** Check Firebase Functions logs or contact support.

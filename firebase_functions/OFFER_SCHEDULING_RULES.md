# Offer Scheduling Rules & Behavior

## ✅ Implemented Requirements

### 1. Schedule Must Be At Least 1 Minute in Future

**Frontend Validation:**
- `dialog_create_offer.dart` - Validates before creating
- `dialog_edit_offer.dart` - Validates before updating

**Backend Validation:**
- `createOffer.js` - Validates scheduleTime >= now + 60 seconds
- `updateOffer.js` - Validates scheduleTime >= now + 60 seconds

**Error Message:**
```
"La date de planification doit être au moins 1 minute dans le futur"
```

**Behavior:**
- User cannot create/edit offer with schedule time less than 1 minute from now
- Form shows error and prevents submission
- API returns 400 error if validation bypassed

---

### 2. Removing Schedule Cancels Activation Task

**When admin removes schedule:**

1. **Frontend** (`dialog_edit_offer.dart`):
   - User unchecks "Planifier l'activation"
   - `scheduleTime` set to `null`
   - Sent to API

2. **Backend** (`updateOffer.js`):
   ```javascript
   if (scheduleTime === null) {
     // Remove schedule
     updateData.scheduleTime = null;
     scheduleTimeChanged = true;
   }
   ```

3. **Task Cancellation**:
   - Finds existing `activationTaskName` in Firestore
   - Calls Cloud Tasks API to delete task
   - Updates Firestore: `activationTaskName = null`

**Result:**
- ✅ Schedule removed from offer
- ✅ Cloud Task cancelled (won't trigger)
- ✅ Offer stays "pending" (manual activation only)
- ✅ Can be activated manually at any time

---

### 3. Rescheduling Cancels Old & Creates New Task

**When admin changes schedule time:**

1. **Frontend** (`dialog_edit_offer.dart`):
   - User changes date/time
   - New `scheduleTime` sent to API

2. **Backend** (`updateOffer.js`):
   ```javascript
   if (scheduleTime !== undefined && scheduleTime !== null) {
     // Update schedule
     scheduleTimestamp = admin.firestore.Timestamp.fromDate(new Date(scheduleTime));
     // Validate it's at least 1 min in future
     updateData.scheduleTime = scheduleTimestamp;
     scheduleTimeChanged = true;
   }
   ```

3. **Task Management**:
   - **Cancel old task:**
     - Finds existing `activationTaskName`
     - Deletes old Cloud Task
   - **Create new task:**
     - Creates new Cloud Task with new schedule time
     - Generates new `activationTaskName`
     - Updates Firestore with new task name

**Result:**
- ✅ Old schedule cancelled (won't trigger at old time)
- ✅ New schedule created (will trigger at new time)
- ✅ Offer updated with new schedule time
- ✅ Only one active task at any time

---

## 📋 Complete Workflow Examples

### Example 1: Create Scheduled Offer

```
Time: 10:00 AM
Action: Create offer scheduled for 10:05 AM

✅ Validation: 10:05 > 10:01 (at least 1 min) → PASS
✅ Offer created with status "pending"
✅ Cloud Task created: "offer-activate-ABC123"
✅ Firestore: activationTaskName = "offer-activate-ABC123"

Result at 10:05 AM:
→ Cloud Task triggers
→ Offer activated
→ Notification sent
→ Reminder task created (10:05 + 20h)
→ Expiration task created (10:05 + 24h)
```

### Example 2: Remove Schedule

```
Time: 10:02 AM
Offer: Scheduled for 10:05 AM
Action: Edit offer, uncheck "Planifier l'activation"

✅ scheduleTime = null sent to API
✅ Cloud Task "offer-activate-ABC123" cancelled
✅ Firestore: scheduleTime = null, activationTaskName = null

Result:
→ Offer stays "pending"
→ No automatic activation at 10:05
→ Can activate manually anytime
```

### Example 3: Reschedule Offer

```
Time: 10:02 AM
Offer: Currently scheduled for 10:05 AM
Action: Edit offer, change schedule to 10:15 AM

✅ Validation: 10:15 > 10:03 (at least 1 min) → PASS
✅ Old Cloud Task "offer-activate-ABC123" cancelled
✅ New Cloud Task "offer-activate-DEF456" created for 10:15
✅ Firestore: 
   - scheduleTime = 10:15
   - activationTaskName = "offer-activate-DEF456"

Result at 10:05 AM:
→ Nothing happens (old task cancelled)

Result at 10:15 AM:
→ New task triggers
→ Offer activated
```

### Example 4: Try to Schedule Too Soon

```
Time: 10:00:30
Action: Try to schedule for 10:00:45 (15 seconds from now)

❌ Validation FAILS: 10:00:45 < 10:01:30 (not 1 min)
❌ Error: "La date de planification doit être au moins 1 minute dans le futur"
❌ Form submission blocked

Result:
→ Offer not created/updated
→ User must select time at least 1 min in future
```

---

## 🔧 Technical Details

### Frontend Validation Logic

```dart
final now = DateTime.now();
final oneMinuteFromNow = now.add(const Duration(minutes: 1));

if (_selectedDateTime!.isBefore(oneMinuteFromNow)) {
  // Show error
  return;
}
```

### Backend Validation Logic

```javascript
const now = admin.firestore.Timestamp.now();
const oneMinuteFromNow = now.seconds + 60;

if (scheduleTimestamp.seconds < oneMinuteFromNow) {
  return res.status(400).json({
    error: "La date de planification doit être au moins 1 minute dans le futur"
  });
}
```

### Task Cancellation Logic

```javascript
if (offer.activationTaskName) {
  try {
    const oldTaskPath = tasksClient.taskPath(project, location, queue, offer.activationTaskName);
    await tasksClient.deleteTask({name: oldTaskPath});
    console.log(`✅ Cancelled old activation task`);
  } catch (deleteError) {
    console.log(`⚠️  Old activation task may not exist`);
    // Not a failure - task might have already executed or been deleted
  }
}
```

---

## 🎯 Key Points

1. **Minimum 1 Minute Buffer**
   - Prevents scheduling in immediate past/present
   - Allows time for API call, task creation
   - Validated on both frontend and backend

2. **Task Lifecycle**
   - One task per scheduled offer
   - Task name stored in Firestore
   - Tasks automatically cancelled when no longer needed
   - Failed cancellations logged but not fatal

3. **Flexibility**
   - Can remove schedule (revert to manual)
   - Can reschedule (change time)
   - Can activate manually (overrides schedule)
   - Old tasks always cancelled before new ones created

4. **Idempotency**
   - Safe to call cancel even if task doesn't exist
   - Multiple reschedules handled correctly
   - No orphaned tasks

---

## 🚀 Deployment

After implementing these changes, deploy:

```bash
cd /Users/tchisky/StudioProjects/depotcamp_apis
firebase deploy --only functions:createOffer,functions:updateOffer
```

Flutter app will automatically use new validation on next run.

---

**Document Version:** 1.0  
**Last Updated:** December 16, 2024  
**Status:** ✅ Implemented & Ready

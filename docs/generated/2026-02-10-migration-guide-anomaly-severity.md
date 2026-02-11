# Migration Guide: Anomaly Severity Levels

**Target Audience:** System Administrator / DevOps  
**Estimated Time:** 5-10 minutes  
**Risk Level:** Low (Non-destructive operation)

---

## Overview

This guide walks you through deploying the new anomaly severity levels feature and migrating existing data.

---

## Prerequisites

Before starting, ensure you have:
- [ ] Firebase CLI installed (`npm install -g firebase-tools`)
- [ ] Authenticated with Firebase (`firebase login`)
- [ ] Access to Firebase project console
- [ ] Backup of Firestore data (recommended)
- [ ] Node.js and npm installed

---

## Deployment Steps

### Step 1: Deploy Firebase Cloud Functions

Navigate to your Firebase Functions directory and deploy the updated functions:

```bash
cd firebase_functions/functions

# Install dependencies (if needed)
npm install

# Go back to firebase_functions root
cd ..

# Deploy all functions
firebase deploy --only functions

# Or deploy specific functions if preferred
firebase deploy --only functions:addAnomaly,functions:updateAnomaly,functions:migrateAnomalySeverityLevels
```

**Expected Output:**
```
✔  functions[addAnomaly(us-central1)] Successful update operation.
✔  functions[updateAnomaly(us-central1)] Successful update operation.
✔  functions[migrateAnomalySeverityLevels(us-central1)] Successful create operation.
✔  Deploy complete!
```

**Time:** ~2-3 minutes

---

### Step 2: Run Data Migration

After functions are deployed, run the migration to update existing anomalies:

#### Option A: Using cURL (Recommended)

```bash
# Get your function URL from Firebase Console or CLI
# Format: https://<region>-<project-id>.cloudfunctions.net/migrateAnomalySeverityLevels

curl -X POST https://us-central1-your-project-id.cloudfunctions.net/migrateAnomalySeverityLevels
```

#### Option B: Using Firebase Console

1. Go to Firebase Console → Functions
2. Find `migrateAnomalySeverityLevels` function
3. Click on the function name
4. Go to "Testing" tab (if available) or copy the trigger URL
5. Use browser or Postman to send a POST request

#### Option C: Using Firebase Functions Shell

```bash
firebase functions:shell

# In the shell, run:
migrateAnomalySeverityLevels()
```

**Expected Response:**
```json
{
  "success": "Migration completed successfully",
  "totalProcessed": 42,
  "updatedCount": 42,
  "skippedCount": 0,
  "message": "42 anomalies updated with default severity \"mineur\""
}
```

**Time:** ~1 minute (depends on number of anomalies)

---

### Step 3: Verify Migration

Check that the migration was successful:

#### Using Firebase Console

1. Go to Firebase Console → Firestore Database
2. Open the `anomalies` collection
3. Click on any document
4. Verify `severityLevel` field exists with value "mineur"
5. Check multiple documents to confirm

#### Using Firebase CLI

```bash
# Query Firestore to check a sample document
firebase firestore:get anomalies --limit 1
```

**What to Look For:**
- All anomaly documents should have `severityLevel: "mineur"`
- `updatedAt` timestamp should be recent
- No documents should be missing the field

---

### Step 4: Deploy Backoffice Application

Build and deploy the updated backoffice:

```bash
cd backoffice

# Get dependencies
flutter pub get

# Build for web
flutter build web

# Deploy to Firebase Hosting (if using Firebase Hosting)
firebase deploy --only hosting:backoffice

# Or deploy to your hosting platform
```

**Test in Backoffice:**
1. Log in to backoffice
2. Open "Add Anomaly" dialog
3. Verify severity dropdown appears
4. Try creating anomaly with different severities
5. Open "Edit Anomaly" dialog on existing anomaly
6. Verify current severity is shown and can be changed

---

### Step 5: Deploy Mobile Application

Build and deploy the mobile app:

```bash
# Get dependencies
flutter pub get

# Build for Android
flutter build apk --release
# Or for app bundle
flutter build appbundle --release

# Build for iOS
flutter build ios --release

# Deploy to stores or distribute to testers
```

**Test in Mobile App:**
1. Open anomalies report screen
2. Verify severity badges appear on all items
3. Check colors match specifications (red/yellow/green)
4. Verify layout looks correct
5. Test with anomalies of different severities

---

## Rollback Plan

If issues occur, follow these steps:

### Immediate Rollback (Functions Only)

```bash
# Revert to previous Firebase Functions deployment
firebase functions:rollback migrateAnomalySeverityLevels
firebase functions:rollback addAnomaly
firebase functions:rollback updateAnomaly
```

### Full Rollback (All Components)

1. **Revert Cloud Functions:**
   ```bash
   git revert <commit-hash>
   firebase deploy --only functions
   ```

2. **Revert Backoffice:**
   - Deploy previous backoffice version
   - Or temporarily hide severity fields in UI

3. **Revert Mobile App:**
   - Release previous app version
   - Or use feature flags to disable severity display

4. **Database (Optional):**
   - Migration is non-destructive
   - Leave `severityLevel` field as-is
   - Future anomalies will still work without it

---

## Troubleshooting

### Issue: Migration Function Returns Error

**Symptom:** HTTP 500 or error message in response

**Solution:**
1. Check Cloud Functions logs:
   ```bash
   firebase functions:log --only migrateAnomalySeverityLevels
   ```
2. Verify Firestore permissions
3. Check for connection issues
4. Try running migration again (it's idempotent)

### Issue: Some Anomalies Not Updated

**Symptom:** Response shows `skippedCount > 0` unexpectedly

**Possible Causes:**
- Migration already ran before
- Some documents manually updated

**Solution:**
- Manually check skipped documents in Firestore
- If needed, update manually or run migration again

### Issue: Mobile App Not Showing Severity Badges

**Symptom:** Red X icon still appears instead of severity badge

**Solution:**
1. Clear app cache and restart
2. Verify `severityLevel` exists in Firestore documents
3. Check app version (ensure updated version is installed)
4. Review logs for parsing errors

### Issue: Backoffice Dropdown Not Working

**Symptom:** Cannot select severity or form validation fails

**Solution:**
1. Clear browser cache
2. Hard refresh (Ctrl+Shift+R or Cmd+Shift+R)
3. Check browser console for errors
4. Verify backoffice is latest version

---

## Verification Checklist

After deployment, verify each component:

### ✅ Firebase Functions
- [ ] Functions deployed successfully
- [ ] Migration completed without errors
- [ ] Test creating anomaly with severity via API
- [ ] Test updating anomaly severity via API
- [ ] Check Cloud Functions logs for errors

### ✅ Firestore Database
- [ ] All anomalies have `severityLevel` field
- [ ] Default value is "mineur" for existing anomalies
- [ ] New anomalies save with correct severity
- [ ] Updates to severity work correctly

### ✅ Backoffice
- [ ] Add dialog shows severity dropdown
- [ ] Dropdown is marked as required
- [ ] All three severity options display correctly
- [ ] Creating anomaly includes severity
- [ ] Edit dialog shows current severity
- [ ] Changing severity updates database

### ✅ Mobile App
- [ ] Severity badges display on all anomalies
- [ ] Colors match specifications (red/yellow/green)
- [ ] Layout doesn't break with badges
- [ ] Existing anomalies show green MINEUR badge
- [ ] New anomalies show correct severity badge

---

## Post-Deployment Tasks

After successful deployment:

1. **Monitor Logs:**
   ```bash
   # Monitor for first 24 hours
   firebase functions:log --only addAnomaly,updateAnomaly
   ```

2. **Check Analytics:**
   - Monitor anomaly creation rate
   - Check for errors or failed operations
   - Verify no spike in API errors

3. **User Communication:**
   - Notify backoffice users about new severity field
   - Provide guidelines on when to use each severity level
   - Update training materials if needed

4. **Cleanup (After 1 Week):**
   - Remove migration function if no longer needed:
     ```bash
     # Comment out in index.js
     firebase deploy --only functions
     ```

---

## Support Information

### Important Files
- Migration script: `firebase_functions/functions/migrateAnomalySeverityLevels.js`
- Documentation: `docs/generated/2026-02-10-anomaly-severity-levels-feature.md`
- Add dialog: `backoffice/lib/ui/widgets/dialog_add_anomaly.dart`
- Severity enum: `lib/anomaly/domain/entities/anomaly_severity.dart`

### Useful Commands

```bash
# View function logs
firebase functions:log

# Check Firestore data
firebase firestore:get anomalies/<document-id>

# Redeploy specific function
firebase deploy --only functions:migrateAnomalySeverityLevels

# Check function status
firebase functions:list
```

### Getting Help

If issues persist:
1. Check Cloud Functions logs for detailed errors
2. Review Firestore security rules
3. Verify API endpoints are accessible
4. Contact development team with:
   - Error messages
   - Function logs
   - Steps to reproduce

---

## Expected Timeline

| Task | Duration | Status |
|------|----------|--------|
| Deploy Cloud Functions | 2-3 min | ⏳ |
| Run Migration | 1-2 min | ⏳ |
| Verify Migration | 2-3 min | ⏳ |
| Deploy Backoffice | 5-10 min | ⏳ |
| Deploy Mobile App | Variable | ⏳ |
| Testing & Verification | 10-15 min | ⏳ |
| **Total** | **~30-40 min** | ⏳ |

---

## Success Criteria

Migration is successful when:
- ✅ All Cloud Functions deployed without errors
- ✅ Migration returns success response
- ✅ All anomalies in Firestore have `severityLevel` field
- ✅ Backoffice can create/edit anomalies with severity
- ✅ Mobile app displays severity badges correctly
- ✅ No increase in error rates or crashes
- ✅ Users can interact with feature normally

---

## Notes

- **Safe to Run Multiple Times:** Migration is idempotent and can be run multiple times safely
- **No Downtime:** Migration can run while app is in use (existing features still work)
- **Backward Compatible:** Old app versions will still work (just won't show severity)
- **Non-Destructive:** Migration only adds fields, doesn't delete or modify existing data

---

**Last Updated:** 2026-02-10  
**Version:** 1.0  
**Author:** Development Team

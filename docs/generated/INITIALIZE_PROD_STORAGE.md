# Initialize Firebase Storage for Production

**Issue**: Firebase Storage not initialized on prod project  
**Error**: `Firebase Storage has not been set up on project 'depotcamp-prod'`  
**Solution**: Initialize Storage via Firebase Console

---

## Step-by-Step Instructions

### Step 1: Open Firebase Console

Go to: **https://console.firebase.google.com/project/depotcamp-prod/storage**

### Step 2: Click "Get Started"

You should see a welcome screen with a **"Get Started"** button.

Click it!

### Step 3: Choose Security Rules

A dialog will appear asking about security rules:

**Select**: "Start in production mode" (we'll deploy our custom rules immediately after)

Click **"Next"**

### Step 4: Choose Storage Location

Select a location close to your users:

- **For Europe**: `europe-west1` (Belgium) or `europe-west3` (Frankfurt)
- **For US**: `us-central1` (Iowa)
- **For Multi-region**: `us` or `eu`

**Recommended for DepotCamp**: `europe-west1` (if your users are in Europe/Africa)

Click **"Done"**

### Step 5: Wait for Initialization

Firebase will create the storage bucket. This takes 10-30 seconds.

You'll see: "Creating storage bucket..."

✅ When complete, you'll see the Storage dashboard.

### Step 6: Deploy Custom Rules

Now run the deployment script:

```bash
cd /Users/tchisky/StudioProjects/DepotCamp
./deploy-storage-prod.sh
```

Or manually:

```bash
firebase deploy --only storage --project prod
```

**Expected output**:
```
✔  storage: released rules storage.rules to firebase.storage
✔  Deploy complete!
```

---

## Quick Command (All Steps via CLI)

If you prefer command-line, you can try:

```bash
cd /Users/tchisky/StudioProjects/DepotCamp

# This might prompt you to initialize if not done
firebase init storage --project prod

# Then deploy rules
firebase deploy --only storage --project prod
```

---

## Verification

After initialization and deployment:

1. **Check Firebase Console**
   - Go to: https://console.firebase.google.com/project/depotcamp-prod/storage
   - Should see "Files" tab (not "Get Started" button)

2. **Check Rules**
   - Click "Rules" tab
   - Should see your custom rules with `chats/` and `anomalies/` paths

3. **Test Upload**
   - Run mobile app in prod mode
   - Try uploading a chat attachment
   - Should work! ✅

---

## What Happens During Initialization

1. **Storage Bucket Created**
   - Bucket name: `depotcamp-prod.appspot.com`
   - Location: Selected region

2. **Default Rules Applied**
   - Temporary locked-down rules
   - We replace these with our custom rules immediately

3. **APIs Enabled**
   - Firebase Storage API
   - Cloud Storage API

---

## After Initialization

Your storage structure will look like:

```
gs://depotcamp-prod.appspot.com/
│
├── chats/
│   └── {clientUid}/
│       └── {messageId}/
│           └── {filename}
│
└── anomalies/
    └── {clientUid}/
        └── {anomalyId}.jpg
```

---

## Estimated Time

- **Initialization**: 10-30 seconds
- **Rule Deployment**: 10-15 seconds
- **Total**: ~1 minute

---

## Troubleshooting

### Issue: Don't see "Get Started" button

**Means**: Storage is already initialized!

**Action**: Just deploy rules directly:
```bash
./deploy-storage-prod.sh
```

### Issue: "Permission denied" during init

**Means**: You need Owner or Editor role on the project

**Action**: 
1. Go to: https://console.cloud.google.com/iam-admin/iam?project=depotcamp-prod
2. Check you have "Editor" or "Owner" role
3. If not, ask project owner to add you

### Issue: "Billing not enabled"

**Means**: Firebase Storage requires billing (has free tier)

**Action**:
1. Go to: https://console.firebase.google.com/project/depotcamp-prod/settings/billing
2. Set up billing account
3. Free tier: 5GB storage, 1GB/day download (should be plenty)

---

## Next Steps

After initialization:

1. ✅ Initialize Storage (via Console or CLI)
2. ✅ Deploy custom rules (`./deploy-storage-prod.sh`)
3. ✅ Test chat attachments on prod
4. ✅ Verify in Firebase Console

---

## Summary

**Why this is needed**: Firebase Storage is a separate service that needs explicit initialization before use.

**Dev vs Prod**: Dev project already has Storage initialized, Prod doesn't.

**One-time setup**: You only need to do this once per project.

---

*Created: January 27, 2026*  
*Purpose: Initialize Firebase Storage on production project*

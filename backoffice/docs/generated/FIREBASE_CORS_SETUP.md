# Firebase Storage CORS Configuration

## Problem
Images and videos fail to load in the web app with the error:
```
HTTP request failed, statusCode: 0
```

This is a **CORS (Cross-Origin Resource Sharing)** issue. Firebase Storage blocks requests from web apps unless CORS is properly configured.

## Why It Happens
- Direct navigation (opening in new tab) works ✅
- Loading images/videos through the web app fails ❌
- This is because web apps make fetch requests that require CORS headers

## Solution

### Step 1: Create a CORS Configuration File

Create a file named `cors.json` with the following content:

```json
[
  {
    "origin": ["*"],
    "method": ["GET", "HEAD"],
    "maxAgeSeconds": 3600
  }
]
```

**For production**, replace `"*"` with your actual domain:
```json
[
  {
    "origin": [
      "https://yourdomain.com",
      "https://www.yourdomain.com"
    ],
    "method": ["GET", "HEAD"],
    "maxAgeSeconds": 3600
  }
]
```

### Step 2: Apply CORS Configuration

You need to apply this configuration to your Firebase Storage bucket using `gsutil`.

#### Option A: Using Google Cloud Shell (Easiest)

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Click the Cloud Shell icon (top right)
4. Run these commands:

```bash
# Upload the cors.json file
cat > cors.json << 'EOF'
[
  {
    "origin": ["*"],
    "method": ["GET", "HEAD"],
    "maxAgeSeconds": 3600
  }
]
EOF

# Apply CORS configuration
gsutil cors set cors.json gs://depot-camp---dev.firebasestorage.app
```

#### Option B: Using Local `gsutil` Tool

1. Install [Google Cloud SDK](https://cloud.google.com/sdk/docs/install)
2. Authenticate:
```bash
gcloud auth login
```
3. Set your project:
```bash
gcloud config set project depot-camp---dev
```
4. Apply CORS:
```bash
gsutil cors set cors.json gs://depot-camp---dev.firebasestorage.app
```

### Step 3: Verify Configuration

Check if CORS is applied:
```bash
gsutil cors get gs://depot-camp---dev.firebasestorage.app
```

You should see your CORS configuration printed out.

### Step 4: Test

1. Clear your browser cache (Ctrl+Shift+Delete)
2. Reload your web app
3. Images and videos should now load properly! ✅

## Alternative Temporary Workaround

Until CORS is configured, the app now shows a clickable placeholder for images on web that opens them in a new tab. This bypasses CORS restrictions.

## For Multiple Environments

If you have both dev and prod buckets:

**Dev:**
```bash
gsutil cors set cors.json gs://depot-camp---dev.firebasestorage.app
```

**Prod:**
```bash
gsutil cors set cors.json gs://depotcamp-prod.firebasestorage.app
```

## Security Note

Using `"origin": ["*"]` allows any website to load your images. For production, specify exact domains:

```json
{
  "origin": [
    "https://yourapp.com",
    "https://www.yourapp.com",
    "https://yourapp.web.app",
    "https://yourapp.firebaseapp.com"
  ],
  "method": ["GET", "HEAD"],
  "maxAgeSeconds": 3600
}
```

## Troubleshooting

### Still Not Working?
1. Clear browser cache completely
2. Try incognito/private mode
3. Check browser console for errors
4. Verify CORS with: `gsutil cors get gs://your-bucket-name`

### Permission Denied?
Make sure you have the correct permissions on the Google Cloud project:
- Storage Admin or
- Storage Object Admin

Contact your project owner if you don't have access.

## References
- [Firebase Storage CORS Documentation](https://firebase.google.com/docs/storage/web/download-files#cors_configuration)
- [Google Cloud CORS Configuration](https://cloud.google.com/storage/docs/configuring-cors)


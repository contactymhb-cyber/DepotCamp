# Quick Start: Deploy Flutter Web to Netlify

## Problem
Netlify error: `flutter: command not found`

## Solution (3 Steps)

### Step 1: Build Locally
```bash
cd /Users/tchisky/StudioProjects/depotcamp_backoffice
./build-for-netlify.sh
```

### Step 2: Commit Build Files
```bash
# Allow build folder in Git (one-time setup)
git add -f build/web

# Commit
git add netlify.toml build-for-netlify.sh
git commit -m "Add pre-built Flutter web for Netlify"
git push
```

### Step 3: Done!
Netlify will automatically deploy the pre-built files.

---

## For Future Updates

```bash
./build-for-netlify.sh  # Rebuild
git add build/web       # Add changes  
git commit -m "Update"  # Commit
git push                # Auto-deploy on Netlify
```

---

## Files Created

- ✅ `netlify.toml` - Netlify config (no build command)
- ✅ `build-for-netlify.sh` - Build script
- ✅ Updated deployment guide

---

## Why This Works

- ❌ Netlify doesn't have Flutter → Can't build
- ✅ Build locally → Commit files → Netlify serves them
- ✅ Fast, reliable, no build failures

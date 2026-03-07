# Flutter Web Netlify Deployment - Updated Guide

## 🐛 The Problem

Netlify doesn't have Flutter installed by default, so `flutter build web` fails with:
```
bash: line 1: flutter: command not found
```

---

## ✅ Solution: Deploy Pre-Built Files (Recommended)

Since Flutter isn't available on Netlify, we'll build locally and commit the built files.

### Step 1: Build Locally

```bash
cd /Users/tchisky/StudioProjects/depotcamp_backoffice

# Run the build script
./build-for-netlify.sh

# OR manually:
flutter clean
flutter pub get
flutter build web --release --web-renderer canvaskit
```

### Step 2: Allow build/web in Git

By default, the `build/` folder is in `.gitignore`. We need to allow `build/web`:

**Option A: Modify .gitignore**

Add this to your `.gitignore`:
```
# Allow build/web for Netlify deployment
!build/web/
!build/web/**
```

**Option B: Force add (quick fix)**

```bash
git add -f build/web
```

### Step 3: Commit and Push 

```bash
# Add built files
git add build/web
git add netlify.toml
git add build-for-netlify.sh

# Commit
git commit -m "Add pre-built Flutter web for Netlify deployment"

# Push
git push origin main
```

### Step 4: Configure Netlify

The `netlify.toml` is already configured to:
- Publish from `build/web` ✅
- No build command (files are pre-built) ✅
- Handle routing redirects ✅

Netlify will automatically deploy!

---

## 🔄 Updating Your App

Every time you make changes:

```bash
# 1. Make your code changes in lib/

# 2. Build
./build-for-netlify.sh

# 3. Commit and push
git add build/web
git commit -m "Update: [describe your changes]"
git push
```

---

## 🎯 Alternative: Install Flutter on Netlify (Advanced)

If you want Netlify to build Flutter (not recommended - slow & complex):

<details>
<summary>Click to see advanced setup</summary>

### Create `netlify-build.sh`:

```bash
#!/bin/bash
set -e

# Install Flutter
if [ ! -d "$HOME/flutter" ]; then
    echo "Installing Flutter..."
    cd $HOME
    git clone https://github.com/flutter/flutter.git -b stable --depth 1
    export PATH="$PATH:$HOME/flutter/bin"
    flutter doctor
    flutter config --enable-web
fi

export PATH="$PATH:$HOME/flutter/bin"

# Build
echo "Building Flutter web..."
flutter pub get
flutter build web --release --web-renderer canvaskit

echo "Build complete!"
```

### Update `netlify.toml`:

```toml
[build]
  publish = "build/web"
  command = "bash netlify-build.sh"

[build.environment]
  # Use cached Flutter installation
  NODE_VERSION = "18"
```

**Downsides:**
- ⏱️ First build takes 10+ minutes
- 💾 Uses a lot of build minutes
- 🐛 More prone to errors
- 🔄 Cache can break

**Recommendation:** Just deploy pre-built files instead! ✅

</details>

---

## 📋 Quick Reference

### Build Script
```bash
./build-for-netlify.sh
```

### Check Build Output
```bash
ls -la build/web/

# Should see:
# - flutter_bootstrap.js ← Must exist!
# - main.dart.js
# - index.html
# - assets/
```

### Force Add Build Folder
```bash
git add -f build/web
git commit -m "Deploy Flutter web build"
git push
```

### Check Netlify Logs
1. Go to Netlify Dashboard
2. Click on your site
3. Go to "Deploys"
4. Click latest deploy
5. Check "Deploy log"

---

## 🔍 Troubleshooting

### Issue: "flutter: command not found" on Netlify

**Cause:** Flutter not installed on Netlify servers

**Fix:** Use pre-built approach (recommended above)

### Issue: Build folder not in Git

**Cause:** `build/` is in `.gitignore`

**Fix:**
```bash
# Either modify .gitignore to allow build/web
# OR force add:
git add -f build/web
```

### Issue: Changes not showing on Netlify

**Cause:** Forgot to rebuild before committing

**Fix:**
```bash
./build-for-netlify.sh  # Rebuild
git add build/web       # Add changes
git commit -m "Update"  # Commit
git push                # Deploy
```

### Issue: Netlify shows old version

**Cause:** Browser cache

**Fix:**
1. Hard refresh: Cmd+Shift+R (Mac) or Ctrl+Shift+R (Windows)
2. Clear site data in browser
3. Check deploy on Netlify dashboard

---

## ✅ Deployment Checklist

Before each deployment:

- [ ] Make code changes in `lib/`
- [ ] Update `web/index.html` if needed (Firebase config, etc.)
- [ ] Run `./build-for-netlify.sh`
- [ ] Verify `build/web/flutter_bootstrap.js` exists
- [ ] Check `build/web/index.html` has correct config
- [ ] Test locally: `cd build/web && python3 -m http.server`
- [ ] Commit: `git add build/web`
- [ ] Push: `git push`
- [ ] Verify on Netlify
- [ ] Test on production URL
- [ ] Hard refresh browser (Cmd+Shift+R)

---

## 🎯 Why This Approach?

**Pre-built deployment is better because:**

✅ **Fast deploys** - No build time on Netlify  
✅ **No build failures** - Build locally where Flutter is installed  
✅ **Predictable** - Same result every time  
✅ **Free** - No Netlify build minutes used  
✅ **Simple** - Just push files, no complex scripts  

**Downside:** Need to rebuild manually before each deploy  
**Solution:** Use the `build-for-netlify.sh` script!

---

## 📊 File Sizes

After building, `build/web` folder is ~15-30 MB:
- `main.dart.js`: 3-10 MB (your app)
- `canvaskit/`: ~10 MB (rendering engine)
- `assets/`: 1-5 MB (images, fonts, etc.)

This is normal for Flutter web apps.

---

## 🌐 Production vs Development

### For Multiple Environments:

**Development:**
```bash
# Use dev Firebase config in web/index.html
flutter build web --release --dart-define=ENV=dev
git add build/web
git commit -m "Deploy dev"
git push dev-branch
```

**Production:**
```bash
# Use prod Firebase config in web/index.html
flutter build web --release --dart-define=ENV=prod
git add build/web
git commit -m "Deploy prod"
git push main
```

Configure different branches in Netlify:
- Branch: `main` → `your-site.netlify.app`
- Branch: `dev-branch` → `dev--your-site.netlify.app`

---

## 🆘 Still Having Issues?

1. ✅ Verify local build works:
   ```bash
   cd build/web
   python3 -m http.server 8000
   # Open http://localhost:8000
   ```

2. ✅ Check files are in Git:
   ```bash
   git ls-files build/web | head -20
   ```

3. ✅ Check Netlify config:
   ```bash
   cat netlify.toml
   ```

4. ✅ Check Netlify deploy logs in dashboard

5. ✅ Verify `flutter_bootstrap.js` exists:
   ```bash
   ls -lh build/web/flutter_bootstrap.js
   ```

---

**Document Version:** 2.0  
**Last Updated:** December 20, 2024  
**Method:** Pre-built deployment (no Flutter on Netlify)  
**Status:** ✅ Production ready

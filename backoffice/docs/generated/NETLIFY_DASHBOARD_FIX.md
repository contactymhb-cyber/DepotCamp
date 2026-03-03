# URGENT FIX: Clear Netlify Dashboard Build Command

## The Problem

Your `netlify.toml` is correct (no build command), but Netlify dashboard has this:

```
Build command: flutter build web --release -t lib/main_dev.dart
```

The dashboard setting **overrides** the netlify.toml file!

## The Fix

### Go to Netlify Dashboard:

1. Open: https://app.netlify.com
2. Select your site: `depotcamp-dev` or similar
3. Click: **Site settings** or **Site configuration**
4. Navigate to: **Build & deploy** → **Build settings**
5. Find: **Build command** field
6. **DELETE** the entire command (leave blank)
7. Click: **Save**

### Alternative: Set to Empty via UI

If you can't leave it blank, set it to:
```
echo "Deploying pre-built files"
```

This harmless command will succeed.

## Verify Settings Should Be:

| Setting | Value |
|---------|-------|
| Build command | **(blank)** or `echo "Deploying pre-built files"` |
| Publish directory | `build/web` |
| Base directory | **(blank)** |

## After Fixing:

1. Click "Save"
2. Trigger a new deploy: **Deploys** → **Trigger deploy** → **Deploy site**
3. Should succeed! ✅

---

**Why this happened:** You set a build command in Netlify UI before, and it takes precedence over netlify.toml.

**The fix:** Clear it so netlify.toml is used instead.

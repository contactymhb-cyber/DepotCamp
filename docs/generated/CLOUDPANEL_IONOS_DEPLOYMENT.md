# Deployment Guide: Flutter Backoffice to CloudPanel (IONOS)

**Complete A-Z guide for deploying the DepotCamp Backoffice to CloudPanel on IONOS**

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Step 1: Build Flutter Web App Locally](#step-1-build-flutter-web-app-locally)
3. [Step 2: Access CloudPanel](#step-2-access-cloudpanel)
4. [Step 3: Create a New Site](#step-3-create-a-new-site)
5. [Step 4: Upload Files to Server](#step-4-upload-files-to-server)
6. [Step 5: Configure Nginx](#step-5-configure-nginx)
7. [Step 6: SSL Certificate](#step-6-ssl-certificate)
8. [Step 7: Test Deployment](#step-7-test-deployment)
9. [Troubleshooting](#troubleshooting)
10. [Continuous Deployment](#continuous-deployment)

---

## Prerequisites

### What You Need

- ✅ IONOS VPS/dedicated server with CloudPanel installed
- ✅ CloudPanel login credentials (username & password)
- ✅ Domain name pointing to your IONOS server IP
- ✅ Flutter SDK installed on your local machine
- ✅ FTP/SFTP client (FileZilla, Cyberduck) OR Git access
- ✅ SSH access to server (optional but recommended)

### Check Your Server

1. Verify CloudPanel is accessible: `https://your-server-ip:8443` or `https://panel.yourdomain.com:8443`
2. Note your CloudPanel credentials
3. Ensure your domain DNS is pointing to your server's IP address

---

## Step 1: Build Flutter Web App Locally

### 1.1 Navigate to Backoffice Directory

```bash
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice
```

### 1.2 Clean Previous Builds

```bash
flutter clean
```

### 1.3 Get Dependencies

```bash
flutter pub get
```

### 1.4 Build for Production

**For PRODUCTION (Firebase Prod):**
```bash
flutter build web --release -t lib/main_prod.dart --base-href /
```

**For DEV (Firebase Dev):**
```bash
flutter build web --release -t lib/main_dev.dart --base-href /
```

> ⚠️ **Important**: Use `main_prod.dart` for production deployment!

### 1.5 Verify Build Output

Check that the build was successful:
```bash
ls -lh build/web/
```

You should see files like:
- `index.html`
- `flutter_bootstrap.js`
- `main.dart.js`
- `assets/` folder
- `canvaskit/` folder

### 1.6 Create Deployment Archive

```bash
cd build/web
zip -r backoffice-web.zip .
```

This creates `backoffice-web.zip` containing all web files.

---

## Step 2: Access CloudPanel

### 2.1 Login to CloudPanel

1. Open your browser and navigate to:
   ```
   https://your-server-ip:8443
   ```
   OR
   ```
   https://panel.yourdomain.com:8443
   ```

2. Enter your CloudPanel credentials:
   - **Username**: Your CloudPanel admin username
   - **Password**: Your CloudPanel admin password

3. Click **"Sign In"**

### 2.2 Familiarize with Dashboard

Once logged in, you'll see:
- **Sites**: Manage your websites
- **Databases**: MySQL/MariaDB management
- **Users**: FTP/SSH users
- **Cron Jobs**: Scheduled tasks
- **SSL**: Certificate management

---

## Step 3: Create a New Site

### 3.1 Navigate to Sites

1. In CloudPanel dashboard, click **"Sites"** in the left menu
2. Click **"Add Site"** button (top right)

### 3.2 Configure Site Settings

Fill in the form:

**Domain & Subdomain:**
- **Domain Name**: `backoffice.yourdomain.com` (or your chosen domain)
- **Site User**: Leave default or create a custom username (e.g., `depotcamp`)
- **Site User Password**: Generate a strong password (save it!)

**Application:**
- **Type**: Select **"Static HTML"** or **"PHP"** (both work for static files)
- **Version**: (Not critical for static files)

**Document Root:**
- Leave as default: `/home/[username]/htdocs/[domain]/`

### 3.3 Create the Site

1. Click **"Add Site"**
2. Wait for CloudPanel to create the site (15-30 seconds)
3. Note the confirmation message with FTP/SFTP credentials

### 3.4 Important: Note Your Credentials

CloudPanel will display:
```
✓ Site created successfully!

FTP/SFTP Details:
- Host: your-server-ip OR yourdomain.com
- Port: 22 (SFTP) or 21 (FTP)
- Username: [site-user]
- Password: [the password you set]
- Document Root: /home/[site-user]/htdocs/backoffice.yourdomain.com/
```

**Save these credentials!**

---

## Step 4: Upload Files to Server

### Method A: Using SFTP (Recommended)

#### 4.1 Using FileZilla

1. **Open FileZilla** (or download from https://filezilla-project.org/)

2. **Connect to Server:**
   - **Host**: `sftp://your-server-ip` or `sftp://yourdomain.com`
   - **Username**: Your site user (from Step 3.4)
   - **Password**: Your site password
   - **Port**: `22`

3. **Navigate to Document Root:**
   - Remote path: `/home/[site-user]/htdocs/backoffice.yourdomain.com/`

4. **Clear Default Files:**
   - Delete the default `index.html` file

5. **Upload Flutter Build:**
   - **Option A - Upload ZIP:**
     - Upload `backoffice-web.zip` (created in Step 1.6)
     - SSH into server and unzip (see below)
   
   - **Option B - Upload Directly:**
     - Select all files from local: `DepotCamp/backoffice/build/web/`
     - Drag and drop to remote: `/home/[site-user]/htdocs/backoffice.yourdomain.com/`
     - Wait for upload to complete (may take 5-15 minutes)

#### 4.2 Unzip via SSH (if you uploaded ZIP)

1. **Connect via SSH:**
   ```bash
   ssh [site-user]@your-server-ip
   ```

2. **Navigate to site directory:**
   ```bash
   cd ~/htdocs/backoffice.yourdomain.com/
   ```

3. **Unzip files:**
   ```bash
   unzip backoffice-web.zip
   rm backoffice-web.zip
   ```

4. **Verify files:**
   ```bash
   ls -la
   ```
   You should see: `index.html`, `flutter_bootstrap.js`, `assets/`, etc.

### Method B: Using Git (Advanced)

#### 4.1 Setup Git Repository

1. **Initialize Git in build directory (locally):**
   ```bash
   cd /Users/tchisky/StudioProjects/DepotCamp/backoffice/build/web
   git init
   git add .
   git commit -m "Initial Flutter web build"
   ```

2. **Push to GitHub/GitLab:**
   ```bash
   git remote add origin https://github.com/yourusername/depotcamp-backoffice-web.git
   git push -u origin main
   ```

#### 4.2 Clone on Server

1. **SSH into server:**
   ```bash
   ssh [site-user]@your-server-ip
   ```

2. **Navigate to site directory:**
   ```bash
   cd ~/htdocs/backoffice.yourdomain.com/
   ```

3. **Clone repository:**
   ```bash
   git clone https://github.com/yourusername/depotcamp-backoffice-web.git .
   ```

---

## Step 5: Configure Nginx

### 5.1 Access Nginx Configuration

1. In CloudPanel, go to **Sites**
2. Click on your site: `backoffice.yourdomain.com`
3. Navigate to **"Vhost"** tab

### 5.2 Update Nginx Configuration

Replace the entire vhost configuration with:

```nginx
server {
    listen 80;
    listen [::]:80;
    
    server_name backoffice.yourdomain.com;
    root /home/[site-user]/htdocs/backoffice.yourdomain.com;
    
    index index.html;
    
    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
    
    # Security headers
    add_header X-Frame-Options "DENY" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer" always;
    
    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
    
    # Cache assets folder
    location /assets/ {
        expires 1y;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
    
    # Cache canvaskit folder
    location /canvaskit/ {
        expires 1y;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
    
    # Service worker - no cache
    location = /firebase-messaging-sw.js {
        expires -1;
        add_header Cache-Control "no-cache, no-store, must-revalidate";
    }
    
    # Flutter routing - redirect all to index.html
    location / {
        try_files $uri $uri/ /index.html;
        add_header Cache-Control "no-cache";
    }
    
    # Deny access to hidden files
    location ~ /\. {
        deny all;
    }
}
```

> **Important**: Replace `[site-user]` with your actual site username!

### 5.3 Save and Reload Nginx

1. Click **"Save"** button
2. CloudPanel will automatically reload Nginx
3. Wait for confirmation: "Nginx configuration updated"

---

## Step 6: SSL Certificate

### 6.1 Obtain Let's Encrypt Certificate

1. In CloudPanel, go to your site: `backoffice.yourdomain.com`
2. Navigate to **"SSL/TLS"** tab
3. Click **"New Let's Encrypt Certificate"**
4. Select domain(s):
   - ☑️ `backoffice.yourdomain.com`
   - ☑️ `www.backoffice.yourdomain.com` (if needed)
5. Click **"Create Certificate"**
6. Wait for certificate generation (30-60 seconds)

### 6.2 Enable HTTPS Redirect

1. After certificate is created, enable **"HTTPS Redirect"**
2. This ensures all HTTP traffic is redirected to HTTPS

### 6.3 Verify SSL

Test your SSL certificate:
```
https://www.ssllabs.com/ssltest/analyze.html?d=backoffice.yourdomain.com
```

---

## Step 7: Test Deployment

### 7.1 Access Your Site

Open in browser:
```
https://backoffice.yourdomain.com
```

### 7.2 Verify Functionality

**Check the following:**

1. ✅ **Site loads without errors**
2. ✅ **Firebase authentication works**
   - Try logging in with admin credentials
3. ✅ **All pages load correctly**
   - Navigate through different sections
4. ✅ **Assets load properly**
   - Images display correctly
   - Styles are applied
5. ✅ **Firebase Firestore works**
   - Data loads from Firestore
6. ✅ **Firebase Storage works**
   - File uploads function properly
7. ✅ **Notifications work**
   - Test Firebase Cloud Messaging

### 7.3 Check Browser Console

1. Open browser DevTools: `F12` or `Right-click > Inspect`
2. Go to **Console** tab
3. Look for any errors (should be none)
4. Verify Firebase initialization logs

### 7.4 Test on Mobile

1. Open site on mobile browser
2. Check responsiveness
3. Test all features

---

## Troubleshooting

### Issue 1: Site Shows 403 Forbidden

**Cause**: File permissions incorrect

**Solution**:
```bash
ssh [site-user]@your-server-ip
cd ~/htdocs/backoffice.yourdomain.com/
chmod -R 755 .
```

---

### Issue 2: 404 on Refresh/Deep Links

**Cause**: Nginx not redirecting to index.html

**Solution**: 
- Ensure Nginx config has `try_files $uri $uri/ /index.html;`
- Reload Nginx: `sudo systemctl reload nginx`

---

### Issue 3: Assets Not Loading

**Cause**: Incorrect paths or missing files

**Solution**:
1. Check browser DevTools Network tab for 404s
2. Verify all files uploaded:
   ```bash
   ls -la ~/htdocs/backoffice.yourdomain.com/assets/
   ```
3. Re-upload missing files

---

### Issue 4: Firebase Not Connecting

**Cause**: CORS or Firebase config issue

**Solution**:
1. Check `index.html` has correct Firebase config
2. Verify Firebase project allows your domain:
   - Go to Firebase Console
   - Authentication > Settings > Authorized domains
   - Add `backoffice.yourdomain.com`

---

### Issue 5: SSL Certificate Failed

**Cause**: DNS not pointing to server, or port 80/443 blocked

**Solution**:
1. **Check DNS**:
   ```bash
   dig backoffice.yourdomain.com
   ```
   Should return your server IP

2. **Check ports**:
   ```bash
   sudo netstat -tulpn | grep :80
   sudo netstat -tulpn | grep :443
   ```

3. **Wait for DNS propagation** (up to 24 hours)

---

### Issue 6: White Screen After Deployment

**Cause**: `base-href` mismatch or build error

**Solution**:
1. Rebuild with correct `base-href`:
   ```bash
   flutter build web --release -t lib/main_prod.dart --base-href /
   ```
2. Re-upload files
3. Clear browser cache: `Ctrl+Shift+R`

---

## Continuous Deployment

### Option 1: Manual Updates

**When you make changes:**

1. **Rebuild locally:**
   ```bash
   cd /Users/tchisky/StudioProjects/DepotCamp/backoffice
   flutter clean
   flutter build web --release -t lib/main_prod.dart --base-href /
   ```

2. **Upload via SFTP:**
   - Connect with FileZilla
   - Upload `build/web/*` to server
   - Overwrite existing files

3. **Clear browser cache and test**

---

### Option 2: Git-Based Deployment

**Setup a deployment script on server:**

1. **Create deploy script:**
   ```bash
   ssh [site-user]@your-server-ip
   nano ~/deploy.sh
   ```

2. **Add script content:**
   ```bash
   #!/bin/bash
   cd ~/htdocs/backoffice.yourdomain.com
   git pull origin main
   echo "Deployment complete!"
   ```

3. **Make executable:**
   ```bash
   chmod +x ~/deploy.sh
   ```

4. **Deploy updates:**
   ```bash
   ssh [site-user]@your-server-ip './deploy.sh'
   ```

---

### Option 3: GitHub Actions (Advanced)

Create `.github/workflows/deploy.yml` in your repository:

```yaml
name: Deploy to CloudPanel

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.8.1'
      
      - name: Build Flutter web
        run: |
          cd backoffice
          flutter pub get
          flutter build web --release -t lib/main_prod.dart --base-href /
      
      - name: Deploy to server via SFTP
        uses: SamKirkland/FTP-Deploy-Action@4.3.3
        with:
          server: ${{ secrets.FTP_SERVER }}
          username: ${{ secrets.FTP_USERNAME }}
          password: ${{ secrets.FTP_PASSWORD }}
          local-dir: ./backoffice/build/web/
          server-dir: /home/[site-user]/htdocs/backoffice.yourdomain.com/
```

Add secrets in GitHub:
- `FTP_SERVER`: Your server IP
- `FTP_USERNAME`: Your site user
- `FTP_PASSWORD`: Your site password

---

## Quick Command Reference

### Build Commands

```bash
# Production build
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice
flutter clean
flutter build web --release -t lib/main_prod.dart --base-href /

# Dev build
flutter build web --release -t lib/main_dev.dart --base-href /

# Create ZIP
cd build/web && zip -r backoffice-web.zip . && cd ../..
```

### SSH Commands

```bash
# Connect to server
ssh [site-user]@your-server-ip

# Check files
ls -la ~/htdocs/backoffice.yourdomain.com/

# Check Nginx status
sudo systemctl status nginx

# Reload Nginx
sudo systemctl reload nginx

# View Nginx logs
tail -f /var/log/nginx/error.log
```

### FileZilla Quick Connect

```
Host: sftp://your-server-ip
Username: [site-user]
Password: [site-password]
Port: 22
```

---

## Final Checklist

Before going live, ensure:

- ☑️ Build created with `main_prod.dart`
- ☑️ All files uploaded to server
- ☑️ Nginx configured correctly
- ☑️ SSL certificate installed
- ☑️ HTTPS redirect enabled
- ☑️ Firebase domain authorized
- ☑️ Login tested
- ☑️ All features tested
- ☑️ Mobile responsiveness tested
- ☑️ Browser console error-free
- ☑️ Backup created (download current live version)

---

## Support & Documentation

- **CloudPanel Docs**: https://www.cloudpanel.io/docs/
- **Flutter Web Deployment**: https://docs.flutter.dev/deployment/web
- **Nginx Documentation**: https://nginx.org/en/docs/

---

## Next Steps After Deployment

1. **Monitor Performance**:
   - Setup Google Analytics
   - Monitor Firebase usage
   - Check server resources in CloudPanel

2. **Setup Backups**:
   - CloudPanel > Backups
   - Schedule daily backups

3. **Update DNS**:
   - Add proper DNS records
   - Configure CDN if needed (e.g., Cloudflare)

4. **Documentation**:
   - Document your deployment process
   - Save all credentials securely
   - Create runbook for updates

---

**🎉 Congratulations! Your DepotCamp Backoffice is now live on CloudPanel/IONOS!**

---

*Last Updated: January 2026*
*Version: 1.0*

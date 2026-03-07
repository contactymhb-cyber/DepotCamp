# Complete SSH Deployment Guide - DepotCamp Backoffice

**Server**: 87.106.23.135 (AlmaLinux 9)  
**Domain**: backoffice.depotcamp.com  
**Method**: SSH + Nginx + SSL

---

## ⚠️ IMPORTANT - Read Before Starting

1. **Follow steps in ORDER** - Do not skip any step
2. **Copy commands EXACTLY** as shown
3. **Wait for each command to complete** before running the next one
4. **Read all output messages** - they may contain important information
5. If something fails, STOP and note the error message

**Estimated Time**: 30-45 minutes

---

## 📋 Prerequisites Checklist

Before starting, make sure you have:

- ✅ Your local computer with the backoffice project
- ✅ Server IP: `87.106.23.135`
- ✅ Server root password
- ✅ Domain `backoffice.depotcamp.com` DNS pointing to `87.106.23.135`
- ✅ Internet connection

---

## PART 1: BUILD THE APP LOCALLY (On Your Computer)

### Step 1.1: Open Terminal on Your Computer

**Mac/Linux**: Open Terminal app  
**Windows**: Use PowerShell or Git Bash

### Step 1.2: Navigate to Backoffice Directory

```bash
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice
```

**Expected Output**: (none - just changes directory)

### Step 1.3: Run Build Script

```bash
./build-for-cloudpanel.sh
```

**When prompted**, type `1` and press Enter (for Production)

**Expected Output**:
```
🚀 Starting Flutter Web Build for CloudPanel...
Select environment:
1) Production (main_prod.dart)
2) Development (main_dev.dart)
Enter choice [1-2]: 1

📦 Building for: PRODUCTION
...
✅ Build completed successfully!
✅ Deployment archive created!
```

**✅ Checkpoint**: You should now have a file at `build/web/backoffice-web.zip`

### Step 1.4: Verify Build

```bash
ls -lh build/web/backoffice-web.zip
```

**Expected Output**: Something like:
```
-rw-r--r--  1 user  staff   15M Jan 27 10:30 build/web/backoffice-web.zip
```

If you see the file size (like 15M), you're good! ✅

---

## PART 2: CONNECT TO SERVER AND PREPARE

### Step 2.1: Connect to Server via SSH

```bash
ssh root@87.106.23.135
```

**You will be asked**: `Are you sure you want to continue connecting (yes/no)?`  
**Type**: `yes` and press Enter

**Then enter** your root password when prompted

**Expected Output**:
```
[root@server ~]#
```

You are now connected to the server! 🎉

### Step 2.2: Update System Packages

```bash
dnf update -y
```

**This will take 2-5 minutes**. Wait for it to complete.

**Expected Output** (at the end):
```
Complete!
```

### Step 2.3: Check if Nginx is Already Installed

```bash
nginx -v
```

**If you see**: `nginx version: nginx/X.X.X` - Nginx is already installed ✅  
**If you see**: `bash: nginx: command not found` - Nginx is not installed (we'll install it next)

### Step 2.4: Install Nginx (if not installed)

```bash
dnf install nginx -y
```

**Expected Output** (at the end):
```
Installed:
  nginx-X.X.X
Complete!
```

### Step 2.5: Start and Enable Nginx

```bash
systemctl start nginx
systemctl enable nginx
```

**Expected Output**:
```
Created symlink...
```

### Step 2.6: Verify Nginx is Running

```bash
systemctl status nginx
```

**Expected Output**: Look for **"active (running)"** in green

Press `q` to exit the status view

**✅ Checkpoint**: Nginx is now installed and running!

---

## PART 3: CONFIGURE FIREWALL

### Step 3.1: Check Firewall Status

```bash
firewall-cmd --state
```

**If you see**: `running` - Firewall is active (proceed to Step 3.2) ✅  
**If you see**: `not running` - Skip to Step 3.4  
**If you see**: `bash: firewall-cmd: command not found` - **STOP HERE** and see below ⚠️

---

### ⚠️ FIREWALL NOT INSTALLED?

If you get `command not found`, firewalld is not installed.

**EASY FIX** - Run these commands:

```bash
# Install firewalld
dnf install firewalld -y

# Start and enable it
systemctl start firewalld
systemctl enable firewalld

# Verify it's running
firewall-cmd --state
```

**Expected Output**: `running` ✅

**If this works**, continue to Step 3.2 below!

**If this doesn't work**, see the detailed guide:
📖 **File**: `backoffice/FIREWALL_SETUP_GUIDE.md`

---

### Step 3.2: Open HTTP Port (80)

```bash
firewall-cmd --permanent --add-service=http
```

**Expected Output**:
```
success
```

### Step 3.3: Open HTTPS Port (443)

```bash
firewall-cmd --permanent --add-service=https
```

**Expected Output**:
```
success
```

### Step 3.4: Reload Firewall

```bash
firewall-cmd --reload
```

**Expected Output**:
```
success
```

### Step 3.5: Verify Ports are Open

```bash
firewall-cmd --list-services
```

**Expected Output**: Should include `http https`

**✅ Checkpoint**: Firewall is configured!

---

## PART 4: CREATE WEBSITE DIRECTORY

### Step 4.1: Create Directory for Website

```bash
mkdir -p /var/www/backoffice.depotcamp.com
```

**Expected Output**: (none - just creates directory)

### Step 4.2: Set Proper Permissions

```bash
chmod 755 /var/www/backoffice.depotcamp.com
```

**Expected Output**: (none)

### Step 4.3: Verify Directory Exists

```bash
ls -ld /var/www/backoffice.depotcamp.com
```

**Expected Output**:
```
drwxr-xr-x 2 root root ... /var/www/backoffice.depotcamp.com
```

**✅ Checkpoint**: Website directory is ready!

---

## PART 5: UPLOAD FILES TO SERVER

### Step 5.1: Open NEW Terminal Window (Keep SSH Connected)

**IMPORTANT**: Do NOT close the SSH terminal. Open a NEW terminal window on your computer.

**On Mac/Linux**: Open new Terminal window  
**On Windows**: Open new PowerShell window

### Step 5.2: Navigate to Build Directory

In the NEW terminal window:

```bash
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice/build/web
```

### Step 5.3: Upload ZIP File to Server

```bash
scp backoffice-web.zip root@87.106.23.135:/var/www/backoffice.depotcamp.com/
```

**You will be asked** for password - enter your root password

**Expected Output**:
```
backoffice-web.zip          100%   15MB   1.5MB/s   00:10
```

**This will take 1-2 minutes** depending on your internet speed.

**✅ Checkpoint**: Files uploaded to server!

### Step 5.4: Close This Terminal Window

You can now close the terminal window you used for upload (scp).

**Go back to the SSH terminal window** (the one with `[root@server ~]#`)

---

## PART 6: EXTRACT FILES ON SERVER

### Step 6.1: Navigate to Website Directory

In the SSH terminal:

```bash
cd /var/www/backoffice.depotcamp.com
```

### Step 6.2: Verify ZIP File is There

```bash
ls -lh
```

**Expected Output**: You should see `backoffice-web.zip`

### Step 6.3: Install Unzip Tool (if needed)

```bash
dnf install unzip -y
```

**Expected Output**: Either installs unzip or says "Nothing to do"

### Step 6.4: Extract ZIP File

```bash
unzip backoffice-web.zip
```

**Expected Output**: Shows many files being extracted

### Step 6.5: Remove ZIP File (cleanup)

```bash
rm backoffice-web.zip
```

**Expected Output**: (none)

### Step 6.6: Verify Files Extracted

```bash
ls -la
```

**Expected Output**: You should see files like:
- `index.html`
- `flutter_bootstrap.js`
- `main.dart.js`
- `assets/` directory
- `canvaskit/` directory
- etc.

### Step 6.7: Fix File Permissions

```bash
chmod 755 /var/www/backoffice.depotcamp.com
find /var/www/backoffice.depotcamp.com -type d -exec chmod 755 {} \;
find /var/www/backoffice.depotcamp.com -type f -exec chmod 644 {} \;
```

**Expected Output**: (none)

### Step 6.8: Fix SELinux (CRITICAL - Prevents 403 Errors)

**⚠️ IMPORTANT**: On AlmaLinux 9, SELinux blocks nginx by default. This causes 403 Forbidden errors.

```bash
# Temporarily disable SELinux
setenforce 0

# Set correct SELinux context for nginx
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/

# Re-enable SELinux
setenforce 1
```

**Expected Output**: (none means success)

**✅ Checkpoint**: Website files are on the server and extracted!

---

## PART 7: CONFIGURE NGINX

### Step 7.1: Create Nginx Configuration File

```bash
nano /etc/nginx/conf.d/backoffice.depotcamp.com.conf
```

This opens a text editor. **Copy and paste** the following configuration EXACTLY:

```nginx
server {
    listen 80;
    listen [::]:80;
    
    server_name backoffice.depotcamp.com 87.106.23.135;
    root /var/www/backoffice.depotcamp.com;
    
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

### Step 7.2: Save the File

**Press**: `Ctrl + X`  
**Then**: `Y` (for Yes)  
**Then**: `Enter`

**Expected Output**: Back to command prompt

### Step 7.3: Test Nginx Configuration

```bash
nginx -t
```

**Expected Output**: **MUST** see:
```
nginx: configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

**⚠️ If you see errors**: 
- The configuration was not copied correctly
- Run: `nano /etc/nginx/conf.d/backoffice.depotcamp.com.conf`
- Delete everything and paste again
- Save and test again

### Step 7.4: Reload Nginx

```bash
systemctl reload nginx
```

**Expected Output**: (none means success)

### Step 7.5: Verify Nginx Status

```bash
systemctl status nginx
```

**Expected Output**: Should still show **"active (running)"** in green

Press `q` to exit

**✅ Checkpoint**: Nginx is configured for your website!

---

## PART 8: TEST HTTP ACCESS (Before SSL)

### Step 8.1: Test from Server via IP Address

```bash
curl -I http://87.106.23.135
```

**Expected Output**: Should show `HTTP/1.1 200 OK`

**❌ If you get 403 Forbidden**: SELinux is blocking. Run:
```bash
setenforce 0
curl -I http://87.106.23.135
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
setenforce 1
```

### Step 8.2: Test from Your Computer

From your laptop/computer terminal:

```bash
curl -I http://87.106.23.135
```

**Expected Output**: Should show `HTTP/1.1 200 OK`

### Step 8.3: Test in Browser via IP

Open your browser and go to:
```
http://87.106.23.135
```

**Expected Result**: You should see your backoffice website loading!

**✅ If website loads via IP**: Great! Continue to Step 8.4

**❌ If you see 403 Forbidden**: Check PART 10 Troubleshooting section

### Step 8.4: Test via Domain Name (if DNS is ready)

```bash
curl -I http://backoffice.depotcamp.com
```

**Expected Output**: Should show `HTTP/1.1 200 OK`

**If this doesn't work**: DNS might not be configured yet. That's OK - continue with IP address testing for now.

### Step 8.5: Test in Browser via Domain

Open your browser and go to:
```
http://backoffice.depotcamp.com
```

**⚠️ Note**: Use `http://` NOT `https://` (SSL not configured yet)

**Expected Result**: You should see your backoffice website loading!

**If you see a blank page or error**:
- Check browser console (F12) for errors
- Continue to troubleshooting section

**✅ Checkpoint**: Website is accessible via HTTP!

---

## PART 9: INSTALL SSL CERTIFICATE

**⚠️ IMPORTANT**: Only proceed with SSL if:
- ✅ Website works via IP address (http://87.106.23.135)
- ✅ DNS is configured and pointing to 87.106.23.135
- ✅ Website works via domain (http://backoffice.depotcamp.com)

If DNS is not ready yet, **skip this part** and use IP address for now. You can add SSL later.

### Step 9.1: Install EPEL Repository

```bash
dnf install epel-release -y
```

**Expected Output**:
```
Installed:
  epel-release-...
Complete!
```

**⚠️ Note**: On AlmaLinux 9, certbot requires EPEL repository.

### Step 9.2: Install Certbot (Let's Encrypt)

```bash
dnf install certbot python3-certbot-nginx -y
```

**This will take 1-2 minutes**.

**Expected Output** (at the end):
```
Installed:
  certbot-...
Complete!
```

### Step 9.3: Obtain SSL Certificate

```bash
certbot --nginx -d backoffice.depotcamp.com
```

**You will be asked several questions:**

**Question 1**: `Enter email address (used for urgent renewal and security notices)`  
**Answer**: Enter your email address and press Enter

**Question 2**: `Please read the Terms of Service... (A)gree/(C)ancel`  
**Answer**: Type `A` and press Enter

**Question 3**: `Would you be willing to share your email... (Y)es/(N)o`  
**Answer**: Type `N` (or Y if you want) and press Enter

**Expected Output** (at the end):
```
Congratulations! You have successfully enabled HTTPS!
...
```

**✅ Checkpoint**: SSL certificate installed!

### Step 9.4: Test HTTPS

Open your browser and go to:
```
https://backoffice.depotcamp.com
```

**Expected Result**: 
- You should see a 🔒 padlock icon in the address bar
- Website loads with HTTPS
- No security warnings

**✅ Checkpoint**: SSL is working!

### Step 9.5: Setup Auto-Renewal

```bash
systemctl enable certbot-renew.timer
systemctl start certbot-renew.timer
```

**Expected Output**: 
```
Created symlink...
```

This ensures your SSL certificate renews automatically before it expires.

---

## PART 10: FINAL VERIFICATION

### Step 10.1: Check Nginx Status

```bash
systemctl status nginx
```

**Expected**: "active (running)" in green

### Step 10.2: Check SSL Certificate

```bash
certbot certificates
```

**Expected Output**: Should show your certificate with expiry date (90 days from now)

### Step 10.3: Test Website Functionality

Open in browser: `https://backoffice.depotcamp.com`

**Test the following:**
- ✅ Website loads
- ✅ Login page appears
- ✅ Try logging in with admin credentials
- ✅ Navigate to different pages
- ✅ Check browser console (F12) for errors (should be none)
- ✅ Test on mobile browser

### Step 10.4: Test HTTP to HTTPS Redirect

Open in browser: `http://backoffice.depotcamp.com` (without 's')

**Expected**: Should automatically redirect to `https://backoffice.depotcamp.com`

**✅ Checkpoint**: Everything is working!

---

## PART 11: CLEANUP AND EXIT

### Step 11.1: Note Important Paths

Save these for future reference:

| Item | Path |
|------|------|
| Website files | `/var/www/backoffice.depotcamp.com/` |
| Nginx config | `/etc/nginx/conf.d/backoffice.depotcamp.com.conf` |
| Nginx logs (errors) | `/var/log/nginx/error.log` |
| Nginx logs (access) | `/var/log/nginx/access.log` |
| SSL certificates | `/etc/letsencrypt/live/backoffice.depotcamp.com/` |

### Step 11.2: Exit SSH

```bash
exit
```

**Expected Output**: Returns to your local computer terminal

---

## 🎉 DEPLOYMENT COMPLETE!

Your backoffice is now live at:
**https://backoffice.depotcamp.com**

---

## 📝 IMPORTANT: AUTHORIZE DOMAIN/IP IN FIREBASE

### Step 11.3: Add Domain/IP to Firebase

**⚠️ CRITICAL**: Firebase login will NOT work until you authorize your domain or IP address!

#### For IP-Based Access (Testing):

1. Go to: https://console.firebase.google.com
2. Select your project: **"DepotCamp Prod"** (or depotcamp-prod)
3. Click **"Authentication"** in left menu
4. Click **"Settings"** tab
5. Scroll to **"Authorized domains"**
6. Click **"Add domain"**
7. Enter: `87.106.23.135`
8. Click **"Add"**

#### For Domain-Based Access (Production):

Repeat the above steps, but in step 7, enter: `backoffice.depotcamp.com`

**You can have both IP and domain authorized** - this is recommended during deployment.

**⚠️ Without this, Firebase login will NOT work!**

---

## 🔄 HOW TO UPDATE YOUR WEBSITE (Future Deployments)

When you make changes to your backoffice:

### On Your Computer:

```bash
# 1. Navigate to backoffice
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice

# 2. Build new version
./build-for-cloudpanel.sh
# (Choose 1 for Production)

# 3. Upload to server
cd build/web
scp backoffice-web.zip root@87.106.23.135:/tmp/
```

### On Server (via SSH):

```bash
# 1. Connect
ssh root@87.106.23.135

# 2. Backup current version (optional but recommended)
cp -r /var/www/backoffice.depotcamp.com /var/www/backoffice.depotcamp.com.backup

# 3. Clear old files
rm -rf /var/www/backoffice.depotcamp.com/*

# 4. Extract new files
cd /var/www/backoffice.depotcamp.com
unzip /tmp/backoffice-web.zip
rm /tmp/backoffice-web.zip

# 5. Reload Nginx
systemctl reload nginx

# 6. Test in browser
# Open: https://backoffice.depotcamp.com
# Clear cache: Ctrl+Shift+R
```

---

## 🐛 TROUBLESHOOTING

### Issue 1: Website Shows "502 Bad Gateway"

**Cause**: Nginx configuration error or Nginx not running

**Fix**:
```bash
# Check Nginx status
systemctl status nginx

# If stopped, start it
systemctl start nginx

# Check configuration
nginx -t

# View error logs
tail -30 /var/log/nginx/error.log
```

---

### Issue 2: Website Shows "403 Forbidden"

**Cause**: SELinux blocking nginx (most common on AlmaLinux 9)

**Fix (Primary - SELinux)**:
```bash
# Check SELinux status
getenforce

# If shows "Enforcing", this is the problem
# Temporarily disable to test
setenforce 0

# Test
curl -I http://87.106.23.135

# If that works, fix SELinux properly
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/

# Re-enable SELinux
setenforce 1

# Test again
curl -I http://87.106.23.135
```

**Fix (Secondary - Permissions)**:
```bash
chmod 755 /var/www/backoffice.depotcamp.com
find /var/www/backoffice.depotcamp.com -type d -exec chmod 755 {} \;
find /var/www/backoffice.depotcamp.com -type f -exec chmod 644 {} \;
```

**Check Error Logs**:
```bash
tail -30 /var/log/nginx/error.log
```

Look for: `Permission denied` - this confirms SELinux issue

---

### Issue 3: "This site can't be reached"

**Cause**: DNS not configured or firewall blocking

**Fix**:
```bash
# Check DNS
dig backoffice.depotcamp.com

# Should return: 87.106.23.135

# Check firewall
firewall-cmd --list-services
# Should include: http https

# If not, run:
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload
```

---

### Issue 4: SSL Certificate Failed

**Cause**: DNS not pointing to server or ports not open

**Fix**:
```bash
# 1. Verify DNS is correct (wait 1-24 hours for propagation)
dig backoffice.depotcamp.com

# 2. Try certificate again
certbot --nginx -d backoffice.depotcamp.com
```

---

### Issue 5: Firebase Login Not Working

**Cause**: Domain not authorized in Firebase

**Fix**:
- Go to Firebase Console
- Authentication > Settings > Authorized domains
- Add: `backoffice.depotcamp.com`

---

### Issue 6: Website Shows Old Version After Update

**Cause**: Browser cache

**Fix**:
- Hard refresh: `Ctrl + Shift + R` (Windows/Linux)
- Hard refresh: `Cmd + Shift + R` (Mac)
- Or clear browser cache completely

---

### Issue 7: "SELinux is preventing..." errors

**Cause**: SELinux security policy

**Fix**:
```bash
# Allow Nginx to serve files
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
```

---

## 📞 USEFUL COMMANDS

### Check Nginx Status
```bash
systemctl status nginx
```

### Reload Nginx (after config changes)
```bash
systemctl reload nginx
```

### View Nginx Error Logs
```bash
tail -50 /var/log/nginx/error.log
```

### View Nginx Access Logs
```bash
tail -50 /var/log/nginx/access.log
```

### Test Nginx Configuration
```bash
nginx -t
```

### Check SELinux Status
```bash
getenforce
```

### Fix SELinux for Nginx
```bash
setenforce 0  # Temporarily disable
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
setenforce 1  # Re-enable
```

### Test Website Access
```bash
# Via IP
curl -I http://87.106.23.135

# Via domain
curl -I http://backoffice.depotcamp.com

# With details
curl -v http://87.106.23.135
```

### Check SSL Certificate Status
```bash
certbot certificates
```

### Renew SSL Certificate Manually
```bash
certbot renew
```

### Check Firewall Status
```bash
firewall-cmd --list-all
```

### Check DNS
```bash
dig backoffice.depotcamp.com
```

### Check Disk Space
```bash
df -h
```

### View Website Files
```bash
ls -lah /var/www/backoffice.depotcamp.com/
```

### Full Diagnostic (for troubleshooting)
```bash
echo "SELinux:" && getenforce
echo "Nginx:" && systemctl status nginx --no-pager
echo "Files:" && ls -la /var/www/backoffice.depotcamp.com/ | head -5
echo "Config:" && grep -E "server_name|root" /etc/nginx/conf.d/backoffice.depotcamp.com.conf
echo "Errors:" && tail -10 /var/log/nginx/error.log
```

---

## 🔒 SECURITY RECOMMENDATIONS

After deployment, consider these security improvements:

1. **Create Non-Root User**:
   ```bash
   adduser deployer
   passwd deployer
   usermod -aG wheel deployer
   ```

2. **Disable Root SSH Login**:
   ```bash
   nano /etc/ssh/sshd_config
   # Set: PermitRootLogin no
   systemctl restart sshd
   ```

3. **Install Fail2Ban** (prevents brute-force attacks):
   ```bash
   dnf install epel-release -y
   dnf install fail2ban -y
   systemctl enable fail2ban
   systemctl start fail2ban
   ```

4. **Setup Automatic Backups**:
   ```bash
   # Create backup script
   nano /root/backup-backoffice.sh
   ```
   
   Add:
   ```bash
   #!/bin/bash
   tar -czf /root/backoffice-backup-$(date +%Y%m%d).tar.gz /var/www/backoffice.depotcamp.com
   find /root/backoffice-backup-* -mtime +7 -delete
   ```
   
   Make executable:
   ```bash
   chmod +x /root/backup-backoffice.sh
   ```
   
   Add to crontab (daily at 2 AM):
   ```bash
   crontab -e
   # Add: 0 2 * * * /root/backup-backoffice.sh
   ```

---

## ✅ DEPLOYMENT CHECKLIST

Print this and check off as you complete each part:

- [ ] Part 1: Built app locally
- [ ] Part 2: Connected to server and installed Nginx
- [ ] Part 3: Configured firewall
- [ ] Part 4: Created website directory
- [ ] Part 5: Uploaded files to server
- [ ] Part 6: Extracted files on server
- [ ] Part 7: Configured Nginx
- [ ] Part 8: Tested HTTP access
- [ ] Part 9: Installed SSL certificate
- [ ] Part 10: Final verification completed
- [ ] Part 11: Added domain to Firebase
- [ ] Tested login functionality
- [ ] Tested all features
- [ ] Documented server credentials
- [ ] Bookmarked this guide for updates

---

## 🎯 QUICK SUMMARY

**What we did:**
1. ✅ Built Flutter web app for production
2. ✅ Installed Nginx web server
3. ✅ Configured firewall (ports 80, 443)
4. ✅ Uploaded and deployed website files
5. ✅ Fixed SELinux permissions (critical for AlmaLinux 9)
6. ✅ Configured Nginx for Flutter web app
7. ✅ Tested via IP address (87.106.23.135)
8. ✅ Installed SSL certificate (Let's Encrypt) - if DNS ready
9. ✅ Enabled automatic SSL renewal
10. ✅ Verified everything works

**Your website is accessible at**:
- Via IP: `http://87.106.23.135` (always works)
- Via Domain (if DNS configured): `https://backoffice.depotcamp.com` 🎉

**Key Learnings for AlmaLinux 9:**
- SELinux causes 403 errors - fix with `chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/`
- Certbot requires EPEL repository - install with `dnf install epel-release -y` first
- Always test via IP address before setting up SSL
- Include IP address in nginx `server_name` directive for IP-based testing

---

**Questions or issues?** 
- Check the Troubleshooting section
- Review the Useful Commands section
- Check Nginx logs: `/var/log/nginx/error.log`

---

*Last Updated: January 2026*  
*Version: 1.0 - SSH Direct Deployment*

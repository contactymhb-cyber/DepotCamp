# Backoffice Deployment Guide — DepotCamp

This document provides step-by-step instructions on how to deploy a new version of the Backoffice to both the production and development environments on the server.

## Prerequisites
- A computer with **Flutter** installed.
- **SSH access** to the Linux Alma 9 server (IP: `87.106.23.135`).
- SSH credentials (password or SSH key).

---

## Step 1: Build the project locally
The first step is to generate the optimized web files on your local machine. You need to do this twice: once for **PROD**, and once for **DEV**.

1. Open a terminal on your local machine.
2. Navigate to your project's backoffice folder:
   ```bash
   cd path/to/DepotCamp/backoffice
   ```

### For the DEV version 🔵
Build the project using the development entry point:
```bash
flutter build web -t lib/main_dev.dart --base-href "/backoffice-dev/"
```
*Note: The `--base-href` flag is crucial to tell the application that it is hosted in a subfolder.*

### For the PROD version 🟢
Build the project using the production entry point:
```bash
flutter build web -t lib/main_prod.dart --base-href "/backoffice/"
```

---

## Step 2: Prepare and transfer the files

Once the build is complete, the generated files are located in the `build/web/` folder. We will compress this folder and send it to the server.

### Example transfer for the DEV version:
1. **Compress the folder (from your local machine):**
   ```powershell
   cd build\web
   mkdir ..\..\artifacts -ErrorAction SilentlyContinue
   Compress-Archive -Path .\* -DestinationPath ..\..\artifacts\backoffice-dev.zip -Force
   cd ..\..\
   ```
2. **Transfer via SCP to the server:**
   ```powershell
   scp artifacts\backoffice-dev.zip root@87.106.23.135:/var/www/
   ```

*(Repeat the same operation but name the file `backoffice-prod.zip` for the production version after building PROD).*

---

## Step 3: Extract and deploy on the server

Now, log fully into your server to replace the old files with the new ones.

1. **Connect via SSH:**
   ```bash
   ssh root@87.106.23.135
   ```

2. **Navigate to the folder containing the transferred files:**
   ```bash
   cd /var/www/
   ```

### DEV Deployment 🔵
```bash
# (Requires root access)
# 1. Remove the old version
rm -rf /var/www/bymycamp/backoffice-dev/*

# 2. Extract the new version
unzip -o backoffice-dev.zip -d /var/www/bymycamp/backoffice-dev/

# 3. Apply the correct Nginx permissions
chown -R nginx:nginx /var/www/bymycamp/backoffice-dev/
chmod -R 755 /var/www/bymycamp/backoffice-dev/

# 4. Fix SELinux context (Critical for Alma Linux to avoid 403 Forbidden)
setenforce 0
chcon -R -t httpd_sys_content_t /var/www/bymycamp/backoffice-dev/
setenforce 1

# 5. Test Nginx configuration and Restart
nginx -t
systemctl restart nginx

# 6. Verify website from server
curl -I http://87.106.23.135/backoffice-dev/
```

### PROD Deployment 🟢
```bash
# (Requires root access)
# 1. Remove the old version
rm -rf /var/www/bymycamp/backoffice/*

# 2. Extract the new version
unzip -o backoffice-prod.zip -d /var/www/bymycamp/backoffice/

# 3. Apply the correct Nginx permissions
chown -R nginx:nginx /var/www/bymycamp/backoffice/
chmod -R 755 /var/www/bymycamp/backoffice/

# 4. Fix SELinux context (Critical for Alma Linux to avoid 403 Forbidden)
setenforce 0
chcon -R -t httpd_sys_content_t /var/www/bymycamp/backoffice/
setenforce 1

# 5. Test Nginx configuration and Restart
nginx -t
systemctl restart nginx

# 6. Verify website from server
curl -I http://87.106.23.135/backoffice/
```

---

## Step 4: Verification
1. Open your web browser.
2. Clear your cache or open an incognito/private window.
3. Test both URLs:
   - DEV: `http://87.106.23.135/backoffice-dev/`
   - PROD: `http://87.106.23.135/backoffice/`

If the page loads correctly, the deployment is complete and successful!

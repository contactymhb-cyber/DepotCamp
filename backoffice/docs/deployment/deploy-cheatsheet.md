# Quick Deployment Commands for Backoffice

This cheat-sheet compiles only the necessary commands to compile, compress, transfer, and deploy the DepotCamp Backoffice on the Alma 9 Linux server (`87.106.23.135`).

---

## 🔵 Deployment: DEV Version

### 🖥️ Local step (On your computer)
```powershell
# 1. Compile the DEV version
flutter build web -t lib/main_dev.dart --base-href "/backoffice-dev/"

# 2. Compress the files
cd build\web
mkdir ..\..\artifacts -ErrorAction SilentlyContinue
Compress-Archive -Path .\* -DestinationPath ..\..\artifacts\backoffice-dev.zip -Force
cd ..\..\

# 3. Transfer to the server
scp artifacts\backoffice-dev.zip root@87.106.23.135:/var/www/
```

### 🌍 Server step (SSH connected as `root@87.106.23.135`)
```bash
# (Requires root access)
# 1. Remove the old DEV version
rm -rf /var/www/bymycamp/backoffice-dev/*

# 2. Extract the new DEV version
unzip -o /var/www/backoffice-dev.zip -d /var/www/bymycamp/backoffice-dev/

# 3. Fix Nginx permissions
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

---

## 🟢 Deployment: PROD Version

### 🖥️ Local step (On your computer)
```powershell
# 1. Compile the PROD version
flutter build web -t lib/main_prod.dart --base-href "/backoffice/"

# 2. Compress the files
cd build\web
mkdir ..\..\artifacts -ErrorAction SilentlyContinue
Compress-Archive -Path .\* -DestinationPath ..\..\artifacts\backoffice-prod.zip -Force
cd ..\..\

# 3. Transfer to the server
scp artifacts\backoffice-prod.zip root@87.106.23.135:/var/www/
```

### 🌍 Server step (SSH connected as `root@87.106.23.135`)
```bash
# (Requires root access)
# 1. Remove the old PROD version
rm -rf /var/www/bymycamp/backoffice/*

# 2. Extract the new PROD version
unzip -o /var/www/backoffice-prod.zip -d /var/www/bymycamp/backoffice/

# 3. Fix Nginx permissions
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

## 🔧 Useful Troubleshooting Commands
```bash
# Restart Nginx if needed (e.g., after updating rules or files)
systemctl restart nginx

# Check Nginx status
systemctl status nginx

# Test Nginx configuration (to ensure there are no errors)
nginx -t
```

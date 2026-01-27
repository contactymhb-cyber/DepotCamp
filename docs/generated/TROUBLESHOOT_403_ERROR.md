# Troubleshooting 403 Forbidden Error - Step by Step

**Issue**: Still getting 403 Forbidden after configuration changes  
**Server**: 87.106.23.135

---

## Step-by-Step Troubleshooting

Run these commands **in order** on your SSH terminal and share the output.

---

### Step 1: Verify Files Exist

```bash
ls -la /var/www/backoffice.depotcamp.com/
```

**What to look for**:
- Should see `index.html` file
- Should see folders like `assets/`, `canvaskit/`
- Check file sizes (index.html should not be 0 bytes)

**❌ If directory is empty or index.html is missing**: The files weren't uploaded/extracted properly

---

### Step 2: Check File Permissions

```bash
ls -ld /var/www/backoffice.depotcamp.com/
stat /var/www/backoffice.depotcamp.com/index.html
```

**What to look for**:
- Directory should be: `drwxr-xr-x` (755)
- Files should be readable (at least 644)

**🔧 Fix permissions if needed**:
```bash
chmod 755 /var/www/backoffice.depotcamp.com
chmod -R 644 /var/www/backoffice.depotcamp.com/*
chmod 755 /var/www/backoffice.depotcamp.com/*/
```

---

### Step 3: Check SELinux Status

```bash
getenforce
```

**If shows `Enforcing`**: SELinux is blocking nginx

**🔧 Temporarily disable SELinux**:
```bash
setenforce 0
```

**Then test again**:
```bash
curl -I http://87.106.23.135
```

**If this fixes it**: SELinux was the problem. Make it permanent:
```bash
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
setenforce 1
```

---

### Step 4: Verify Nginx Configuration

```bash
cat /etc/nginx/conf.d/backoffice.depotcamp.com.conf | grep -E "server_name|root"
```

**Expected output**:
```
server_name backoffice.depotcamp.com 87.106.23.135;
root /var/www/backoffice.depotcamp.com;
```

**❌ If different**: The config wasn't saved properly

---

### Step 5: Check for Default Nginx Config Conflict

```bash
ls -la /etc/nginx/conf.d/
ls -la /etc/nginx/sites-enabled/ 2>/dev/null
cat /etc/nginx/nginx.conf | grep "default_server"
```

**🔧 If there's a default_server**: It might be catching requests first

**Make your config the default**:
```bash
nano /etc/nginx/conf.d/backoffice.depotcamp.com.conf
```

Change this line:
```nginx
listen 80;
```

To:
```nginx
listen 80 default_server;
```

And:
```nginx
listen [::]:80;
```

To:
```nginx
listen [::]:80 default_server;
```

Save, then:
```bash
nginx -t
systemctl reload nginx
```

---

### Step 6: Check Nginx Error Logs

```bash
tail -30 /var/log/nginx/error.log
```

**This will show the exact error**. Look for:
- Permission denied
- File not found
- SELinux denials
- Other specific errors

---

### Step 7: Test with Curl Verbose

```bash
curl -v http://87.106.23.135
```

This shows more details about what's happening.

---

### Step 8: Check Nginx is Actually Using Your Config

```bash
nginx -T 2>/dev/null | grep -A 20 "server_name.*87.106.23.135"
```

This shows if nginx loaded your configuration.

---

## Quick Fix: All-in-One Solution

If you want to try fixing everything at once, run these commands:

```bash
# Fix SELinux
setenforce 0

# Fix permissions
chmod 755 /var/www/backoffice.depotcamp.com
chmod -R 644 /var/www/backoffice.depotcamp.com/*
find /var/www/backoffice.depotcamp.com -type d -exec chmod 755 {} \;

# Make SELinux compatible
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/

# Re-enable SELinux
setenforce 1

# Reload nginx
systemctl reload nginx

# Test
curl -I http://87.106.23.135
```

---

## Alternative: Check Default Site

Sometimes the default nginx page is interfering.

### Remove default sites:

```bash
# Check what's in default config
cat /etc/nginx/nginx.conf | grep -A 10 "server {"

# If there's a default server block in nginx.conf, comment it out
# Or remove default configs:
rm -f /etc/nginx/conf.d/default.conf
rm -f /etc/nginx/sites-enabled/default

# Reload
systemctl reload nginx
```

---

## Nuclear Option: Start Fresh with Nginx Config

If nothing works, recreate the config:

```bash
# Backup current config
cp /etc/nginx/conf.d/backoffice.depotcamp.com.conf /etc/nginx/conf.d/backoffice.depotcamp.com.conf.backup

# Remove it
rm /etc/nginx/conf.d/backoffice.depotcamp.com.conf

# Create new one
nano /etc/nginx/conf.d/backoffice.conf
```

Paste this **simplified config** for testing:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    
    server_name _;
    root /var/www/backoffice.depotcamp.com;
    
    index index.html;
    
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

Save, then:
```bash
nginx -t
systemctl reload nginx
curl -I http://87.106.23.135
```

**`server_name _;`** means "catch all requests" - this should definitely work.

---

## Most Common Causes

Based on experience, 403 errors are usually:

1. **SELinux** (80% of cases on AlmaLinux/RHEL/CentOS)
   - Fix: `setenforce 0` temporarily
   - Permanent: `chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/`

2. **File Permissions** (15% of cases)
   - Fix: `chmod -R 755 /var/www/backoffice.depotcamp.com`

3. **Missing index.html** (5% of cases)
   - Fix: Upload files properly

---

## Report Back

Please run these diagnostic commands and share the output:

```bash
# 1. Check SELinux
echo "=== SELinux Status ==="
getenforce

# 2. Check files exist
echo "=== Files in Directory ==="
ls -la /var/www/backoffice.depotcamp.com/ | head -20

# 3. Check permissions
echo "=== Directory Permissions ==="
ls -ld /var/www/backoffice.depotcamp.com/

# 4. Check nginx config
echo "=== Nginx Config ==="
grep -E "server_name|root" /etc/nginx/conf.d/backoffice.depotcamp.com.conf

# 5. Check error log
echo "=== Recent Nginx Errors ==="
tail -10 /var/log/nginx/error.log

# 6. Test locally on server
echo "=== Test from Server ==="
curl -I http://localhost
curl -I http://87.106.23.135
```

Share the output and we can pinpoint the exact issue!

---

*Created: January 27, 2026*  
*Purpose: Systematic troubleshooting for 403 Forbidden errors*

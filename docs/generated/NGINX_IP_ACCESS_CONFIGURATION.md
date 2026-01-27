# Nginx IP Address Access Configuration

**Issue**: Getting 403 Forbidden when accessing server via IP address  
**Solution**: Configure nginx to accept requests via IP address  
**Server IP**: 87.106.23.135

---

## Why This Happens

Your nginx configuration currently only accepts requests for `backoffice.depotcamp.com`. When you access via IP (http://87.106.23.135), nginx doesn't match any server block and returns 403 Forbidden.

---

## Solution: Modify Nginx Configuration

### Step 1: Connect to Your Server

```bash
ssh root@87.106.23.135
```

Enter your root password when prompted.

---

### Step 2: Edit the Nginx Configuration File

```bash
nano /etc/nginx/conf.d/backoffice.depotcamp.com.conf
```

---

### Step 3: Modify the `server_name` Line

Find the line that says:
```nginx
server_name backoffice.depotcamp.com;
```

Change it to:
```nginx
server_name backoffice.depotcamp.com 87.106.23.135;
```

**This allows nginx to respond to both the domain name AND the IP address.**

---

### Step 4: Save the File

**Press**: `Ctrl + X`  
**Then**: `Y` (for Yes)  
**Then**: `Enter`

---

### Step 5: Test Nginx Configuration

```bash
nginx -t
```

**Expected Output**:
```
nginx: configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

✅ **If you see this**, continue to Step 6.

**⚠️ If you see errors**: Double-check the server_name line. Make sure there's a space between the domain and IP.

---

### Step 6: Reload Nginx

```bash
systemctl reload nginx
```

**Expected Output**: (none means success)

---

### Step 7: Verify Nginx is Running

```bash
systemctl status nginx
```

**Expected**: Should show "active (running)" in green

Press `q` to exit

---

## Test Access via IP Address

### From Server (SSH Terminal):

```bash
curl -I http://87.106.23.135
```

**Expected Output**: Should show `HTTP/1.1 200 OK`

### From Your Computer:

Open your browser or use curl:

```bash
curl -I http://87.106.23.135
```

**Expected Output**: Should show `HTTP/1.1 200 OK` (not 403)

### Open in Browser:

Go to: **http://87.106.23.135**

**Expected**: Your backoffice website should load! 🎉

---

## Complete Modified Configuration

For reference, here's what your complete configuration should look like now:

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

---

## What This Changes

### Before:
- ❌ http://87.106.23.135 → 403 Forbidden
- ✅ http://backoffice.depotcamp.com → Works (if DNS configured)

### After:
- ✅ http://87.106.23.135 → Works!
- ✅ http://backoffice.depotcamp.com → Works (when DNS is configured)

---

## Proceed with Deployment Testing

Now you can test your deployment using the IP address:

### Test Checklist:

1. **Basic Access**:
   - Open: http://87.106.23.135
   - Website should load ✅

2. **Test Website Functionality**:
   - Check if login page appears
   - Try logging in (if authentication is configured)
   - Navigate between pages
   - Check browser console (F12) for errors

3. **Test on Mobile**:
   - Open http://87.106.23.135 on your phone
   - Check responsiveness

4. **Firebase Configuration**:
   - **IMPORTANT**: You need to add the IP to Firebase authorized domains
   - Go to: https://console.firebase.google.com
   - Select your project
   - Authentication → Settings → Authorized domains
   - Click "Add domain"
   - Enter: `87.106.23.135`
   - Click "Add"

---

## Later: Adding Domain Name Support

When your DNS is ready and pointing to 87.106.23.135:

### Step 1: Verify DNS is Working

From your computer:
```bash
dig backoffice.depotcamp.com
```

Or use an online tool: https://dnschecker.org

**Should show**: 87.106.23.135

### Step 2: Test Domain Access

Open in browser: http://backoffice.depotcamp.com

**Should work immediately** (because we already added it to server_name)

### Step 3: Install SSL Certificate

Once domain is working via HTTP:

```bash
ssh root@87.106.23.135
certbot --nginx -d backoffice.depotcamp.com
```

Follow the prompts (enter email, agree to terms)

### Step 4: Test HTTPS

Open: https://backoffice.depotcamp.com

Should show 🔒 padlock and work securely!

### Step 5: Update Firebase Authorized Domains

Add the domain to Firebase:
1. Firebase Console → Authentication → Settings
2. Authorized domains → Add domain
3. Enter: `backoffice.depotcamp.com`
4. Click Add

### Step 6: Force HTTPS (Optional)

After SSL is working, you can force all traffic to HTTPS by modifying nginx config to redirect HTTP to HTTPS. Certbot usually does this automatically.

---

## Troubleshooting

### Still Getting 403 After Changes?

**Check SELinux**:
```bash
getenforce
```

If shows `Enforcing`, temporarily disable:
```bash
setenforce 0
```

**Check file permissions**:
```bash
chmod -R 755 /var/www/backoffice.depotcamp.com
```

**Verify files exist**:
```bash
ls -la /var/www/backoffice.depotcamp.com
```

Should see `index.html` and other files.

### Getting 404 or Blank Page?

**Check nginx error logs**:
```bash
tail -50 /var/log/nginx/error.log
```

**Verify root path is correct**:
```bash
grep "root" /etc/nginx/conf.d/backoffice.depotcamp.com.conf
```

Should show: `root /var/www/backoffice.depotcamp.com;`

### Firebase Login Not Working?

**Make sure IP is authorized**:
1. Firebase Console
2. Authentication → Settings → Authorized domains
3. Verify `87.106.23.135` is in the list

**Check browser console** (F12) for Firebase errors

---

## Summary

✅ **Immediate Access**: Use IP address (http://87.106.23.135)  
⏳ **Later**: Add domain and SSL when DNS is ready  
🔒 **Security**: Don't forget to authorize IP/domain in Firebase

---

## Quick Commands Reference

### View Current Configuration:
```bash
cat /etc/nginx/conf.d/backoffice.depotcamp.com.conf
```

### Test Nginx Config:
```bash
nginx -t
```

### Reload Nginx:
```bash
systemctl reload nginx
```

### View Error Logs:
```bash
tail -50 /var/log/nginx/error.log
```

### Check if Site is Accessible:
```bash
curl -I http://87.106.23.135
```

---

*Created: January 27, 2026*  
*Purpose: Enable IP-based access for deployment testing before DNS configuration*

# CloudPanel Deployment - Quick Reference

## 🚀 Quick Build & Deploy

### 1. Build the App

```bash
cd backoffice
./build-for-cloudpanel.sh
```

Select environment when prompted (1 for Production, 2 for Dev)

### 2. Upload Files

**Via FileZilla (SFTP):**
```
Host: sftp://your-server-ip
Username: your-site-user
Password: your-site-password
Port: 22
Remote Path: /home/[user]/htdocs/[domain]/
```

Upload: `build/web/*` → Remote directory

### 3. Test

Open: `https://backoffice.yourdomain.com`

---

## 📋 Essential Commands

### Build Commands
```bash
# Production build
flutter build web --release -t lib/main_prod.dart --base-href /

# Dev build
flutter build web --release -t lib/main_dev.dart --base-href /

# Clean build
flutter clean && flutter pub get
```

### SSH Commands
```bash
# Connect
ssh [site-user]@your-server-ip

# Check files
ls -la ~/htdocs/[domain]/

# Unzip uploaded file
cd ~/htdocs/[domain]/
unzip backoffice-web.zip
rm backoffice-web.zip

# Fix permissions
chmod -R 755 ~/htdocs/[domain]/

# Reload Nginx
sudo systemctl reload nginx
```

---

## 🔧 CloudPanel Access

**URL:** `https://your-server-ip:8443` or `https://panel.yourdomain.com:8443`

**Main Sections:**
- **Sites** → Manage your website
- **SSL/TLS** → SSL certificates
- **Vhost** → Nginx configuration
- **Databases** → MySQL/MariaDB
- **Users** → FTP/SSH users

---

## 📁 Important Paths

| Item | Path |
|------|------|
| Build output | `backoffice/build/web/` |
| ZIP file | `backoffice/build/web/backoffice-web.zip` |
| Server root | `/home/[site-user]/htdocs/[domain]/` |
| Nginx config | CloudPanel → Sites → [domain] → Vhost |
| Nginx logs | `/var/log/nginx/error.log` |

---

## ✅ Pre-Deployment Checklist

- [ ] Built with correct environment (`main_prod.dart` for production)
- [ ] Files uploaded to server
- [ ] Nginx configured (see full guide)
- [ ] SSL certificate installed
- [ ] Firebase domain authorized
- [ ] Login tested
- [ ] All features verified

---

## 🐛 Common Issues & Quick Fixes

| Issue | Quick Fix |
|-------|-----------|
| 403 Forbidden | `chmod -R 755 ~/htdocs/[domain]/` |
| 404 on refresh | Check Nginx config has `try_files` directive |
| White screen | Rebuild with `--base-href /` |
| Assets not loading | Check browser console, re-upload missing files |
| SSL failed | Check DNS, wait for propagation (24h) |

---

## 📖 Full Documentation

See comprehensive guide: `docs/generated/CLOUDPANEL_IONOS_DEPLOYMENT.md`

---

## 🔄 Update Workflow

1. Make code changes
2. Run `./build-for-cloudpanel.sh`
3. Upload via SFTP
4. Test in browser
5. Clear cache if needed: `Ctrl+Shift+R`

---

**Need Help?** Check the full deployment guide for detailed step-by-step instructions.

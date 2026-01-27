# Deployment Guide Updates - January 27, 2026

## Summary of Changes

The deployment guides have been updated based on real-world deployment experience on AlmaLinux 9.

---

## Critical Issues Fixed

### 1. SELinux Blocking (403 Forbidden Errors)

**Problem**: AlmaLinux 9 has SELinux enabled by default, which blocks nginx from reading files in `/var/www/`, causing 403 Forbidden errors even when permissions are correct.

**Solution Added**:
```bash
# Temporarily disable SELinux to confirm it's the issue
setenforce 0

# Set correct SELinux context for nginx
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/

# Re-enable SELinux
setenforce 1
```

**Where Updated**:
- Added to Part 6 (after extracting files)
- Emphasized in troubleshooting section
- Added to command cheatsheet

---

### 2. Certbot Requires EPEL Repository

**Problem**: On AlmaLinux 9, `certbot` is not available in default repositories. Running `dnf install certbot` fails with "No match for argument".

**Solution Added**:
```bash
# Install EPEL repository first
dnf install epel-release -y

# Then install certbot
dnf install certbot python3-certbot-nginx -y
```

**Where Updated**:
- Part 9: SSL Certificate installation
- Command cheatsheet

---

### 3. IP Address Access Configuration

**Problem**: Nginx configuration only accepted requests with the domain name. Accessing via IP address (http://87.106.23.135) resulted in 403 Forbidden.

**Solution Added**:
- Updated nginx `server_name` directive to include IP address:
```nginx
server_name backoffice.depotcamp.com 87.106.23.135;
```

**Where Updated**:
- Part 7: Nginx configuration template
- Created separate guide: `NGINX_IP_ACCESS_CONFIGURATION.md`

---

### 4. Testing Workflow Enhanced

**Problem**: Original guide assumed DNS was configured before testing.

**Solution Added**:
- Step-by-step testing via IP address first
- Separate testing for IP and domain
- Clear indication that SSL should only be installed after DNS is working

**Where Updated**:
- Part 8: Enhanced with IP-based testing
- Added diagnostic commands
- Updated test sequence

---

### 5. File Permissions Refined

**Problem**: Original guide used `chmod -R 755` which gives execute permissions to all files.

**Solution Added**:
```bash
# Directories: 755 (rwxr-xr-x)
find /var/www/backoffice.depotcamp.com -type d -exec chmod 755 {} \;

# Files: 644 (rw-r--r--)
find /var/www/backoffice.depotcamp.com -type f -exec chmod 644 {} \;
```

**Where Updated**:
- Part 6: File deployment
- Troubleshooting section
- Command cheatsheet

---

### 6. Firebase Authorization for IP Access

**Problem**: Guide only mentioned authorizing the domain, but not IP address for testing.

**Solution Added**:
- Instructions to authorize both IP address and domain in Firebase
- Emphasized that both can be authorized simultaneously

**Where Updated**:
- Part 11: Firebase configuration section

---

## New Features Added

### 1. Comprehensive Troubleshooting

Added detailed diagnostic commands:
```bash
# Full diagnostic report
echo "SELinux:" && getenforce
echo "Nginx:" && systemctl status nginx --no-pager
echo "Files:" && ls -la /var/www/backoffice.depotcamp.com/ | head -5
echo "Config:" && grep -E "server_name|root" /etc/nginx/conf.d/backoffice.depotcamp.com.conf
echo "Errors:" && tail -10 /var/log/nginx/error.log
```

### 2. Additional Documentation

Created new guides:
- `NGINX_IP_ACCESS_CONFIGURATION.md` - Detailed IP access setup
- `TROUBLESHOOT_403_ERROR.md` - Step-by-step 403 error resolution
- `DEPLOYMENT_GUIDE_UPDATES.md` - This document

### 3. Enhanced Useful Commands Section

Added:
- SELinux check and fix commands
- DNS verification commands
- Detailed website testing commands
- Full diagnostic script

---

## Files Updated

1. ✅ `backoffice/DEPLOYMENT_SSH_NGINX_GUIDE.md`
   - Updated nginx config template (added IP to server_name)
   - Added SELinux fix steps in Part 6
   - Updated EPEL/certbot installation in Part 9
   - Enhanced testing section in Part 8
   - Improved troubleshooting for 403 errors
   - Updated useful commands section
   - Added Firebase IP authorization

2. ✅ `backoffice/DEPLOYMENT_COMMAND_CHEATSHEET.md`
   - Added SELinux fix to first-time setup
   - Added EPEL installation before certbot
   - Enhanced troubleshooting section
   - Improved file permission commands
   - Added diagnostic commands

3. ✅ `docs/generated/NGINX_IP_ACCESS_CONFIGURATION.md` (NEW)
   - Complete guide for IP-based access
   - Troubleshooting 403 errors
   - Migration path from IP to domain
   - Firebase configuration for IP

4. ✅ `docs/generated/TROUBLESHOOT_403_ERROR.md` (NEW)
   - Systematic 403 error diagnosis
   - Step-by-step fixes
   - Common causes and solutions
   - Diagnostic scripts

---

## Deployment Workflow (Updated)

### Phase 1: Initial Deployment via IP
1. Build app locally
2. Upload to server
3. Extract files
4. **Fix SELinux** (new step)
5. Configure nginx with IP in server_name
6. Test via IP address
7. Authorize IP in Firebase

### Phase 2: Add Domain (When DNS Ready)
1. Verify DNS points to server IP
2. Test domain access (already configured in nginx)
3. Install EPEL repository
4. Install certbot
5. Get SSL certificate
6. Test HTTPS
7. Authorize domain in Firebase

---

## Key Lessons Learned

1. **AlmaLinux 9 Specifics**:
   - SELinux is the #1 cause of 403 errors
   - Certbot requires EPEL repository
   - Always check `getenforce` when troubleshooting

2. **Deployment Best Practices**:
   - Test via IP before domain
   - Don't install SSL until DNS is working
   - Keep SELinux enabled with correct contexts
   - Use specific permissions (755 for dirs, 644 for files)

3. **Firebase Configuration**:
   - Can authorize multiple domains/IPs
   - Required for authentication to work
   - Should include both IP and domain for flexibility

---

## Testing Checklist

Before considering deployment complete:

- [ ] Website loads via IP address
- [ ] No 403 errors
- [ ] Files are correctly extracted
- [ ] SELinux is properly configured
- [ ] Nginx is running and configured
- [ ] Firewall allows HTTP/HTTPS
- [ ] Firebase authorized IP/domain
- [ ] (Optional) DNS points to server
- [ ] (Optional) SSL certificate installed
- [ ] (Optional) HTTPS redirect working

---

## Common Issues & Quick Fixes

### Issue: 403 Forbidden
**Quick Fix**: `setenforce 0` then `chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/` then `setenforce 1`

### Issue: Certbot not found
**Quick Fix**: `dnf install epel-release -y` then retry certbot installation

### Issue: Firebase login fails
**Quick Fix**: Add IP/domain to Firebase authorized domains

### Issue: IP access gives 403
**Quick Fix**: Add IP to nginx `server_name` directive

---

## Maintenance Notes

### When to Re-run SELinux Fix

Run SELinux fix whenever:
- You upload new files
- You get permission denied errors
- After major updates

```bash
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
```

### Updating the Website

The update workflow automatically includes permission fixes:
```bash
# After uploading new files
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
systemctl reload nginx
```

---

## Future Improvements

Potential enhancements for the guides:

1. **Automated deployment script** - Single command deployment
2. **Backup/restore procedures** - Automated backups
3. **Monitoring setup** - Uptime monitoring
4. **Performance optimization** - Caching, compression
5. **Security hardening** - Fail2ban, SSH keys, non-root user

---

*Last Updated: January 27, 2026*  
*Version: 2.0*  
*Status: Production-tested on AlmaLinux 9*

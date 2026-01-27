# 🚀 Quick Command Cheatsheet - SSH Deployment

**Server**: 87.106.23.135  
**Domain**: backoffice.depotcamp.com  
**User**: root

---

## LOCAL MACHINE COMMANDS

### Build App
```bash
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice
./build-for-cloudpanel.sh
# Select: 1 (Production)
```

### Upload to Server
```bash
cd build/web
scp backoffice-web.zip root@87.106.23.135:/var/www/backoffice.depotcamp.com/
```

---

## SERVER COMMANDS (SSH)

### Connect to Server
```bash
ssh root@87.106.23.135
```

### First-Time Setup
```bash
# Update system
dnf update -y

# Install Nginx
dnf install nginx -y
systemctl start nginx
systemctl enable nginx

# Configure firewall
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload

# Create website directory
mkdir -p /var/www/backoffice.depotcamp.com
chmod 755 /var/www/backoffice.depotcamp.com
```

### Deploy Files
```bash
# Go to website directory
cd /var/www/backoffice.depotcamp.com

# Extract files
dnf install unzip -y
unzip backoffice-web.zip
rm backoffice-web.zip

# Set permissions
chmod -R 755 /var/www/backoffice.depotcamp.com
```

### Nginx Configuration
```bash
# Create/edit config
nano /etc/nginx/conf.d/backoffice.depotcamp.com.conf

# Test config
nginx -t

# Reload Nginx
systemctl reload nginx
```

### SSL Certificate
```bash
# Install certbot
dnf install certbot python3-certbot-nginx -y

# Get certificate
certbot --nginx -d backoffice.depotcamp.com

# Enable auto-renewal
systemctl enable certbot-renew.timer
systemctl start certbot-renew.timer
```

---

## UPDATE WORKFLOW

### Local Machine
```bash
cd /Users/tchisky/StudioProjects/DepotCamp/backoffice
./build-for-cloudpanel.sh  # Select 1
cd build/web
scp backoffice-web.zip root@87.106.23.135:/tmp/
```

### Server
```bash
ssh root@87.106.23.135
rm -rf /var/www/backoffice.depotcamp.com/*
cd /var/www/backoffice.depotcamp.com
unzip /tmp/backoffice-web.zip
rm /tmp/backoffice-web.zip
systemctl reload nginx
```

---

## USEFUL COMMANDS

### Nginx
```bash
systemctl status nginx          # Check status
systemctl reload nginx          # Reload config
nginx -t                        # Test config
tail -50 /var/log/nginx/error.log  # View errors
```

### SSL
```bash
certbot certificates            # Check certificates
certbot renew                   # Renew manually
```

### Firewall
```bash
firewall-cmd --list-all         # Show all rules
firewall-cmd --list-services    # Show allowed services
```

### Files
```bash
ls -lah /var/www/backoffice.depotcamp.com/  # List files
df -h                                        # Check disk space
```

---

## TROUBLESHOOTING

### Website not loading
```bash
systemctl status nginx
nginx -t
firewall-cmd --list-services
```

### 403 Forbidden
```bash
chmod -R 755 /var/www/backoffice.depotcamp.com
```

### SELinux issues
```bash
chcon -R -t httpd_sys_content_t /var/www/backoffice.depotcamp.com/
```

### Check DNS
```bash
dig backoffice.depotcamp.com
```

---

## IMPORTANT PATHS

| Item | Path |
|------|------|
| Website files | `/var/www/backoffice.depotcamp.com/` |
| Nginx config | `/etc/nginx/conf.d/backoffice.depotcamp.com.conf` |
| Error logs | `/var/log/nginx/error.log` |
| Access logs | `/var/log/nginx/access.log` |
| SSL certs | `/etc/letsencrypt/live/backoffice.depotcamp.com/` |

---

**📖 Full Guide**: `DEPLOYMENT_SSH_NGINX_GUIDE.md`

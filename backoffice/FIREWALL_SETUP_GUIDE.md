# Firewall Configuration Guide - AlmaLinux 9

**Problem**: `firewall-cmd: command not found`  
**Solution**: Install and configure firewall

---

## Option 1: Install and Use Firewalld (Recommended)

### Step 1: Install Firewalld

```bash
dnf install firewalld -y
```

**Expected Output**:
```
Installed:
  firewalld-...
Complete!
```

### Step 2: Start Firewalld

```bash
systemctl start firewalld
```

**Expected Output**: (none means success)

### Step 3: Enable Firewalld (start on boot)

```bash
systemctl enable firewalld
```

**Expected Output**:
```
Created symlink...
```

### Step 4: Verify Firewalld is Running

```bash
firewall-cmd --state
```

**Expected Output**:
```
running
```

✅ **If you see "running"**, continue to Step 5!

### Step 5: Open HTTP Port (80)

```bash
firewall-cmd --permanent --add-service=http
```

**Expected Output**:
```
success
```

### Step 6: Open HTTPS Port (443)

```bash
firewall-cmd --permanent --add-service=https
```

**Expected Output**:
```
success
```

### Step 7: Reload Firewall

```bash
firewall-cmd --reload
```

**Expected Output**:
```
success
```

### Step 8: Verify Ports are Open

```bash
firewall-cmd --list-services
```

**Expected Output**: Should show `http https` among other services

### Step 9: Check All Settings

```bash
firewall-cmd --list-all
```

**Expected Output**:
```
public (active)
  target: default
  ...
  services: cockpit dhcpv6-client http https ssh
  ports: 
  ...
```

✅ **Firewall is now configured!** Go back to the main deployment guide, Part 4.

---

## Option 2: Check for Other Firewalls

### Check if iptables is running

```bash
systemctl status iptables
```

**If it shows "active"**:

```bash
# Allow HTTP
iptables -A INPUT -p tcp --dport 80 -j ACCEPT

# Allow HTTPS
iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# Save rules
service iptables save

# Or on newer systems:
iptables-save > /etc/sysconfig/iptables
```

### Check if ufw is installed

```bash
which ufw
```

**If found**:

```bash
ufw allow 80/tcp
ufw allow 443/tcp
ufw enable
ufw status
```

### Check if nftables is running

```bash
systemctl status nftables
```

**If active**: You may need to configure nftables rules (advanced)

---

## Option 3: Disable Firewall (NOT RECOMMENDED for Production)

**⚠️ WARNING**: Only do this for testing! Your server will be less secure.

If you want to proceed without a firewall temporarily:

### Check all firewalls and disable

```bash
# Stop firewalld (if exists)
systemctl stop firewalld 2>/dev/null
systemctl disable firewalld 2>/dev/null

# Stop iptables (if exists)
systemctl stop iptables 2>/dev/null
systemctl disable iptables 2>/dev/null

# Disable SELinux (if blocking)
setenforce 0
```

**Then continue with the main deployment guide.**

**⚠️ IMPORTANT**: Re-enable firewall after you confirm the website works!

---

## Verify Ports are Accessible (External Check)

After configuring firewall, test from your computer (not SSH):

### Test Port 80 (HTTP)

```bash
curl -I http://87.106.23.135
```

**Expected**: Should get a response (not "Connection refused")

### Test Port 443 (HTTPS)

```bash
curl -I https://87.106.23.135
```

**Expected**: Should get a response (might show certificate error - that's OK)

### Use Online Port Checker

Go to: https://www.yougetsignal.com/tools/open-ports/

- Enter IP: `87.106.23.135`
- Enter Port: `80`
- Click "Check"
- Should show: **Open** ✅

Repeat for port `443`

---

## Check if IONOS Firewall is Blocking

Your IONOS server might have a **control panel firewall** separate from the server.

### Via IONOS Control Panel:

1. Log in to: https://my.ionos.com
2. Go to **Server & Cloud**
3. Select your server: `87.106.23.135`
4. Look for **"Firewall"** or **"Security"** section
5. Ensure ports **80** and **443** are **allowed**

**Common IONOS Firewall Settings:**
- **Port 80** (HTTP): Allow from anywhere (0.0.0.0/0)
- **Port 443** (HTTPS): Allow from anywhere (0.0.0.0/0)
- **Port 22** (SSH): Allow from anywhere (or your IP only for security)

---

## Quick Commands Summary

### For Firewalld (Recommended):

```bash
# Install
dnf install firewalld -y

# Start and enable
systemctl start firewalld
systemctl enable firewalld

# Open ports
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --add-service=https
firewall-cmd --reload

# Verify
firewall-cmd --list-services
```

### Check What's Installed:

```bash
# Check firewalld
systemctl status firewalld

# Check iptables
systemctl status iptables

# Check for any blocking
ss -tuln | grep ':80\|:443'
```

---

## Troubleshooting

### Issue: "Failed to start firewalld.service"

**Try**:
```bash
dnf reinstall firewalld -y
systemctl start firewalld
```

### Issue: Ports still blocked after configuration

**Check SELinux**:
```bash
getenforce
```

If shows `Enforcing`, temporarily set to permissive:
```bash
setenforce 0
```

**Check if Nginx is listening**:
```bash
ss -tuln | grep ':80'
```

Should show:
```
LISTEN  0  511  0.0.0.0:80  0.0.0.0:*
```

### Issue: "FirewallD is not running"

**Start it**:
```bash
systemctl start firewalld
systemctl status firewalld
```

---

## After Firewall is Configured

✅ **Continue with the main deployment guide**, Part 4: Create Website Directory

---

## Security Notes

1. **Always have a firewall enabled** in production
2. **Only open necessary ports**: 22 (SSH), 80 (HTTP), 443 (HTTPS)
3. **Consider restricting SSH** to your IP only:
   ```bash
   firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="YOUR_IP" port port="22" protocol="tcp" accept'
   ```
4. **Monitor firewall logs**:
   ```bash
   journalctl -u firewalld -f
   ```

---

## Need More Help?

If none of these work:

1. **Check what's running**:
   ```bash
   systemctl list-units --type=service --state=running | grep -E 'firewall|iptables|nft'
   ```

2. **Check listening ports**:
   ```bash
   ss -tuln
   ```

3. **Check IONOS control panel** for external firewall

4. **Test without firewall temporarily** (Option 3) to confirm website works

---

**Once firewall is configured**, return to:
**Main Guide → Part 4: Create Website Directory**

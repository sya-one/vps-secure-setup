# VPS Secure Setup

Production-ready bootstrap script for securing and preparing fresh Ubuntu and Debian VPS instances.

Designed for infrastructure engineers, DevOps teams, cloud administrators, homelabs, and production deployments.

The script applies secure defaults while remaining infrastructure-neutral and avoiding server branding.

---

## Features

### Security

* Create non-root administrator account
* Disable SSH root login
* SSH hardening
* Configure UFW firewall
* Enable Fail2Ban
* Enable automatic security updates

### Infrastructure

* System update and upgrade
* Install administration utilities
* Install Docker Engine
* Configure Docker permissions

### Operations

* Idempotent-friendly design
* Installation logging
* Minimal assumptions
* Clean production defaults

---

# Supported Operating Systems

Supported:

* Ubuntu 22.04+
* Ubuntu 24.04+
* Debian 12+

Other Debian-based systems may work but are not officially tested.

---

# Quick Start

SSH into your new server:

```bash
ssh root@SERVER_IP
```

Download:

```bash
curl -fsSL \
https://raw.githubusercontent.com/sya-one/vps-secure-setup/main/setup.sh \
-o setup.sh
```

Make executable:

```bash
chmod +x setup.sh
```

Run:

```bash
sudo ./setup.sh
```

---

# Alternative Installation

Using wget:

```bash
wget \
https://raw.githubusercontent.com/sya-one/vps-secure-setup/main/setup.sh
```

```bash
chmod +x setup.sh
```

```bash
sudo ./setup.sh
```

---

# Verify Before Running

Inspect script:

```bash
cat setup.sh
```

Optional checksum:

```bash
sha256sum setup.sh
```

---

# Installation Flow

The script performs:

```text
1. User Creation
2. Package Updates
3. Utility Installation
4. SSH Hardening
5. Fail2Ban Setup
6. Automatic Updates
7. Firewall Configuration
8. Docker Installation
```

---

# Installed Packages

```text
curl
wget
git
vim
nano
ufw
fail2ban
htop
jq
unzip
ca-certificates
gnupg
software-properties-common
unattended-upgrades
apt-transport-https
docker
```

---

# SSH Configuration

Applied configuration:

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication yes
MaxAuthTries 3
LoginGraceTime 20
ClientAliveInterval 300
ClientAliveCountMax 2
```

---

# Firewall Configuration

Applied rules:

```text
Default Incoming: DENY
Default Outgoing: ALLOW
Allow: OpenSSH
```

Firewall enabled automatically.

---

# Docker

Docker Engine installs automatically.

Verify:

```bash
docker version
```

Test:

```bash
docker run hello-world
```

---

# Logs

Execution log:

```bash
/var/log/vps-secure-setup.log
```

View logs:

```bash
sudo tail -f /var/log/vps-secure-setup.log
```

---

# Post Installation

Reconnect:

```bash
ssh USER@SERVER_IP
```

Verify:

```bash
sudo ufw status
```

```bash
sudo fail2ban-client status
```

```bash
docker ps
```

---

# Updating

Pull latest version:

```bash
git pull
```

or re-download:

```bash
curl -fsSL \
https://raw.githubusercontent.com/sya-one/vps-secure-setup/main/setup.sh \
-o setup.sh
```

---

# Security Notes

This project provides baseline hardening.

Recommended for production:

* SSH keys only
* Private networking
* Backups
* Monitoring
* Centralized logging
* Secret management
* Multi-factor authentication
* Cloud firewall rules

---

# Roadmap

* [x] Docker support
* [x] Automatic updates
* [ ] Docker Compose
* [ ] Reverse proxy
* [ ] Monitoring
* [ ] Backup automation
* [ ] CIS profile
* [ ] Kubernetes bootstrap

---

# Contributing

Contributions are welcome.

Workflow:

```text
Fork
→ Create Branch
→ Commit
→ Open Pull Request
```

---

# License

MIT License

---

## Maintainer

Powered by Horsemen Technologies

Infrastructure • Security • Automation

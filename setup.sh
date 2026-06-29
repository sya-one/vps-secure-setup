```bash
#!/usr/bin/env bash

# ==============================================================================
# VPS SECURE SETUP
# Production Bootstrap for Ubuntu & Debian
#
# Maintained by Horsemen Technologies
#
# This script:
# - Creates non-root administrator
# - Hardens SSH
# - Updates OS
# - Installs operational tooling
# - Enables automatic security updates
# - Configures firewall
# - Installs Docker
#
# Safe to run multiple times.
#
# Version: 2.0.0
# ==============================================================================

set -Eeuo pipefail

VERSION="2.0.0"
LOG_FILE="/var/log/vps-secure-setup.log"

GREEN="\033[0;32m"
BLUE="\033[0;34m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
NC="\033[0m"

exec > >(tee -a "$LOG_FILE") 2>&1

die() {
    echo -e "\n${RED}ERROR:${NC} $1"
    exit 1
}

step() {
    echo
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

ok() {
    echo -e "${GREEN}DONE${NC}"
}

info() {
    echo -e "${YELLOW}$1${NC}"
}

wait_for_apt() {
while \
fuser /var/lib/dpkg/lock >/dev/null 2>&1 || \
fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1
do
sleep 3
done
}

require_root() {
[ "$EUID" -eq 0 ] || die "Run as root"
}

detect_os() {
source /etc/os-release

case "$ID" in
ubuntu|debian)
;;
*)
die "Only Ubuntu and Debian supported"
;;
esac
}

ensure_package() {
dpkg -s "$1" >/dev/null 2>&1 || \
apt-get install -y "$1"
}

configure_user() {

step "1/8 User Setup"

while true
do

read -rp "Admin username: " USERNAME

[[ -n "$USERNAME" ]] || continue

if id "$USERNAME" >/dev/null 2>&1
then
info "User already exists"
break
fi

if [[ "$USERNAME" =~ ^[a-z][a-z0-9_-]+$ ]]
then
useradd -m -s /bin/bash "$USERNAME"
passwd "$USERNAME"
usermod -aG sudo "$USERNAME"

break
fi

done

ok
}

configure_ssh() {

step "2/8 SSH Hardening"

mkdir -p /etc/ssh/sshd_config.d

cat >/etc/ssh/sshd_config.d/99-security.conf <<EOF
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication yes
MaxAuthTries 3
LoginGraceTime 20
ClientAliveInterval 300
ClientAliveCountMax 2
X11Forwarding no
AllowAgentForwarding no
AllowTcpForwarding yes
EOF

sshd -t

systemctl restart ssh || systemctl restart sshd

ok
}

system_upgrade() {

step "3/8 System Updates"

wait_for_apt

apt-get update

DEBIAN_FRONTEND=noninteractive \
apt-get upgrade -y

ok
}

install_utilities() {

step "4/8 Installing Utilities"

PACKAGES=(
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
)

for p in "${PACKAGES[@]}"
do
ensure_package "$p"
done

ok
}

configure_fail2ban() {

step "5/8 Configure Fail2Ban"

systemctl enable fail2ban

cat >/etc/fail2ban/jail.local <<EOF
[sshd]
enabled=true
maxretry=5
findtime=10m
bantime=1h
EOF

systemctl restart fail2ban

ok
}

enable_updates() {

step "6/8 Automatic Updates"

cat >/etc/apt/apt.conf.d/20auto-upgrades <<EOF
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

systemctl enable apt-daily.timer
systemctl enable apt-daily-upgrade.timer

ok
}

configure_firewall() {

step "7/8 Firewall"

ufw --force reset

ufw default deny incoming
ufw default allow outgoing

ufw allow OpenSSH

ufw --force enable

ok
}

install_docker() {

step "8/8 Docker"

if ! command -v docker >/dev/null
then

curl -fsSL https://get.docker.com \
| sh

systemctl enable docker

fi

systemctl start docker

if id "$USERNAME" >/dev/null 2>&1
then
usermod -aG docker "$USERNAME"
fi

ok
}

summary() {

IP=$(
hostname -I |
awk '{print $1}'
)

echo
echo "========================================="
echo "SETUP COMPLETE"
echo "========================================="
echo
echo "Server IP: $IP"
echo "Admin User: $USERNAME"
echo
echo "Reconnect:"
echo
echo "ssh $USERNAME@$IP"
echo
echo "Logs:"
echo "$LOG_FILE"
echo
echo "Maintained by Horsemen Technologies"
echo
}

main() {

require_root

detect_os

configure_user

system_upgrade

install_utilities

configure_ssh

configure_fail2ban

enable_updates

configure_firewall

install_docker

summary

}

main
```

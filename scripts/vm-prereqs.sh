#!/usr/bin/env bash
# scripts/vm-prereqs.sh - Install Docker/UFW/CrowdSec/cloudflared/Trivy after Ubuntu install (donkey simple)

set -euo pipefail

echo "==> Updating system"
sudo apt update && sudo apt upgrade -y

echo "==> Install base tools"
sudo apt install -y curl git ufw openssl apache2-utils wget apt-transport-https lsb-release gnupg

echo "==> Docker install"
curl -fsSL https://get.docker.com | sudo sh
sudo apt install -y docker-compose-plugin
sudo usermod -aG docker $USER
newgrp docker
docker run --rm hello-world || true

echo "==> CrowdSec install (host IDS/IPS)"
curl -s https://packagecloud.io/install/repositories/crowdsec/crowdsec/script.deb.sh | sudo bash
sudo apt update &amp;&amp; sudo apt install -y crowdsec crowdsec-firewall-bouncer-iptables
sudo cscli collections install crowdsecurity/traefik crowdsecurity/http-cve
sudo systemctl enable --now crowdsec

echo "==> UFW firewall + CrowdSec integration"
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
sudo ufw status verbose

echo "==> Install security scanning tools"
sudo apt update
sudo apt install -y trivy

echo "==> Cloudflare Tunnel (cloudflared)"
wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
sudo apt install ./cloudflared-linux-amd64.deb
rm cloudflared-linux-amd64.deb
cloudflared --version

echo "==> VM prereqs complete!"
echo "Next: cd ~ &amp;&amp; git clone YOUR_GIT_REPO_URL security-ca &amp;&amp; cd security-ca &amp;&amp; chmod +x scripts/*.sh &amp;&amp; ./scripts/full-vm-bootstrap.sh"

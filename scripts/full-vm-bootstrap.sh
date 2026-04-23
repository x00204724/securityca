#!/usr/bin/env bash
# scripts/full-vm-bootstrap.sh - Complete Ubuntu VM bootstrap after fresh install
# Run as ubuntu user after first reboot/SSH

set -euo pipefail

echo "=== Full VM Bootstrap for Security CA ==="

# Run prereqs (Docker, UFW, new stuff)
./scripts/vm-prereqs.sh

echo "=== Project deploy and stack start ==="
cd /opt/security-ca
chmod +x scripts/*.sh

# User must edit .env first time
if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "ERROR: Please edit /opt/security-ca/.env then re-run this script"
  exit 1
fi

./scripts/setup.sh
docker compose up -d
./scripts/crowdsec-bouncer-key.sh
./scripts/verify.sh

echo "=== Bootstrap complete! ==="
echo "Add to Windows hosts: $(ip addr show enp0s8 | grep inet | awk '{print $2}' | cut -d/ -f1) app.local auth.local etc"
echo "Run: ./scripts/cloudflare-tunnel.sh for external access"


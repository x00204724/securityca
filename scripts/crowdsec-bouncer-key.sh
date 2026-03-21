#!/usr/bin/env bash
# scripts/crowdsec-bouncer-key.sh
# Run AFTER the stack is up to register the Traefik bouncer and update .env
set -euo pipefail

ROOT="$(dirname "$0")/.."

echo "==> Registering CrowdSec Traefik bouncer"
KEY=$(docker exec crowdsec cscli bouncers add traefik-bouncer -o raw 2>/dev/null || \
      docker exec crowdsec cscli bouncers inspect traefik-bouncer -o raw | grep ApiKey | awk '{print $2}')

if [[ -z "$KEY" ]]; then
  echo "ERROR: Could not retrieve bouncer key"; exit 1
fi

# Update .env
sed -i "s|CROWDSEC_BOUNCER_KEY=.*|CROWDSEC_BOUNCER_KEY=${KEY}|" "$ROOT/.env"
echo "==> Bouncer key written to .env"
echo "==> Restarting crowdsec-bouncer"
docker compose -f "$ROOT/docker-compose.yml" restart crowdsec-bouncer

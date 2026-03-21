#!/usr/bin/env bash
# scripts/setup.sh — one-time environment bootstrap
set -euo pipefail

CERT_DIR="$(dirname "$0")/../traefik/certs"
DYNAMIC_DIR="$(dirname "$0")/../traefik/dynamic"
ROOT="$(dirname "$0")/.."

echo "==> Checking dependencies"
for cmd in docker openssl htpasswd ufw; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "ERROR: $cmd not found"; exit 1; }
done

# ── TLS self-signed cert ────────────────────────────────────────────────────
echo "==> Generating self-signed TLS certificate"
mkdir -p "$CERT_DIR"
openssl req -x509 -nodes -days 365 -newkey rsa:4096 \
  -keyout "$CERT_DIR/local.key" \
  -out    "$CERT_DIR/local.crt" \
  -subj "/CN=local" \
  -addext "subjectAltName=DNS:local,DNS:app.local,DNS:auth.local,DNS:logs.local,DNS:metrics.local,DNS:traefik.local"
echo "   Certificate written to $CERT_DIR"

# ── htpasswd for dashboard basic-auth ───────────────────────────────────────
echo "==> Creating .htpasswd for dashboard auth"
read -rsp "Enter dashboard password: " DASH_PW; echo
htpasswd -cbB "$DYNAMIC_DIR/.htpasswd" admin "$DASH_PW"
echo "   .htpasswd written"

# ── .env from template ───────────────────────────────────────────────────────
if [[ ! -f "$ROOT/.env" ]]; then
  cp "$ROOT/.env.example" "$ROOT/.env"
  echo "==> .env created from template — EDIT IT before starting the stack"
else
  echo "==> .env already exists, skipping"
fi

# ── UFW rules ────────────────────────────────────────────────────────────────
echo "==> Applying UFW firewall rules"
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
echo "   UFW rules applied"

echo ""
echo "==> Setup complete."
echo "    1. Edit .env with real secrets"
echo "    2. Run: docker compose up -d"
echo "    3. After first start, run scripts/crowdsec-bouncer-key.sh to register the bouncer"

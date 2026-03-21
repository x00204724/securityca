#!/usr/bin/env bash
# scripts/run-trivy.sh — scans all stack images and saves results to security/trivy-or-grype/
set -euo pipefail

OUT_DIR="$(dirname "$0")/../security/trivy-or-grype"
mkdir -p "$OUT_DIR"

IMAGES=(
  "traefik:v3.0"
  "quay.io/keycloak/keycloak:24.0"
  "traefik/whoami:latest"
  "amir20/dozzle:latest"
  "prom/prometheus:latest"
  "grafana/grafana:latest"
  "crowdsecurity/crowdsec:latest"
)

for IMG in "${IMAGES[@]}"; do
  SAFE_NAME="${IMG//[:\/]/_}"
  echo "==> Scanning $IMG"
  trivy image --exit-code 0 --severity HIGH,CRITICAL \
    --format table "$IMG" \
    > "${OUT_DIR}/${SAFE_NAME}.txt" 2>&1
  echo "   Saved to ${OUT_DIR}/${SAFE_NAME}.txt"
done

echo "==> All scans complete"

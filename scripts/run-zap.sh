#!/usr/bin/env bash
# scripts/run-zap.sh — runs OWASP ZAP baseline scan against web entrypoints
set -euo pipefail

OUT_DIR="$(dirname "$0")/../security/zap"
mkdir -p "$OUT_DIR"

TARGETS=("https://app.local" "https://auth.local")

for TARGET in "${TARGETS[@]}"; do
  SAFE_NAME="${TARGET//[:\/.]/\_}"
  echo "==> ZAP baseline scan: $TARGET"
  docker run --rm \
    --network host \
    -v "${OUT_DIR}:/zap/wrk:rw" \
    ghcr.io/zaproxy/zaproxy:stable \
    zap-baseline.py \
      -t "$TARGET" \
      -r "${SAFE_NAME}-report.html" \
      -J "${SAFE_NAME}-report.json" \
      --auto \
      -I 2>&1 | tee "${OUT_DIR}/${SAFE_NAME}-stdout.txt"
  echo "   Report saved to ${OUT_DIR}/"
done

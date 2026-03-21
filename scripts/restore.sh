#!/usr/bin/env bash
# scripts/restore.sh — restores volumes from a backup directory
# Usage: ./restore.sh <backup-dir>
set -euo pipefail

BACKUP_DIR="${1:?Usage: restore.sh <backup-dir>}"
VOLUMES=(keycloak_data prometheus_data grafana_data crowdsec_data crowdsec_db)

for VOL in "${VOLUMES[@]}"; do
  ARCHIVE="${BACKUP_DIR}/${VOL}.tar.gz"
  if [[ -f "$ARCHIVE" ]]; then
    echo "==> Restoring $VOL"
    docker run --rm \
      -v "${VOL}:/data" \
      -v "${BACKUP_DIR}:/backup:ro" \
      busybox sh -c "rm -rf /data/* && tar xzf /backup/${VOL}.tar.gz -C /data"
  else
    echo "WARN: $ARCHIVE not found, skipping"
  fi
done

echo "==> Restore complete. Restart the stack: docker compose up -d"

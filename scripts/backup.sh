#!/usr/bin/env bash
# scripts/backup.sh — backs up all named Docker volumes to ./backups/
set -euo pipefail

BACKUP_DIR="$(dirname "$0")/../backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

VOLUMES=(keycloak_data prometheus_data grafana_data crowdsec_data crowdsec_db)

for VOL in "${VOLUMES[@]}"; do
  echo "==> Backing up $VOL"
  docker run --rm \
    -v "${VOL}:/data:ro" \
    -v "${BACKUP_DIR}:/backup" \
    busybox tar czf "/backup/${VOL}.tar.gz" -C /data .
done

echo "==> Backup complete: $BACKUP_DIR"

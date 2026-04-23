#!/usr/bin/env bash
# scripts/cloudflare-tunnel.sh - Setup persistent Cloudflare Tunnel systemd service
# Usage: ./scripts/cloudflare-tunnel.sh [start|stop|status]

set -euo pipefail

SERVICE_FILE=/etc/systemd/system/cloudflared.service
TUNNEL_NAME="security-ca-tunnel"

case "${1:-}" in
  install)
    sudo tee $SERVICE_FILE >/dev/null <<EOF
[Unit]
Description=Cloudflare Tunnel
After=network.target

[Service]
ExecStart=/usr/local/bin/cloudflared tunnel --no-autoupdate run --name $TUNNEL_NAME --url https://localhost:443 --no-tls-verify
Restart=always
User=nobody

[Install]
WantedBy=multi-user.target
EOF

    sudo systemctl daemon-reload
    sudo systemctl enable cloudflared
    echo "Service installed. Run './scripts/cloudflare-tunnel.sh start' or sudo systemctl start cloudflared"
    ;;
  start)
    sudo systemctl start cloudflared
    sudo systemctl status cloudflared --no-pager -l
    ;;
  stop)
    sudo systemctl stop cloudflared
    ;;
  status)
    sudo systemctl status cloudflared --no-pager -l
    ;;
  logs)
    sudo journalctl -u cloudflared -f
    ;;
  *)
    echo "Usage: $0 {install|start|stop|status|logs}"
    exit 1
    ;;
esac

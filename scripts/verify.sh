#!/usr/bin/env bash
# scripts/verify.sh — smoke-tests the running stack
set -euo pipefail

PASS=0; FAIL=0

check() {
  local desc="$1"; shift
  if "$@" &>/dev/null; then
    echo "  [PASS] $desc"
    ((PASS++))
  else
    echo "  [FAIL] $desc"
    ((FAIL++))
  fi
}

echo "==> Service health checks"
for SVC in traefik keycloak whoami dozzle prometheus grafana crowdsec; do
  STATUS=$(docker inspect --format='{{.State.Status}}' "$SVC" 2>/dev/null || echo "missing")
  if [[ "$STATUS" == "running" ]]; then
    echo "  [PASS] $SVC is running"
    ((PASS++))
  else
    echo "  [FAIL] $SVC status: $STATUS"
    ((FAIL++))
  fi
done

echo ""
echo "==> HTTPS redirect check (HTTP → HTTPS)"
check "HTTP 80 redirects to HTTPS" \
  bash -c 'curl -sk -o /dev/null -w "%{http_code}" http://localhost | grep -q "301\|302"'

echo ""
echo "==> Network isolation: whoami NOT reachable from host directly"
check "whoami port not exposed on host" \
  bash -c '! curl -sk --connect-timeout 2 http://localhost:80 -H "Host: app.local" | grep -qi "whoami"'

echo ""
echo "==> Backend isolation: whoami unreachable from frontend network directly"
check "whoami not on frontend network" \
  bash -c '! docker exec traefik wget -qO- --timeout=2 http://whoami:80 2>/dev/null'

echo ""
echo "==> TLS certificate present"
check "TLS cert exists" test -f "$(dirname "$0")/../traefik/certs/local.crt"

echo ""
echo "==> UFW active"
check "UFW enabled" bash -c 'sudo ufw status | grep -q "Status: active"'

echo ""
echo "Results: ${PASS} passed, ${FAIL} failed"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1

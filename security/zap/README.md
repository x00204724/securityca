# OWASP ZAP Baseline Scan Results

Run `bash scripts/run-zap.sh` to populate this directory with HTML/JSON reports.

## Interpretation Template

| Alert | Risk | Confidence | Endpoint | Decision |
|-------|------|------------|----------|----------|
| Missing Anti-clickjacking Header | Medium | Medium | app.local | Mitigated — X-Frame-Options set via Traefik secure-headers middleware |
| CSP Not Set | Medium | High | app.local | Accept for lab; add Content-Security-Policy header in production |

## Notes

- Scans run against self-signed cert endpoints using `-I` (ignore TLS errors) flag.
- Baseline scan only; no active attack mode used.

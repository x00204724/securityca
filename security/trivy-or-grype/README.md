# Trivy Scan Results

Run `bash scripts/run-trivy.sh` to populate this directory with scan outputs.

Each image produces a `.txt` file named after the image.

## Remediation Notes Template

| Image | CVE | Severity | Status | Mitigation |
|-------|-----|----------|--------|------------|
| traefik:v3.0 | - | - | Run scan to populate | - |

## Accepted Risks (Lab Context)

- Self-signed certificates: acceptable in isolated lab; in production use Let's Encrypt or internal CA.
- `dev-file` Keycloak DB: no replication; in production use PostgreSQL with HA.
- Traefik API enabled: restricted to basic-auth behind TLS; in production restrict to localhost only.

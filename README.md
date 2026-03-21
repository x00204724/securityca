# Secure Private Cloud Hosting Environment

**Student:** [Your Name]  
**Student ID:** [Your Student ID]  
**Screencast:** [Insert OneDrive Link Here]

---

## Overview

A Defence-in-Depth, Zero Trust container stack built for a small organisation with regulated data handling requirements. The environment provides a secure web-facing service and supporting internal services using Docker + Docker Compose on Ubuntu Server LTS inside VirtualBox.

### Security Controls Implemented

- Reverse proxy (Traefik) as the single ingress point — only ports 80/443 exposed
- HTTPS/TLS enforced — all HTTP traffic redirected to HTTPS
- Network segmentation — frontend, backend, and monitoring networks
- IAM/SSO via Keycloak — RBAC with app-admin and app-user roles
- Intrusion detection/prevention via CrowdSec
- Centralised logging via Dozzle
- Metrics and monitoring via Prometheus + Grafana
- Host firewall via UFW
- External access via Cloudflare Tunnel

---

## Architecture

```
Internet
   │
   ▼
[UFW: ports 80/443 only]
   │
   ▼
[Traefik] ── frontend network ── [CrowdSec Bouncer] ── [CrowdSec]
   │
   ├── auth.local  ──► [Keycloak]  (frontend + backend networks)
   │
   └── app.local   ──► [Whoami]    (backend network only)
                        ↑ protected by Keycloak ForwardAuth + CrowdSec

Monitoring network (isolated):
  [Dozzle] [Prometheus] [Grafana] ← metrics scraped from Traefik
```

### Networks

| Network    | Services                              | Purpose                        |
|------------|---------------------------------------|--------------------------------|
| frontend   | Traefik, CrowdSec, Keycloak           | Public-facing ingress          |
| backend    | Keycloak, Whoami                      | Internal services              |
| monitoring | Traefik, Dozzle, Prometheus, Grafana  | Observability (isolated)       |

### Service URLs

| Service        | URL                     | Auth           |
|----------------|-------------------------|----------------|
| Protected App  | https://app.local       | Keycloak SSO   |
| Keycloak Admin | https://auth.local      | Keycloak admin |
| Traefik Dash   | https://traefik.local   | Basic auth     |
| Logs (Dozzle)  | https://logs.local      | Basic auth     |
| Metrics        | https://metrics.local   | Basic auth     |

---

## Prerequisites

Ubuntu Server LTS inside VirtualBox with the following installed:

```bash
sudo apt update && sudo apt install -y docker.io docker-compose-plugin ufw apache2-utils openssl
sudo usermod -aG docker $USER && newgrp docker
```

---

## Step-by-Step Setup

### 1. Clone the repository

```bash
git clone https://github.com/[your-username]/[your-repo].git
cd [your-repo]
```

### 2. Run the setup script

```bash
chmod +x scripts/*.sh
bash scripts/setup.sh
```

This will:
- Generate a self-signed TLS certificate for all `.local` hostnames
- Create `traefik/dynamic/.htpasswd` for dashboard basic-auth
- Copy `.env.example` → `.env`
- Apply UFW firewall rules (allow 22, 80, 443 — deny everything else)

### 3. Edit `.env`

```bash
nano .env
```

Fill in all `<placeholder>` values. Never commit this file — it is gitignored.

### 4. Add local DNS entries

On your **host machine** add to:
- Linux/Mac: `/etc/hosts`
- Windows: `C:\Windows\System32\drivers\etc\hosts`

```
<VM_IP>  app.local auth.local logs.local metrics.local traefik.local
```

### 5. Start the stack

```bash
docker compose up -d
```

### 6. Register the CrowdSec bouncer key

Run this once after the stack is up:

```bash
bash scripts/crowdsec-bouncer-key.sh
```

### 7. Verify everything is working

```bash
bash scripts/verify.sh
```

Expected output: all checks passing.

---

## Test Users

Realm: `secureca`

| Username     | Password env var      | Role       | Access                  |
|--------------|-----------------------|------------|-------------------------|
| admin-user   | `KC_TEST_ADMIN_PW`    | app-admin  | Full access to app      |
| regular-user | `KC_TEST_USER_PW`     | app-user   | Read-only access to app |

---

## External Access (Cloudflare Tunnel)

```bash
# Install cloudflared
curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 \
  -o /usr/local/bin/cloudflared && chmod +x /usr/local/bin/cloudflared

# Start tunnel (no domain registration needed)
cloudflared tunnel --url https://localhost:443 --no-tls-verify
```

A `*.trycloudflare.com` URL will be generated for external access.

---

## Security Testing

### Image scanning (Trivy)

```bash
# Install Trivy: https://aquasecurity.github.io/trivy/
bash scripts/run-trivy.sh
# Results saved to security/trivy-or-grype/
```

### OWASP ZAP baseline scan

```bash
bash scripts/run-zap.sh
# Reports saved to security/zap/
```

---

## Backup and Restore

```bash
# Backup all Docker volumes
bash scripts/backup.sh

# Restore from a backup
bash scripts/restore.sh backups/20250101_120000
```

---

## Network Isolation Verification

```bash
# Confirm whoami is NOT directly reachable from host
curl -k --connect-timeout 3 https://<VM_IP> -H "Host: app.local"
# Should redirect to Keycloak login — not serve app directly

# Confirm backend unreachable from Traefik container
docker exec traefik wget -qO- --timeout=2 http://whoami:80
# Should fail — whoami is on backend network only
```

---

## Directory Structure

```
/
├── docker-compose.yml
├── .env.example
├── .gitignore
├── README.md
├── traefik/
│   ├── traefik.yml              # Static config
│   ├── prometheus.yml           # Prometheus scrape config
│   ├── dynamic/
│   │   └── middlewares.yml      # TLS, auth middlewares, security headers
│   ├── certs/                   # Generated by setup.sh (gitignored)
│   └── logs/                    # Access + error logs (gitignored)
├── keycloak/
│   └── realm-export.json        # Realm with RBAC roles and clients
├── apps/                        # Reserved for custom app images
├── scripts/
│   ├── setup.sh                 # One-time bootstrap
│   ├── crowdsec-bouncer-key.sh  # Register CrowdSec bouncer
│   ├── backup.sh                # Volume backup
│   ├── restore.sh               # Volume restore
│   ├── verify.sh                # Smoke tests
│   ├── run-trivy.sh             # Image vulnerability scanning
│   └── run-zap.sh               # OWASP ZAP baseline scan
├── docs/
│   ├── README.md                # Extended docs
│   └── report.pdf               # Assessment report
├── security/
│   ├── trivy-or-grype/          # Trivy scan outputs + remediation notes
│   └── zap/                     # ZAP reports + interpretation
└── evidence/
    ├── screenshots/             # Sanitised screenshots
    └── logs/                    # Sanitised log excerpts
```

---

## Accepted Risks (Lab Context)

| Risk | Lab Reason | Production Mitigation |
|------|-----------|----------------------|
| Self-signed TLS certificate | No domain available | Use Let's Encrypt or internal CA |
| Keycloak `dev-file` database | Simplicity | Use PostgreSQL with HA replication |
| Traefik dashboard enabled | Demonstration purposes | Restrict to localhost only |
| Single VM, no replication | Lab environment | Use container orchestration (e.g. K8s) |

---

## References

- Traefik Documentation: https://doc.traefik.io/traefik/
- Keycloak Documentation: https://www.keycloak.org/documentation
- CrowdSec Documentation: https://docs.crowdsec.net/
- OWASP ZAP: https://www.zaproxy.org/
- Trivy: https://aquasecurity.github.io/trivy/
- Docker Compose: https://docs.docker.com/compose/
- UFW Manual: https://manpages.ubuntu.com/manpages/ufw.8.html

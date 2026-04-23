# Secure Private Cloud Hosting Environment - Ubuntu VM + Docker Stack

**Student:** [Your Name]  
**Student ID:** [Your ID]  
**Screencast:** [OneDrive link]

## Overview
Defence-in-Depth Zero Trust architecture with Traefik ingress, Keycloak IAM, backend isolation, CrowdSec IPS, observability.

## Donkey-Simple Setup (5 min)

### 1. Windows Host (Admin PowerShell)
```powershell
cd 'c:/Users/Lenovo/security ca'
.\\scripts\\vbox-setup.bat
```
- Downloads Ubuntu ISO, creates VM, ready.

### 2. VirtualBox GUI
- Right-click `security-ca-vm` → Start → Headless
- Console Ubuntu installer: Default → [x] OpenSSH → ubuntu/changeme123 → Reboot

### 3. SSH VM (VBoxNet0 IP from `ip a` enp0s8)
```bash
ssh ubuntu@<VM_IP>
sudo apt update &amp;&amp; sudo apt upgrade -y &amp;&amp; sudo reboot
# Re-SSH:
git clone <repo_url> ~/security-ca  # or scp from host
cd ~/security-ca
chmod +x scripts/*.sh
./scripts/vm-prereqs.sh   # Docker UFW CrowdSec cloudflared Trivy
cp .env.example .env      # nano .env - set KC passwords etc
./scripts/full-vm-bootstrap.sh  # setup certs, docker up -d, verify
```

### 4. Windows hosts file (Admin notepad C:\Windows\System32\drivers\etc\hosts)
```
<VM_IP> app.local auth.local logs.local metrics.local traefik.local
```

### 5. Test
Browser:
- https://app.local → Keycloak → admin-user / $KC_TEST_ADMIN_PW → Whoami RBAC
- https://traefik.local → admin / dashboard-pw (set in setup)
- https://logs.local Dozzle
- https://metrics.local Grafana (admin/$GRAFANA_PASSWORD)

External: `./scripts/cloudflare-tunnel.sh install start` → copy URL

### 6. Security Evidence
```bash
./scripts/run-trivy.sh
./scripts/run-zap.sh
ls security/  # reports
```

## Networks & Security
- Frontend: Traefik/Keycloak/CrowdSec
- Backend: Whoami (isolated)
- Monitoring: Dozzle/Prometheus/Grafana

UFW: 22/80/443 only
CrowdSec host + container bouncer

## Screencast Checklist (10min max)
1. .\vbox-setup.bat
2. VM start/install
3. SSH full-vm-bootstrap.sh
4. hosts file + browser tests SSO RBAC
5. Grafana logs tunnel
6. trivy/zap scans

Repo ready for ZIP submit.

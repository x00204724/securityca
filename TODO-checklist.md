# VM Ready Checklist - Updated for Automation

**Windows Host:**
- [ ] VirtualBox installed
- [ ] `cd 'c:/Users/Lenovo/security ca' &amp;&amp; .\\scripts\\vbox-setup.bat` (Admin) → VM + ISO
- [ ] VBoxNet0 exists (VBoxManage list hostonlyifs)
- [ ] hosts file (Admin): `<VM_IP> app.local auth.local logs.local metrics.local traefik.local`

**VM Setup (Headless start, console install Ubuntu SSH ubuntu/changeme123, SSH login):**
- [ ] `sudo apt update &amp;&amp; sudo apt upgrade -y &amp;&amp; sudo reboot`
- [ ] `git clone <YOUR_GIT_REPO> ~/security-ca &amp;&amp; cd ~/security-ca`
- [ ] `./scripts/vm-prereqs.sh` ✓ Docker/UFW/CrowdSec/cloudflared/Trivy
- [ ] Edit `.env` → `./scripts/full-vm-bootstrap.sh` ✓ certs/setup/docker up
- [ ] `./scripts/cloudflare-tunnel.sh install start` → tunnel URL

**Verification:**
```
docker compose ps  # all Up (7 services)
ufw status verbose  # 80/443/ssh only
systemctl status crowdsec  # active
./scripts/verify.sh  # PASS
curl -k -H 'Host: app.local' https://localhost  # Keycloak redirect
```

**Evidence Generation:**
- [ ] `./scripts/run-trivy.sh` → security/trivy-or-grype/
- [ ] `./scripts/run-zap.sh` → security/zap/

**Demo Ready:**
Browser `https://app.local` → Keycloak SSO → Whoami RBAC
`https://logs.local` Dozzle
`https://metrics.local` Grafana
Cloudflare tunnel external URL

**Screencast:** Record full flow → OneDrive
**Submit:** ZIP repo + report.pdf → Brightspace

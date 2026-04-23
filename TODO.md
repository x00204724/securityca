# Security CA - Donkey-Simple VM + Deployment Steps

## PHASE 1: VirtualBox VM Setup (Windows Host)
✅ **Step 1.1:** Download VirtualBox https://www.virtualbox.org/wiki/Downloads → Run installer → Finish.
✅ **Step 1.2:** Download Ubuntu Server 24.04 LTS ISO https://releases.ubuntu.com/24.04/ubuntu-24.04-live-server-amd64.iso → Copy to project → Rename ubuntu-24.04.iso.

✅ **Step 1.3:** VirtualBox → New → Name `security-ca-vm` → Folder project → ISO ubuntu-24.04.iso → Type Linux/Ubuntu64 → Next.
   **Screen 2 RAM:** Green slider drag RIGHT to 4096 MB → Next.
   **Screen 3 CPU:** Slider to 2 → Next.
   **Screen 4 Disk:** [x] Create new VDI → Dynamically → 30 GB → Create.

✅ **Step 1.4:** Right-click VM `security-ca-vm` → Settings → 
   System → [x] Enable EFI → OK.
   Network → Adapter 1 [x] Enable → NAT.
   Adapter 2 [+Add] [x] Enable → Host-only Adapter → VBoxNet0 → OK.

✅ **Step 1.5:** Right-click VM → Start → Headless (or Normal).

✅ **Step 1.6:** Ubuntu installer → English → Install → SSH server [x] → Continue → ubuntu/changeme123 → Install → Reboot → Login → `ip a | grep enp0s8` note IP → `sudo apt update && sudo apt upgrade -y && sudo reboot`.

## PHASE 2: Ubuntu VM Prep (Inside VM after reboot)
✅ **Step 2.1:** `sudo apt install curl git -y`
✅ **Step 2.2:** Docker `curl -fsSL https://get.docker.com | sudo sh` → `sudo apt install docker-compose-plugin -y` → `sudo usermod -aG docker ubuntu` → `newgrp docker` → `docker run hello-world`
✅ **Step 2.3:** `sudo apt install ufw openssl apache2-utils -y`
✅ **Step 2.4:** `sudo ufw default deny incoming && sudo ufw default allow outgoing && sudo ufw allow ssh && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable`

## PHASE 3: Deploy Project (VM)
✅ **Step 3.1:** `git clone YOUR_GITHUB_URL /opt/security-ca && cd /opt/security-ca` (replace YOUR_GITHUB_URL)
✅ **Step 3.2:** `chmod +x scripts/*.sh && ./scripts/vm-prereqs.sh` (if not done) → `./scripts/setup.sh`
✅ **Step 3.3:** `cp .env.example .env && nano .env` → Fill passwords
✅ **Step 3.4:** Windows hosts file Admin add `<VM_IP> app.local auth.local logs.local metrics.local traefik.local`
✅ **Step 3.5:** `docker compose up -d && ./scripts/crowdsec-bouncer-key.sh && ./scripts/verify.sh`

## PHASE 4: Test
✅ **Step 4.1:** Browser https://app.local → Keycloak admin-user login → Whoami RBAC
✅ **Step 4.2:** Cloudflare tunnel `wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 && chmod +x cloudflared && ./cloudflared tunnel --url localhost:443 --no-tls-verify`

## PHASE 5: Evidence
✅ **Step 5.1:** `./scripts/run-trivy.sh && ./scripts/run-zap.sh`
✅ **Step 5.2:** Screenshots evidence/screenshots/

## PHASE 6: Submit
✅ **Step 6.1:** Screencast OBS → OneDrive link
✅ **Step 6.2:** Zip repo → report.pdf → Brightspace

**AUTO BAT:** .\scripts\vbox-setup.bat (Admin after ISO download) = Steps 1.3-1.4 auto.
**Ping VM IP after Step 1.6!**


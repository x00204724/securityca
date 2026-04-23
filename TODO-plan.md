# Security CA Ubuntu Automation - COMPLETE

## Progress
- [x] Plan approved
- [x] vbox-setup.bat (auto ISO + VM create)
- [x] full-vm-bootstrap.sh (project/stack bootstrap)
- [x] vm-prereqs.sh (Docker/UFW/CrowdSec/cloudflared/Trivy)
- [x] cloudflare-tunnel.sh (systemd service)

## Docs
- [ ] README.md updated
- [ ] TODO-checklist.md updated

## Test Flow (run now)
1. cd c:/Users/Lenovo/security ca
2. .\scripts\vbox-setup.bat (Admin) - downloads ISO, creates VM
3. VirtualBox start VM headless, Ubuntu install (SSH, ubuntu/changeme123)
4. SSH VM IP (enp0s8), sudo apt upgrade, git clone REPO_URL security-ca, cd security-ca, ./scripts/vm-prereqs.sh
5. ./scripts/full-vm-bootstrap.sh (edit .env first)
6. Windows hosts add VM_IP *.local, test https://app.local
7. ./scripts/cloudflare-tunnel.sh install start

**Ubuntu stuff finished. Ready for test/use. Run above to verify.**

*Status: 90% - Update docs then attempt_completion*

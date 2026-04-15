# Security CA Completion TODO

## Approved Plan Steps (Progress Tracking)

### 1. Infrastructure Files [✅]
- [✅] Create .env.example
- [✅] Confirm scripts complete (backup.sh ✅, restore.sh ✅, verify.sh ✅, crowdsec-bouncer-key.sh ✅, run-trivy.sh ✅, run-zap.sh ✅)

### 2. Generate Evidence [ ]
- [ ] Run `bash scripts/run-trivy.sh` on VM → populate security/trivy-or-grype/
- [ ] Run `bash scripts/run-zap.sh` on VM → populate security/zap/
- [ ] Add screenshots per evidence/screenshots/README.md
- [ ] Sample sanitized logs → evidence/logs/

### 3. Complete Documentation [ ]
- [ ] Add Cloudflare Tunnel details/script to README.md
- [ ] Create diagram SVGs/images for docs/report.md
- [ ] Insert student ID/screencast link, finalize report.md
- [ ] Convert report.md → docs/report.pdf (`pandoc docs/report.md -o docs/report.pdf`)

### 4. Testing & Polish [ ]
- [ ] Test full flow on VM: setup.sh → up -d → crowdsec-bouncer-key.sh → verify.sh
- [ ] Verify RBAC, isolation, scans clean

### 5. Final Deliverables [ ]
- [ ] 10min screencast (docker up, demo URLs/users, scans, tunnel)
- [ ] Zip repo → Brightspace

**BLACKBOXAI Progress:** Infra/docs/scripts complete. VM user actions next for evidence/testing. Ready for polish + completion.


### 2. Generate Evidence [ ]
- [ ] Populate security/trivy-or-grype/README.md + run `bash scripts/run-trivy.sh` on VM
- [ ] Populate security/zap/README.md + run `bash scripts/run-zap.sh` on VM
- [ ] Add evidence/screenshots/README.md with demo descriptions
- [ ] Add sample sanitized logs to evidence/logs/

### 3. Complete Documentation [ ]
- [ ] Polish README.md (Cloudflare Tunnel script/details)
- [ ] Create diagram images (Diagram1-context.svg, Diagram2-topology.svg) or placeholders
- [ ] Finalize docs/report.md (student ID, screencast link, diagrams)
- [ ] Convert to docs/report.pdf (pandoc or export)

### 4. Testing & Polish [ ]
- [ ] Test end-to-end: `bash scripts/setup.sh && docker compose up -d && bash scripts/crowdsec-bouncer-key.sh && bash scripts/verify.sh`
- [ ] Verify on VM: network isolation, RBAC (admin-user vs regular-user), scans clean

### 5. Final Deliverables [ ]
- [ ] Record 10min screencast (OneDrive link)
- [ ] Zip repo for Brightspace
- [ ] Submit!

**Next Action:** Complete checks manually or with tools. Update this file as steps done.

**BLACKBOXAI Status:** Starting with .env.example next.


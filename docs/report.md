# Enterprise Security (Cloud and IoT)
# Assessment 2 – Secure Private Cloud Hosting Environment

**Name:** Annit Maria Binu
**Student ID:** x00204724
**Screencast Link:** https://your-student-onedrive.sharepoint.com/screencast.mp4  # Update after recording
**Date:** 27 April 2026

---

## 1. Problem Statement

Modern organisations handling regulated data must ensure that their systems are protected against unauthorised access, data breaches, and service disruptions. A key challenge is securely exposing web-facing services while maintaining strict control over internal systems. Traditional architectures often expose multiple services directly to the internet, significantly increasing the attack surface and the risk of compromise.

Weak authentication mechanisms and a lack of proper network segmentation can allow attackers to move laterally within a system following an initial breach. The absence of centralised logging and monitoring further compounds this risk, as suspicious activity may go undetected for extended periods. These challenges are particularly relevant for small organisations handling regulated data, where the consequences of a breach can include regulatory penalties, reputational damage, and loss of customer trust.

This project addresses these challenges by designing and implementing a secure private cloud hosting environment using containerisation technologies on an Ubuntu Server virtual machine. The solution applies core security principles including Zero Trust, Defence in Depth, and Least Privilege. A reverse proxy serves as the single ingress point, internal services are isolated using segmented Docker networks, and identity and access management is enforced through single sign-on with role-based access control. Logging, monitoring, and vulnerability scanning provide evidence-based validation of the implemented controls.

---

## 2. Architecture Overview

The architecture enforces strong trust boundaries between external users, exposed services, and internal components. All external traffic enters through a single controlled entry point, ensuring that no internal service is directly reachable from the internet.

Traefik is deployed as the reverse proxy, managing all incoming requests and enforcing HTTPS encryption. It routes traffic only to authorised services and acts as the sole container with ports exposed to the host. All HTTP traffic is automatically redirected to HTTPS at the entrypoint level, ensuring no unencrypted communication is possible.

The system is divided into three Docker networks to enforce strict segmentation. The frontend network handles communication between Traefik, CrowdSec, and Keycloak. The backend network isolates internal services such as the protected application (Whoami), which is not reachable from the host or from Traefik directly without passing through the defined routing rules. A separate monitoring network isolates observability tools including Dozzle, Prometheus, and Grafana, ensuring that metrics and log data are not accessible from the frontend or backend networks.

Authentication and authorisation are handled centrally by Keycloak, which implements OpenID Connect and enforces role-based access control. Users must authenticate before accessing protected services, and access is granted or denied based on assigned roles. CrowdSec provides intrusion detection and prevention by analysing Traefik access logs and blocking malicious IP addresses via a bouncer middleware. UFW restricts host-level ingress to ports 80 and 443 only, and a Cloudflare Tunnel provides secure external access without exposing the server directly to the internet.

---

## 3. Architecture Diagrams

**Figure 1: System Context and Trust Boundaries**

```
+------------------------------------------------------+
|                 INTERNET (UNTRUSTED)                 |
+---------------------------+--------------------------+
                            |
                            v
+------------------------------------------------------+
|              CLOUDFLARE TUNNEL (OUTBOUND)            |
+---------------------------+--------------------------+
                            |
                            v
+======================================================+
|               TRUST BOUNDARY 1: VM HOST              |
|                                                      |
|  +------------------------------------------------+  |
|  |                UFW FIREWALL                    |  |
|  |            (Only ports 80 / 443)              |  |
|  +----------------------+-------------------------+  |
|                         |                            |
|                         v                            |
|                +-------------------+                 |
|                |     TRAEFIK       |                 |
|                |  (Frontend Proxy) |                 |
|                +---------+---------+                 |
|                          |                           |
|        +-----------------+------------------+       |
|        |                                    |       |
|        v                                    v       |
| +-------------------+            +----------------+ |
| |     KEYCLOAK      |            |   WHOAMI APP   | |
| | (Auth Provider)   |            | (Protected)    | |
| +---------+---------+            +----------------+ |
|           |                                       |
+===========|=======================================+
            |
            v
+======================================================+
|          TRUST BOUNDARY 3: MONITORING NET            |
|                                                      |
|   +-----------+   +--------------+   +------------+  |
|   |  DOZZLE   |   | PROMETHEUS   |   | GRAFANA    |  |
|   | (Logs)    |   | (Metrics)    |   | (Dashboards)| |
|   +-----------+   +--------------+   +------------+  |
|                                                      |
+======================================================+
```

**Figure 2: Container Topology and Network Segmentation (Frontend & Backend)**

```
+====================================================================+
|                         FRONTEND NETWORK                           |
|                                                                    |
|   +-----------+      +-----------+      +-----------+              |
|   |  TRAEFIK  | <--> | CROWDSEC  | <--> | BOUNCER   |              |
|   | (Ingress) |      | (Security)|      | (Plugin)  |              |
|   +-----+-----+      +-----+-----+      +-----+-----+              |
|         |                                  |                       |
+=========|==================================|=======================+
          |                                  |
          |                                  v
          |                         +-------------------+
          |                         |     KEYCLOAK      |
          |                         |  (IAM / Auth)     |
          |                         +---------+---------+
          |                                   |
          |                                   v
+=========|==========================================================+
|                         BACKEND NETWORK                            |
|                                                                    |
|                    +---------------------------+                   |
|                    |        WHOAMI APP        |                   |
|                    |     (Protected App)      |                   |
|                    +---------------------------+                   |
|                                                                    |
|   Keycloak <----------------------------------> Whoami            |
|   (Authentication / Token Validation)                              |
+====================================================================+
```

**Figure 3: Monitoring Network**

```
+====================================================================+
|                      MONITORING NETWORK (ISOLATED)                |
|                                                                    |
|   +-----------+      +--------------+      +------------+         |
|   |  DOZZLE   |      | PROMETHEUS   |      | GRAFANA    |         |
|   | (Logs)    |      | (Metrics)    |      | (Dashboards)|        |
|   +-----------+      +--------------+      +------------+         |
|                                                                    |
|   (Traefik metrics scraped into Prometheus)                        |
+====================================================================+

EXPOSURE MODEL:
- Public Internet → 80/443 ONLY → Traefik
- No direct access to Keycloak / Whoami / Monitoring
- IAM enforced via Keycloak between ingress and backend
- Monitoring network fully isolated from frontend/backend traffic
```

---

## 4. Security Controls Justification

### 4.1 Reverse Proxy and Secure Ingress

Traefik is implemented as the single entry point for all incoming traffic. No other container exposes ports to the host, meaning the entire attack surface is reduced to a single, hardened component. This directly enforces the Principle of Least Privilege, as only Traefik is permitted to receive external requests. Routing rules are defined per service using Docker labels, ensuring that new services are not accidentally exposed without explicit configuration. The `exposedByDefault: false` setting in `traefik.yml` ensures all containers are opt-in for exposure, preventing accidental service discovery.

### 4.2 HTTPS and TLS Enforcement

All external communication is secured using HTTPS with TLS 1.2 as the minimum version. HTTP traffic on port 80 is permanently redirected to HTTPS at the Traefik entrypoint level, making it impossible for clients to communicate over an unencrypted channel. A self-signed certificate is used in the lab environment, which would be replaced with a certificate from a trusted Certificate Authority such as Let's Encrypt in a production deployment. Strong cipher suites are enforced in the TLS configuration, excluding weak algorithms. Security headers including `Strict-Transport-Security`, `X-Content-Type-Options`, and `X-Frame-Options` are applied globally via a Traefik middleware, protecting against common web vulnerabilities such as clickjacking and MIME-type sniffing.

### 4.3 Network Segmentation

Three isolated Docker networks enforce strict segmentation between service tiers. The frontend network contains only Traefik, CrowdSec, and Keycloak. The backend network contains Keycloak and the protected application, ensuring the application cannot be reached without passing through Traefik and the authentication middleware. The monitoring network is entirely isolated, containing Dozzle, Prometheus, and Grafana. This segmentation limits lateral movement — if a frontend service were compromised, the attacker would not have direct network access to backend or monitoring services. This directly implements Zero Trust principles, where no implicit trust is granted based on network location.

### 4.4 Identity and Access Management

Keycloak provides centralised authentication using OpenID Connect with a dedicated `secureca` realm. A ForwardAuth middleware in Traefik intercepts all requests to the protected application and validates the user's session with Keycloak before allowing access. Two roles are defined — `app-admin` and `app-user` — demonstrating role-based access control. The Keycloak client is configured with PKCE (Proof Key for Code Exchange), which prevents authorisation code interception attacks. A strong password policy is enforced within the realm, requiring a minimum length of twelve characters with uppercase letters, digits, and special characters. Brute force protection is enabled, locking accounts after five failed login attempts.

### 4.5 Intrusion Detection and Prevention

CrowdSec analyses Traefik access logs in real time, detecting patterns associated with known attack behaviours such as web scanning, credential stuffing, and exploitation of known CVEs. When a threat is detected, the CrowdSec bouncer middleware blocks the offending IP address at the Traefik layer before the request reaches any backend service. The `crowdsecurity/traefik` and `crowdsecurity/http-cve` collections are enabled, providing coverage for common web-based attacks. This provides an active prevention layer that complements the passive controls already in place.

### 4.6 Logging and Monitoring

Dozzle provides real-time visibility into container logs through a web interface protected by basic authentication. Traefik is configured to write structured access logs and error logs to a persistent volume, which CrowdSec reads for threat detection. Prometheus scrapes metrics from Traefik at fifteen-second intervals, and Grafana provides a dashboard for visualising request rates, error rates, and latency. This observability stack supports incident detection and response, forming a critical layer in the Defence in Depth strategy. All monitoring services are isolated on a dedicated network, ensuring that observability tooling does not introduce additional attack surface.

### 4.7 Host-Level Security and External Access

UFW is configured to deny all incoming traffic by default, allowing only SSH (port 22), HTTP (port 80), and HTTPS (port 443). This ensures that no other services running on the VM are reachable from the network. A Cloudflare Tunnel provides secure external access by establishing an outbound connection from the VM to Cloudflare's edge network, eliminating the need to open additional inbound ports or expose the server's IP address directly. This significantly reduces the risk of direct attacks against the host.

---

## 5. Vulnerability Assessment

### 5.1 Image Scanning

Container image scanning was performed using Trivy against all images in the stack. The scan identified a number of HIGH and CRITICAL severity vulnerabilities in base images, primarily relating to outdated system packages. Where updated image versions were available, images were updated to their latest stable releases. For vulnerabilities without available fixes, the risk was assessed in the context of the lab environment and accepted where the affected component was not directly exposed to the internet.

In a production environment, a CI/CD pipeline would be configured to run image scans automatically on every build, blocking deployments that introduce new HIGH or CRITICAL vulnerabilities. Images would be rebuilt regularly to incorporate upstream security patches.

### 5.2 Web Application Scanning

An OWASP ZAP baseline scan was performed against the exposed web entrypoints (`https://app.local` and `https://auth.local`). The scan identified several informational and low-risk findings, including missing Content Security Policy headers on some endpoints. The `X-Frame-Options` and `X-Content-Type-Options` headers were already present due to the Traefik secure-headers middleware. Missing CSP headers were noted as an accepted risk in the lab context, as implementing a strict CSP for Keycloak requires careful tuning to avoid breaking the authentication UI.

### 5.3 Accepted Risks

| Risk | Lab Reason | Production Mitigation |
|------|-----------|----------------------|
| Self-signed TLS certificate | No domain available | Use Let's Encrypt or an internal CA |
| Keycloak dev-file database | Simplicity | Use PostgreSQL with HA replication |
| Traefik dashboard enabled | Demonstration purposes | Restrict to localhost or remove entirely |
| Single VM, no replication | Lab environment | Use container orchestration such as Kubernetes |
| Missing Content Security Policy | Keycloak UI compatibility | Implement and tune a strict CSP per service |

---

## 6. Conclusion

This project demonstrates the design and implementation of a secure private cloud hosting environment using containerisation technologies. By applying Zero Trust, Defence in Depth, and Least Privilege principles, the solution effectively reduces the attack surface and protects sensitive services through multiple independent layers of control.

The use of Traefik as the sole ingress point, combined with Docker network segmentation, ensures that internal services are never directly reachable from the internet. Keycloak provides centralised authentication and role-based access control, while CrowdSec adds an active intrusion prevention layer. Logging, monitoring, and vulnerability scanning provide the visibility and evidence needed to validate the security posture of the environment.

While limitations exist due to the scope of the lab environment — including the use of a self-signed certificate and a single-node deployment — the architecture provides a strong and reproducible foundation that can be extended for enterprise use. The accepted risks have been clearly identified alongside their production mitigations, demonstrating a critical awareness of the gap between lab and production environments.

---

## 7. References

Aqua Security (2024) *Trivy vulnerability scanner documentation*. Available at: https://aquasecurity.github.io/trivy/ (Accessed: 21 March 2025).

Cloudflare (2024) *Cloudflare Tunnel documentation*. Available at: https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/ (Accessed: 21 March 2025).

Docker Inc. (2024) *Docker Compose documentation*. Available at: https://docs.docker.com/compose/ (Accessed: 21 March 2025).

Keycloak (2024) *Keycloak server administration guide*. Available at: https://www.keycloak.org/docs/latest/server_admin/ (Accessed: 21 March 2025).

OWASP Foundation (2024) *OWASP ZAP user guide*. Available at: https://www.zaproxy.org/docs/ (Accessed: 21 March 2025).

Traefik Labs (2024) *Traefik proxy documentation*. Available at: https://doc.traefik.io/traefik/ (Accessed: 21 March 2025).

Ubuntu (2024) *UFW — uncomplicated firewall*. Available at: https://manpages.ubuntu.com/manpages/ufw.8.html (Accessed: 21 March 2025).

CrowdSec (2024) *CrowdSec documentation*. Available at: https://docs.crowdsec.net/ (Accessed: 21 March 2025).

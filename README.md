# 🔐 Web Application & Infrastructure VAPT — Methodology & Toolkit

![Type](https://img.shields.io/badge/Type-Web%20VAPT-blue?style=flat-square)
![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)
![Methodology](https://img.shields.io/badge/Methodology-OWASP%20|%20PTES-orange?style=flat-square)
![Tools](https://img.shields.io/badge/Tools-Nmap%20|%20Burp%20|%20Gobuster-red?style=flat-square)

> ⚠️ **Responsible Disclosure Notice:** All client details, domain names, IP addresses, and identifying information are fully anonymized per NDA obligations. No client data is present anywhere in this repository.

---

## 📋 About This Repository

This repository documents my structured approach to conducting professional Web Application and Infrastructure Penetration Tests, built from **real authorized VAPT engagements**.

It demonstrates:
- Systematic 5-phase pentest methodology
- Tool selection and command-level execution
- CVE research and version-vulnerability matching
- Professional CVSS v3.1 vulnerability documentation
- Responsible handling of sensitive engagement data

---

## 🏢 Engagement Summary (Anonymized)

| Field | Details |
|-------|---------|
| **Target Type** | Pharmaceutical company — web apps + infrastructure |
| **Scope** | 23 subdomains, 1 server IP, 4 web applications |
| **Method** | Black-box external penetration test |
| **Duration** | 3 days |
| **Total Findings** | 14 vulnerabilities |
| **Critical** | 4 |
| **High** | 6 |
| **Medium** | 4 |

---

## 🚨 Findings Summary (Anonymized)

| Ref | Finding | Severity | CVSS |
|-----|---------|----------|------|
| W-01 | Unauthenticated REST API endpoint in enterprise service desk software | 🔴 Critical | 9.8 |
| W-02 | Root-level server management panel exposed to internet | 🔴 Critical | 9.5 |
| W-03 | Hosting control panel exposed without network restriction | 🔴 Critical | 9.0 |
| W-04 | Production ERP/HRIS with database name enumeration via unauthenticated API | 🔴 Critical | 9.0 |
| W-05 | Internal LAN IP address leaked in application HTML response | 🟠 High | 7.5 |
| W-06 | User enumeration via differential response on password reset page | 🟠 High | 7.5 |
| W-07 | Sensitive medical documents accessible without authentication | 🟠 High | 7.5 |
| W-08 | Production server misconfiguration — default web server page exposed | 🟠 High | 7.0 |
| W-09 | Six expired SSL certificates across mail and FTP services | 🟠 High | 7.0 |
| W-10 | SSL certificate domain mismatch on primary HTTPS port | 🟠 High | 7.0 |
| W-11 | Server technology and version disclosed in HTTP response headers | 🟡 Medium | 5.3 |
| W-12 | Internal Active Directory domain controllers in public DNS records | 🟡 Medium | 5.3 |
| W-13 | DNSSEC not configured on primary domain | 🟡 Medium | 5.0 |
| W-14 | Third-party developer identity disclosed in application page source | 🟡 Medium | 4.3 |

---

## 📁 Repository Structure

```
web-vapt-methodology/
├── methodology/
│   ├── 01_passive_recon.md          # Phase 1 — Zero-noise recon
│   ├── 02_subdomain_enum.md         # Phase 2 — Subdomain & HTTP probing
│   ├── 03_port_scanning.md          # Phase 2 — Nmap strategy
│   ├── 04_vulnerability_analysis.md # Phase 3 — CVE matching & manual testing
│   └── 05_reporting.md              # Phase 5 — Professional reporting
├── scripts/
│   ├── recon_setup.sh               # Workspace creator
│   ├── subdomain_merge.sh           # Multi-tool subdomain merger
│   ├── alive_check.sh               # Bash HTTP prober (no httpx needed)
│   └── odoo_xmlrpc_auth.sh          # Generic Odoo XML-RPC auth tester
├── templates/
│   ├── recon_notes_template.md      # Engagement notes template
│   └── finding_template.md          # Single finding documentation template
├── checklists/
│   ├── web_app_checklist.md         # OWASP-aligned web app checklist
│   └── infrastructure_checklist.md  # Server/network checklist
└── .gitignore
```

---

## 🛠️ Tools Used

| Category | Tools |
|----------|-------|
| **Passive Recon** | subfinder, assetfinder, crt.sh, waybackurls, Shodan, Censys |
| **DNS** | dig, nslookup, dnsx |
| **Scanning** | Nmap 7.99, Gobuster 3.8 |
| **Web Proxy** | Burp Suite Professional |
| **Exploitation** | Metasploit Framework, curl, custom scripts |
| **Reporting** | CVSS v3.1, custom Word/PDF templates |

---

## 🎯 Key Skills Demonstrated

- Passive reconnaissance without alerting the target (zero packets)
- Subdomain enumeration using 3+ independent passive sources
- SSL certificate transparency log harvesting (crt.sh)
- Historical URL discovery via Wayback Machine (3,600+ URLs analyzed)
- Full TCP port scanning (-p-) and service version fingerprinting
- Non-standard port discovery (8069, 8080, 8081, 2083, 2086, 2096)
- Web content discovery and directory enumeration with Gobuster
- HTTP request interception and manipulation with Burp Suite
- CVE research and version-to-vulnerability matching
  - ManageEngine ServiceDesk Plus
  - Odoo ERP (Python)
  - OpenSSH username enumeration
  - Exim SMTP
- XML-RPC authentication testing against ERP systems
- User enumeration via behavioral/response analysis
- Internal IP and server version disclosure identification
- Professional VAPT report writing (CVSS v3.1 scoring)
- Responsible disclosure and NDA-compliant documentation

---

## 📊 Vulnerability Distribution

```
Critical ████████████████████  4 findings
High     ██████████████████████████████  6 findings
Medium   ████████████████  4 findings
Low      0 findings
```

---

## 📬 Connect With Me

- **LinkedIn:** https://www.linkedin.com/in/mdsakibislam/
- **Email:** mdsakibislam.infosec@gmail.com
- **HackTheBox:** Brewery

# Phase 3 — Port Scanning & Service Fingerprinting

> **Goal:** Discover every open port on the target IP and identify
> the exact service and version running on each.

---

## 3.1 Scanning Strategy

Never start with a full aggressive scan. Use a staged approach:

```
Stage 1: Fast scan (100 common ports) — 5 seconds
Stage 2: Full scan (all 65535 ports) — 5-10 minutes
Stage 3: Version + script scan (open ports only) — targeted
```

---

## 3.2 Nmap Commands

```bash
# Stage 1 — Fast scan (start here, immediate signal)
nmap -T4 -F TARGET_IP -oN nmap_fast.txt

# Stage 2 — Full port scan (run in background)
nmap -T4 -p- TARGET_IP -oN nmap_full.txt

# Stage 3 — Version and default scripts on discovered ports
# Replace with your actual open ports
nmap -sV -sC -p 21,22,25,53,80,443,587,2083,2086 \
  TARGET_IP -oN nmap_services.txt
```

**Nmap flag reference:**

| Flag | Meaning |
|------|---------|
| `-T4` | Aggressive timing (faster, slightly noisier) |
| `-F` | Fast scan — top 100 ports only |
| `-p-` | Scan all 65535 TCP ports |
| `-sV` | Service version detection |
| `-sC` | Default NSE scripts (safe category) |
| `-oN` | Save output to file |

---

## 3.3 What Each Open Port Means

### Email Services (Common in corporate environments)
| Port | Service | Risk |
|------|---------|------|
| 25 | SMTP | Test open relay: can you send email as anyone? |
| 110 | POP3 | Cleartext credentials possible, check cert expiry |
| 143 | IMAP | Same as POP3 |
| 465 | SMTPS | Check cert validity |
| 587 | SMTP Submission | Check open relay, Exim version CVEs |
| 993 | IMAPS | Check cert expiry |
| 995 | POP3S | Check cert expiry |

### Web Services
| Port | Service | Risk |
|------|---------|------|
| 80 | HTTP | Redirect to HTTPS? Content discovery |
| 443 | HTTPS | Check cert CN matches domain |
| 8069 | Odoo ERP | Database enumeration, default creds |
| 8080/8081 | Alt HTTP | Often forgotten internal apps |
| 8443 | Alt HTTPS | Same as above |

### Hosting Control Panels (High value targets)
| Port | Service | Risk |
|------|---------|------|
| 2083 | cPanel HTTPS | Full hosting panel — restrict by IP |
| 2086 | WHM HTTP | ROOT server management — critical |
| 2087 | WHM HTTPS | Same as 2086 |
| 2096 | Webmail HTTPS | Email access via browser |

### Remote Access
| Port | Service | Risk |
|------|---------|------|
| 21 | FTP | Test anonymous login |
| 22 | SSH | Check version (OpenSSH < 7.7 = user enum CVE) |
| 3389 | RDP | Brute force target, BlueKeep on old Windows |

---

## 3.4 Key Version Checks

### OpenSSH Username Enumeration
```bash
# Check version from banner
ssh -v TARGET_IP 2>&1 | grep "remote software"
# If OpenSSH 7.6 or below → CVE-2018-15473

# Metasploit module
msfconsole -q -x "
use auxiliary/scanner/ssh/ssh_enumusers;
set RHOSTS TARGET_IP;
set USER_FILE /usr/share/wordlists/metasploit/unix_users.txt;
set THREADS 5;
run; exit"
```

### FTP Anonymous Login
```bash
curl -v ftp://TARGET_IP/ --user "anonymous:test@test.com" 2>&1 | head -20
```

### SMTP Open Relay Test
```bash
telnet TARGET_IP 587
EHLO test.com
MAIL FROM: <test@test.com>
RCPT TO: <external@gmail.com>
# If accepted = open relay = critical finding
```

### SSL Certificate Issues
```bash
# Check cert details on any port
openssl s_client -connect TARGET_IP:443 2>/dev/null \
  | openssl x509 -noout -subject -dates -issuer

# Check expiry
echo | openssl s_client -connect TARGET_IP:443 2>/dev/null \
  | openssl x509 -noout -enddate
```

---

## 3.5 Documenting Port Scan Results

For each open port, record:
```
Port: [number]
State: open
Service: [name]
Version: [exact version]
Issues found:
  - Expired certificate (expired: DATE)
  - Version CVE: CVE-XXXX-XXXXX
  - Anonymous access: yes/no
  - Default credentials: tested/not tested
```

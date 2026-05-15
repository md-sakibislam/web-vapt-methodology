# Web Application VAPT Checklist

> Based on OWASP Testing Guide v4 and PTES methodology.
> Check each item as completed during the engagement.

---

## Phase 1 — Passive Reconnaissance
- [ ] WHOIS and registrar information collected
- [ ] DNS A, MX, NS, TXT, SOA records enumerated
- [ ] Zone transfer attempted on all nameservers
- [ ] Internal hostnames in NS/SOA records noted
- [ ] DNSSEC status checked
- [ ] SSL certificate transparency logs queried (crt.sh)
- [ ] Subdomain enumeration completed (3+ tools)
- [ ] Google dorking completed (login, admin, filetype)
- [ ] Wayback Machine historical URLs collected and filtered
- [ ] GitHub/Pastebin/code leak search completed
- [ ] Shodan/Censys infrastructure check completed

## Phase 2 — Scanning & Enumeration
- [ ] All subdomains HTTP probed (80, 443, 8069, 8080, 8081, 8443)
- [ ] Status codes categorized and prioritized
- [ ] Fast port scan completed (-F)
- [ ] Full port scan completed (-p-)
- [ ] Service version scan on all open ports (-sV -sC)
- [ ] Non-standard ports investigated
- [ ] Content discovery on all live hosts (gobuster)
- [ ] ASP.NET diagnostic endpoints checked (elmah.axd, trace.axd)
- [ ] Technology fingerprinting completed

## Authentication Testing
- [ ] Default credentials tested on all login panels
- [ ] Odoo database list endpoint checked (/web/database/list)
- [ ] Odoo XML-RPC endpoint tested
- [ ] Password reset page behavior analyzed
- [ ] User enumeration via response differences tested
- [ ] Account lockout policy tested
- [ ] Rate limiting on login endpoints tested
- [ ] Session token checked for entropy

## Authorization Testing
- [ ] IDOR on numeric IDs in URL parameters
- [ ] Direct file access without authentication tested
- [ ] API endpoints probed without authentication
- [ ] Admin endpoints tested with regular user session

## Information Disclosure
- [ ] HTTP response headers checked for version info
- [ ] Error pages checked for stack traces
- [ ] Page source checked for internal IPs
- [ ] Page source checked for developer comments
- [ ] SSL certificate CN vs domain mismatch checked
- [ ] SSL certificate expiry dates checked
- [ ] Server technology in response headers noted

## Infrastructure
- [ ] FTP anonymous login tested
- [ ] SSH version checked (< 7.7 = CVE-2018-15473)
- [ ] SMTP open relay tested
- [ ] cPanel/WHM access restricted check
- [ ] Management panel IP restriction verified
- [ ] Known CVEs matched to identified versions

# Phase 1 — Passive Reconnaissance

> **Goal:** Map the full attack surface without sending a single packet to the target.
> Everything in this phase uses public data only.

---

## Why Passive First?

- Avoids triggering IDS/WAF alerts before you understand the target
- Builds a complete picture before active scanning burns your IP
- Often finds forgotten assets that active scanning misses entirely
- Certificate logs and Wayback Machine reveal history that no scanner sees

---

## 1.1 WHOIS & Registrar Intelligence

```bash
# Who owns it, registrar, expiry, nameservers
whois TARGET.com

# What to extract:
# - Registrar (NameCheap, GoDaddy, etc.)
# - Creation date (old domains = legacy systems possible)
# - Nameservers — CRITICAL: internal DCs exposed here?
# - Admin email format = username pattern for later
```

**Red flags to note:**
- Nameservers pointing to internal hostnames (e.g. dc01.company.local) = AD environment exposed
- DNSSEC: unsigned = DNS spoofing possible
- Expiry within 90 days = domain hijacking risk

---

## 1.2 DNS Enumeration

```bash
# Full DNS record harvest
dig TARGET.com ANY +noall +answer

# Individual record types
dig TARGET.com A +short       # IP addresses
dig TARGET.com MX +short      # Mail provider (Office365? GSuite? Self-hosted?)
dig TARGET.com NS +short      # Nameservers
dig TARGET.com TXT +short     # SPF, DKIM, verification tokens — often leak stack info
dig TARGET.com SOA +short     # Admin email format
dig _dmarc.TARGET.com TXT +short  # Email security posture

# Zone transfer attempt (usually fails but always try)
# Get nameservers first, then attempt on each
for ns in $(dig TARGET.com NS +short); do
  echo "=== Trying zone transfer on $ns ==="
  dig axfr TARGET.com @$ns
done
```

**What to look for in TXT records:**
- `v=spf1` — reveals mail infrastructure
- `google-site-verification` — confirms Google Workspace
- `MS=ms...` — confirms Microsoft 365
- `atlassian-domain-verification` — confirms Jira/Confluence
- Any internal hostnames or IP ranges

---

## 1.3 SSL Certificate Transparency Mining

SSL certificates are logged publicly. Every subdomain the company ever got a cert for appears here — including forgotten ones.

```bash
# Pull all subdomains from cert logs
curl -s "https://crt.sh/?q=%25.TARGET.com&output=json" \
  | jq -r '.[].name_value' \
  | sed 's/\*\.//g' \
  | sort -u \
  | tee crt_subdomains.txt

echo "crt.sh found: $(wc -l < crt_subdomains.txt) subdomains"

# Also check manually at: https://crt.sh/?q=%.TARGET.com
```

**Why this is gold:**
- Companies forget to delete subdomains but certs stay in logs forever
- Wildcard certs (`*.TARGET.com`) reveal the company uses a CDN or broad hosting
- Dev/staging/internal subdomains frequently appear here

---

## 1.4 Passive Subdomain Enumeration

```bash
# subfinder — queries 50+ passive sources simultaneously
subfinder -d TARGET.com -all -silent -o subfinder.txt
echo "subfinder: $(wc -l < subfinder.txt) results"

# assetfinder — fast, uses Facebook CT, DNS databases
assetfinder --subs-only TARGET.com | tee assetfinder.txt
echo "assetfinder: $(wc -l < assetfinder.txt) results"

# Merge all three sources and deduplicate
cat subfinder.txt assetfinder.txt crt_subdomains.txt \
  | sort -u \
  | grep -F ".TARGET.com" \
  | tee all_subdomains.txt

echo "Total unique subdomains: $(wc -l < all_subdomains.txt)"
```

---

## 1.5 Google Dorking

Manual only — never automate Google searches (you'll get blocked).

```
# Login panels
site:TARGET.com inurl:login
site:TARGET.com inurl:admin
site:TARGET.com inurl:portal

# Sensitive file types
site:TARGET.com filetype:pdf
site:TARGET.com filetype:xls OR filetype:xlsx
site:TARGET.com filetype:env
site:TARGET.com filetype:sql
site:TARGET.com filetype:bak

# API and config
site:TARGET.com inurl:api
site:TARGET.com inurl:config
site:TARGET.com inurl:swagger

# External leak search
"TARGET.com" site:github.com
"TARGET.com" site:pastebin.com
"TARGET.com" site:trello.com
```

---

## 1.6 Wayback Machine — Historical URL Analysis

```bash
# Pull all historical URLs (can be thousands)
echo "TARGET.com" | waybackurls | tee wayback_raw.txt
echo "Total historical URLs: $(wc -l < wayback_raw.txt)"

# Filter for sensitive file types
cat wayback_raw.txt | grep -iE \
  "\.(php|env|sql|bak|config|xml|json|yml|log|old|backup|conf|ini)" \
  | sort -u | tee wayback_files.txt

# Filter for juicy endpoints
cat wayback_raw.txt | grep -iE \
  "(admin|login|upload|api|config|debug|test|dev|staging|shell|backup)" \
  | sort -u | tee wayback_endpoints.txt

# Filter for non-standard ports
cat wayback_raw.txt | grep -oP ':\d{4,5}/' | sort | uniq -c | sort -rn

echo "Interesting files: $(wc -l < wayback_files.txt)"
echo "Interesting endpoints: $(wc -l < wayback_endpoints.txt)"
```

**What to look for:**
- Upload scripts (`up.php`, `uploader.php`) = old file upload vulnerabilities
- Double extension files (`shell.php.jpg`) = old upload bypass artifacts
- Admin panels indexed before they were taken down
- Old API endpoints that may still work
- Non-standard ports revealing hidden services

---

## 1.7 GitHub & Code Leak Search

Manual searches on:
- `https://github.com/search?q=TARGET.com`
- `https://github.com/search?q=TARGET+password`
- `https://github.com/search?q=TARGET+api_key`
- `https://grep.app/search?q=TARGET.com`
- `https://searchcode.com/?q=TARGET.com`

**What to look for:**
- Hardcoded credentials in old commits
- API keys and tokens
- Internal hostnames and IP addresses
- Database connection strings
- AWS/cloud credentials

---

## 1.8 Shodan / Censys Infrastructure Recon

```bash
# Get target IP first
dig +short TARGET.com

# Shodan CLI (requires free API key)
shodan init YOUR_API_KEY
shodan host TARGET_IP

# Manual browser check:
# https://www.shodan.io/host/TARGET_IP
# https://search.censys.io/hosts/TARGET_IP
```

**What Shodan reveals:**
- Open ports beyond 80/443 (cPanel, WHM, databases)
- Software versions with known CVEs
- Expired SSL certificates
- Server banners
- Previously seen configurations

---

## 1.9 What to Document After Phase 1

```markdown
## Recon Findings

**IP Address:** x.x.x.x
**Nameservers:** [Note any internal DC exposure]
**Hosting:** [Provider identified]
**Mail Provider:** [Office365 / GSuite / Self-hosted]
**DNSSEC:** Configured / NOT configured
**Total Subdomains:** XX
**Interesting Dork Hits:** [List]
**GitHub Leaks:** Yes / No
**Wayback Total URLs:** XXXX
**Interesting Historical Files:** [List]
**Shodan Open Ports:** [List]
```

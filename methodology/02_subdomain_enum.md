# Phase 2 — Subdomain Enumeration & HTTP Probing

> **Goal:** Determine which discovered subdomains are alive, what they serve,
> and which ports are running non-standard services.

---

## 2.1 HTTP Probing All Subdomains

After merging your subdomain list, probe all of them across multiple ports.

```bash
# Option A — ProjectDiscovery httpx (recommended)
cat all_subdomains.txt | ~/go/bin/httpx \
  -status-code \
  -title \
  -tech-detect \
  -ports 80,443,8069,8080,8081,8443 \
  -threads 50 \
  -timeout 10 \
  -o httpx_results.txt

# Option B — Bash fallback (no extra tools needed)
while read domain; do
  for port in 80 443 8069 8080 8081; do
    proto="http"
    [ "$port" = "443" ] && proto="https"
    url="${proto}://${domain}:${port}"
    code=$(curl -sk -o /dev/null -w "%{http_code}" --max-time 5 "$url" 2>/dev/null)
    if [ "$code" != "000" ] && [ -n "$code" ]; then
      title=$(curl -s --max-time 5 "$url" 2>/dev/null \
        | grep -oP '(?<=<title>)[^<]+' | head -1)
      echo "$code | $url | $title"
    fi
  done
done < all_subdomains.txt | tee alive_hosts.txt
```

**Why probe non-standard ports?**

Many internal services run on non-standard ports and are forgotten:
- `8069` → Odoo ERP (common in pharmaceutical/manufacturing companies)
- `8080/8081` → Secondary web apps, CRM systems, Jenkins
- `8443` → Alternative HTTPS
- `2083/2086/2096` → cPanel / WHM / Webmail
- `9200` → Elasticsearch (often unauthenticated)
- `27017` → MongoDB (often unauthenticated)

---

## 2.2 Prioritizing What You Find

Not all alive hosts are equal. Rank them immediately:

### 🔴 Investigate First
| Pattern | Why |
|---------|-----|
| `admin.*`, `cpanel.*`, `whm.*` | Server management — highest value |
| `dev.*`, `staging.*`, `hplbw4dev.*` | Weaker auth, debug mode often ON |
| `hris.*`, `hr.*`, `erp.*` | Employee/payroll data |
| `api.*` | Broad attack surface, IDOR risk |
| Any `502 Bad Gateway` | Backend app exists but broken — dig deeper |
| Any `IIS Windows Server` bare response | Internal app, misconfigured |

### 🟠 Investigate Second
| Pattern | Why |
|---------|-----|
| `mail.*`, `webmail.*` | Credential stuffing target |
| `cloud.*`, `files.*` | File storage — data exposure risk |
| `servicedesk.*`, `helpdesk.*` | Often has known CVEs (ManageEngine, GLPI) |
| `bi.*`, `analytics.*` | Business intelligence — financial data |

### 🟡 Low Priority
| Pattern | Why |
|---------|-----|
| `www.*`, `web.*` | Usually public-facing, hardened |
| `autodiscover.*`, `cpcalendars.*` | Protocol endpoints, not apps |

---

## 2.3 Status Code Interpretation

| Code | Meaning | Action |
|------|---------|--------|
| `200` | Live and accessible | Investigate immediately |
| `301/302` | Redirect | Follow redirect, note destination |
| `401` | Authentication required | Note endpoint, test default creds later |
| `403` | Forbidden | Try path traversal, different HTTP methods |
| `500` | Server error | May expose stack traces in response body |
| `502` | Bad gateway | Backend server exists — deeper investigation |
| `000` | Unreachable / filtered | Skip |

---

## 2.4 Content Discovery on Alive Hosts

```bash
# Run gobuster on each interesting host
gobuster dir \
  -u https://TARGET_HOST \
  -w /usr/share/wordlists/dirb/common.txt \
  -x php,asp,aspx,html,txt,config,json \
  -t 20 \
  -k \
  -o gobuster_TARGET.txt

# For ASP.NET applications specifically
gobuster dir \
  -u https://TARGET_HOST \
  -w /usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt \
  -x aspx,asp,config,axd,asmx,json,txt \
  -k -t 20 \
  -o gobuster_aspnet_TARGET.txt
```

**ASP.NET specific paths to always check manually:**
```bash
for path in "elmah.axd" "trace.axd" "web.config" \
            "App_Data" "swagger/index.html" \
            "api/swagger" "elmah.axd?limit=50"; do
  code=$(curl -sk -o /dev/null -w "%{http_code}" "https://HOST/$path")
  echo "$code | $path"
done
```

> `elmah.axd` = ASP.NET error log viewer. If it returns 200 without auth,
> it exposes full error logs including SQL queries, stack traces, and sometimes credentials.

---

## 2.5 Technology Fingerprinting

When you find a live application, identify the technology:

```bash
# Check HTTP headers for server info
curl -skI https://TARGET_HOST | grep -iE "server|x-powered|technology"

# Check page source for framework clues
curl -sk https://TARGET_HOST | grep -iE "generator|framework|powered|version"

# whatweb (if available)
whatweb https://TARGET_HOST
```

**Technology → Attack path mapping:**
| Technology | Version Risk | Common Vulns |
|-----------|-------------|-------------|
| Odoo | Check version via `/web/webclient/version_info` | CVE-2021-44476 (v13), auth bypass |
| ManageEngine | Check page JS for version string | CVE-2021-44077, CVE-2022-47966 |
| WordPress | `/wp-login.php`, `readme.html` | Plugin CVEs, brute force |
| cPanel | Port 2083/2086 | Version-specific CVEs |
| OpenSSH < 7.7 | Banner grab | CVE-2018-15473 username enum |
| Exim < 4.92 | SMTP banner | CVE-2019-10149 RCE |

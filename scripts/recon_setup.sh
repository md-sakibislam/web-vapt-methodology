#!/bin/bash
# ─────────────────────────────────────────────────────────────
# recon_setup.sh — Creates organized VAPT workspace
# Usage: bash recon_setup.sh example.com
# ─────────────────────────────────────────────────────────────

TARGET=${1:-"target.com"}
SHORTNAME=${TARGET%%.*}
BASE=~/vapt/$SHORTNAME

echo "[*] Creating workspace for: $TARGET"

mkdir -p "$BASE"/{recon,scans,exploitation,loot,reports}

cat > "$BASE/recon/notes.md" << EOF
# VAPT Engagement — $TARGET
**Date Started:** $(date +%Y-%m-%d)
**Tester:** [Your Name]
**Phase:** 1 — Passive Reconnaissance

---

## Target Info
- Domain: $TARGET
- IP Address:
- Registrar:
- Hosting Provider:

## DNS Records
- Nameservers:
- MX Records:
- TXT Records:

## Subdomains Found
- Total:
- Interesting:

## Notes

EOF

echo "[+] Workspace created: $BASE"
echo "[+] Structure:"
find "$BASE" -type d | sed "s|$BASE||" | sort
echo ""
echo "[+] Start your recon:"
echo "    whois $TARGET"
echo "    dig $TARGET ANY +noall +answer"

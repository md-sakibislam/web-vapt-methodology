#!/bin/bash
# ─────────────────────────────────────────────────────────────
# subdomain_merge.sh — Passive subdomain enumeration from
# multiple sources merged and deduplicated
# Usage: bash subdomain_merge.sh example.com
# ─────────────────────────────────────────────────────────────

DOMAIN=${1:-"example.com"}
OUTFILE="${DOMAIN}_all_subdomains.txt"

echo "[*] Passive subdomain enumeration: $DOMAIN"
echo "────────────────────────────────────────────"

# subfinder
if command -v subfinder &>/dev/null; then
  echo "[*] Running subfinder..."
  subfinder -d "$DOMAIN" -all -silent -o /tmp/sf_$$.txt 2>/dev/null
  echo "[+] subfinder: $(wc -l < /tmp/sf_$$.txt 2>/dev/null || echo 0) results"
else
  echo "[!] subfinder not found — skipping"
  touch /tmp/sf_$$.txt
fi

# assetfinder
if command -v assetfinder &>/dev/null; then
  echo "[*] Running assetfinder..."
  assetfinder --subs-only "$DOMAIN" > /tmp/af_$$.txt 2>/dev/null
  echo "[+] assetfinder: $(wc -l < /tmp/af_$$.txt) results"
else
  echo "[!] assetfinder not found — skipping"
  touch /tmp/af_$$.txt
fi

# crt.sh
echo "[*] Querying crt.sh..."
curl -s "https://crt.sh/?q=%25.${DOMAIN}&output=json" \
  | jq -r '.[].name_value' 2>/dev/null \
  | sed 's/\*\.//g' \
  | sort -u > /tmp/crt_$$.txt
echo "[+] crt.sh: $(wc -l < /tmp/crt_$$.txt) results"

# Merge and deduplicate
echo "[*] Merging and deduplicating..."
cat /tmp/sf_$$.txt /tmp/af_$$.txt /tmp/crt_$$.txt 2>/dev/null \
  | sort -u \
  | grep -F ".${DOMAIN}" \
  | grep -v "^$" \
  > "$OUTFILE"

# Cleanup temp files
rm -f /tmp/sf_$$.txt /tmp/af_$$.txt /tmp/crt_$$.txt

echo "────────────────────────────────────────────"
echo "[+] Total unique subdomains: $(wc -l < $OUTFILE)"
echo "[+] Saved to: $OUTFILE"

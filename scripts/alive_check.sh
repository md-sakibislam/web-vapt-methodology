#!/bin/bash
# ─────────────────────────────────────────────────────────────
# alive_check.sh — HTTP probe subdomains across multiple ports
# No httpx required — pure bash + curl
# Usage: bash alive_check.sh subdomains.txt
# ─────────────────────────────────────────────────────────────

INPUT=${1:-"subdomains.txt"}
OUTPUT="alive_hosts.txt"
PORTS=(80 443 8069 8080 8081 8443)
TIMEOUT=5

if [ ! -f "$INPUT" ]; then
  echo "[!] File not found: $INPUT"
  echo "    Usage: bash alive_check.sh subdomains.txt"
  exit 1
fi

TOTAL=$(wc -l < "$INPUT")
echo "[*] Probing $TOTAL subdomains across ${#PORTS[@]} ports..."
echo "[*] Output: $OUTPUT"
echo "────────────────────────────────────────────────────────"

> "$OUTPUT"
COUNT=0

while read domain; do
  [ -z "$domain" ] && continue
  COUNT=$((COUNT + 1))
  echo -ne "\r[*] Progress: $COUNT/$TOTAL"

  for port in "${PORTS[@]}"; do
    proto="http"
    [ "$port" = "443" ] || [ "$port" = "8443" ] && proto="https"
    url="${proto}://${domain}:${port}"

    code=$(curl -sk -o /dev/null -w "%{http_code}" \
      --max-time "$TIMEOUT" "$url" 2>/dev/null)

    if [ -n "$code" ] && [ "$code" != "000" ]; then
      title=$(curl -sk --max-time "$TIMEOUT" "$url" 2>/dev/null \
        | grep -oP '(?<=<title>)[^<]+' | head -1 | tr -d '\n')
      echo "$code | $url | $title" | tee -a "$OUTPUT"
    fi
  done
done < "$INPUT"

echo ""
echo "────────────────────────────────────────────────────────"
echo "[+] Alive hosts found: $(wc -l < $OUTPUT)"
echo "[+] Results saved to: $OUTPUT"

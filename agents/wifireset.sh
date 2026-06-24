#!/bin/bash
# wifireset — WiFi'i kapat-ac + EN GUCLU BILINEN aga otomatik baglan.
# Her WiFi-tool'undan sonra cagrilir (kanal kilidini temizler, baglantiyi garanti eder).
IFACE="en0"
APPDIR="$(cd "$(dirname "$0")" && pwd)"
linkup(){ [ -n "$(ipconfig getifaddr "$IFACE" 2>/dev/null)" ] && ifconfig "$IFACE" 2>/dev/null | grep -q "status: active"; }

echo ">> [WiFi] kart sifirlaniyor (kapat-ac)..."
sudo -n pkill -f "tcpdump -I" 2>/dev/null
networksetup -setairportpower "$IFACE" off 2>/dev/null; sleep 2
networksetup -setairportpower "$IFACE" on  2>/dev/null; sleep 2

# en guclu BILINEN ag (tercih edilenler ∩ menzilde, sinyale gore)
prefs=$(networksetup -listpreferredwirelessnetworks "$IFACE" 2>/dev/null | sed '1d;s/^[[:space:]]*//')
SC=/tmp/_wr_scan.tsv; BEST=""
for k in 1 2; do
  rm -f "$SC"; open -W "$APPDIR/HACKNETWifi.app" --args "$SC" >/dev/null 2>&1
  [ -s "$SC" ] && BEST=$(awk -F'\t' 'NR==FNR{p[$0]=1;next}($1 in p){print $4"\t"$1}' \
      <(printf '%s\n' "$prefs") "$SC" | sort -rn | awk -F'\t' '!s[$2]++{print $2}' | head -1)
  [ -n "$BEST" ] && break; sleep 2
done
[ -z "$BEST" ] && BEST=$(printf '%s\n' "$prefs" | head -1)   # menzil okunamadiysa en tercihli
echo ">> [WiFi] en guclu bilinen aga baglaniliyor: ${BEST:-?}"

for i in 1 2 3 4 5 6; do
  if linkup; then echo ">> [WiFi] BAGLANDI: ${BEST} (IP $(ipconfig getifaddr "$IFACE"))"; exit 0; fi
  [ -n "$BEST" ] && networksetup -setairportnetwork "$IFACE" "$BEST" >/dev/null 2>&1
  sleep 2
done
echo ">> [WiFi] UYARI: otomatik baglanilamadi, Wi-Fi menusunden sec."

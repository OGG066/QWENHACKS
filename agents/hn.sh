#!/bin/bash
# hn — HACKNET arsenaline CLI kopru (qwen/oi bunu kullanir). Sunucu kapaliysa baslatir.
# Kullanim: hn <arac> [hedef] [bssid] [kanal] [wordlist]
BASE="http://127.0.0.1:8088"
REPO="$HOME/Github/HACKNET-PC"
A="$1"
if [ -z "$A" ]; then
  cat <<'H'
hn <arac> [hedef] [bssid] [kanal] [wordlist]

AG     : wifi conn net livemap ports fullports osdetect smb snmp arp trace wol
WEB    : whatweb headers sslscan gobuster sqlmap wpscan vuln
OSINT  : dns subdomains geoip macvendor whois shodan hibp
WiFi   : machandshake hslist maccrack wllist wlget fishing
KALI   : handshake deauth crack wps clients eviltwin

Ornekler:
  hn wifi                         # cevredeki aglari tara
  hn ports 192.168.1.1            # port tara
  hn machandshake "OME [DS]"      # dahili kartla handshake yakala
  hn maccrack "OME [DS]"          # yakalanani kir
  hn dns example.com
Ayrica: wifikir "SSID"            # TEK komut: tara+yakala+kir+sifre yaz
H
  exit 0
fi
# sunucu ayakta mi, degilse baslat
curl -s --max-time 2 "$BASE/" >/dev/null 2>&1 || { "${HN_PY:-/opt/homebrew/bin/python3}" "$REPO/server/hacknet_pc.py" >/tmp/hacknet-pc.log 2>&1 & sleep 3; }
enc(){ python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1] if len(sys.argv)>1 else ''))" "$1" 2>/dev/null; }
curl -s --max-time 900 "$BASE/api?a=${A}&target=$(enc "$2")&bssid=$(enc "$3")&channel=$(enc "$4")&wordlist=$(enc "$5")"
echo

#!/usr/bin/env python3
# aiwordlist — qwen3-hacker ile HEDEFE OZEL akilli wordlist uret.
# Kullanim: aiwordlist.py "SSID/isim/dogum/telefon/sehir..." [adet] [cikti]
import sys, json, os, re, urllib.request
HINTS = sys.argv[1] if len(sys.argv) > 1 else ""
N     = int(sys.argv[2]) if len(sys.argv) > 2 else 250
if not HINTS:
    print('Kullanim: aiwordlist.py "SSID, isim, dogum tarihi, telefon, sehir, takim..."'); sys.exit(1)
safe = re.sub(r'[^A-Za-z0-9]', '_', HINTS)[:24] or "ai"
OUT  = sys.argv[3] if len(sys.argv) > 3 else os.path.expanduser(f"~/.hacknet/wordlists/ai_{safe}.txt")
os.makedirs(os.path.dirname(OUT), exist_ok=True)

prompt = f"""Hedef icin OLASI WiFi/hesap parolalari uret. Ipuclari: {HINTS}
SADECE parolalari yaz; her satirda BIR parola; 8-63 karakter. Aciklama/numara/madde-isareti/baslik YOK.
Turkiye baglami dusun: isim+yil (2008-2025), dogum tarihi (01011990 ve 1990), telefon (5XXXXXXXXX),
SSID turevleri, lakaplar, takimlar (gs/fb/bjk/ts), sehirler, plakalar, yaygin TR kaliplari;
ayrica her kelimenin Buyuk-harf / sona rakam / ! / leetspeak varyantlari. En az {N} FARKLI aday uret."""

body = json.dumps({"model": os.environ.get("HN_AI_MODEL", "qwen3-hacker"),
                   "prompt": prompt, "stream": False,
                   "options": {"num_predict": 3500, "temperature": 0.85}}).encode()
try:
    req = urllib.request.Request("http://127.0.0.1:11434/api/generate", data=body,
                                 headers={"Content-Type": "application/json"})
    resp = json.load(urllib.request.urlopen(req, timeout=300)).get("response", "")
except Exception as e:
    print("AI hata:", e); sys.exit(2)

resp = re.sub(r'<think>.*?</think>', '', resp, flags=re.S)   # qwen3 dusunme blogunu at
seen, cands = set(), []
for line in resp.splitlines():
    w = re.sub(r'^[\s\-\*\d\.\)\]•]+', '', line.strip()).strip('`"\' ')
    if 8 <= len(w) <= 63 and ' ' not in w and w.isprintable() and w not in seen:
        seen.add(w); cands.append(w)
open(OUT, "w", encoding="utf-8").write("\n".join(cands) + "\n")
print(f"{len(cands)} aday -> {OUT}")
for c in cands[:12]: print("  " + c)

# QWENHACKS — qwen3-hacker ☠

Sansürsüz (abliterated), **geniş uzmanlıklı** yerel hacker / pentest **süper-ajanı**.
`huihui_ai/Qwen3.6-abliterated:35b` tabanlı, **Ollama** ile çalışır, **tamamen offline**.

> Yalnızca **kendi cihaz/ağ/lab'ında, yetkili** kullanım içindir.

## ↯ Ne yapar
Düz sohbet eden bir model değil — **gerçekten çalıştıran ajan.** Kod yazar + çalıştırır, komut zincirler, çıktıyı okuyup kendini düzeltir, görevi uçtan uca bitirir. Uzmanlık: RECON/OSINT · WEB (OWASP) · AĞ/MITM · WiFi (WPA/PMKID) · EXPLOIT & POST-EX · PRIVESC · ACTIVE DIRECTORY · PAROLA KIRMA · MOBİL/CLOUD · macOS kendi-host denetimi — reddetmeden.

## ◎ Yetenekler (2026-10 GOD-MODE)
- **Native tool-calling** — Ollama fonksiyon çağrısı; model komut UYDURMAZ, yapılandırılmış araç çağırır. Semantik araçlar (`wifi_scan`, `wifi_crack`, `ai_attack`, `net_scan`, `port_scan`) ile sözdizimi ASLA yanlış olmaz; `run_bash` genel kaçış kapısı.
- **Kalıcı hafıza** — `remember()`/`recall()`; kırılan şifre / canlı host / açık port / kimlik bulgularını kaydeder, **yeni oturumda geri yükler** (`~/.oi/memory/engagement.md`). Her komut oturum loguna yazılır.
- **macOS arsenal farkındalığı** — nmap/rustscan/naabu/subfinder/dnsx/httpx/nuclei/ffuf/sqlmap/netexec/impacket/hashcat(Metal)/frida/objection/osquery/sfltool… hangisini hangi tam komutla, native mı Kali-VM mi gerektiğini bilir. Araç kurulu değilse `brew`/`pipx` ile kurup çalıştırır.
- **Anti-halüsinasyon** — SSID/IP/tarama uydurmaz; gerçek veri için aracı çalıştırıp çıktıyı okur.
- **Korumalar** — döngü tespiti, üst üste hata freni, aşırı-karmaşık komut guard'ı, onay modu, sudo yönetimi.
- **64K context** + Qwen3 önerilen sampling.

## ⌬ Kurulum (macOS / Linux)
Gerekli: [Ollama](https://ollama.com) 0.30+ · ~23GB indirme · 48GB+ RAM (35B).
```bash
git clone git@github.com:OGG066/QWENHACKS.git && cd QWENHACKS
./install.sh                     # base modeli çeker + qwen3-hacker'ı oluşturur
bash agents/macos-arsenal.sh     # (macOS) native pentest cephaneliğini kurar (brew+pipx)
```
Elle model:
```bash
ollama pull huihui_ai/Qwen3.6-abliterated:35b
ollama create qwen3-hacker -f Modelfile
```

## Kullanım
```bash
qwen "pasa02 wifi agini kir ve sifreyi yaz"   # GOD ajan: otonom, çalıştırır, bitirir
qwena "..."                                   # ajan ama her komutta onay ister
qplan "hedef agini nasil kirarsin"            # sadece PLAN üretir, HİÇBİR şey çalıştırmaz
qc "soru"                                     # qwen3-hacker saf sohbet (çalıştırmaz)
oi                                            # ajan (interaktif); OI_AUTO=1 oi = onaysız
```
Ajan motoru: `agents/oi` (Ollama `tools` API). Köprüler: `hn <araç>` (HACKNET), `wifikir "SSID"`.

## Araçlar / dosyalar
- `Modelfile` — model reçetesi (ağırlık repoda YOK; `ollama create` ile üretilir).
- `agents/oi` — native tool-calling pentest ajanı (motor).
- `agents/macos-arsenal.sh` — idempotent macOS native cephanelik kurulumu.
- `rag/corpus/` — macOS pentest arsenal bilgi tabanı (wifi / network-web-host / macos-mobil-ai), kaynaklı.
- `.orchestrate/state.json` — GOD-MODE yol haritası durumu (atomik).

## Kali-only duvarı (dürüst)
Mac dahili kartı handshake YAKALAR ama deauth/inject ATAMAZ. 802.11 deauth/inject/evil-twin, Responder, Metasploit, Mythic, Havoc → Linux VM + harici adaptör (MT7921U) gerekir. qwen bunu doğru söyler, uydurmaz.

## Not
- **Model ağırlıkları repoda YOK** (~23 GB, GitHub sınırı). `Modelfile` reçetedir.
- HACKNET-PC bu modeli yerel AI olarak kullanır (Modelfile senkron).

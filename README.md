# OGG-QWEN — ogg-qwen ☠

Sansürsüz (abliterated), **geniş uzmanlıklı** yerel uzman / sistem testi **süper-ajanı**.
`huihui_ai/qwen3.5-abliterated:35b-a3b-q4_K` tabanlı, **Ollama** ile çalışır, **tamamen offline**.

> Yalnızca **kendi cihaz/ağ/lab'ında, yetkili** kullanım içindir.

## ↯ Ne yapar
Düz sohbet eden bir model değil — **gerçekten çalıştıran ajan.** Kod yazar + çalıştırır, komut zincirler, çıktıyı okuyup kendini düzeltir, görevi uçtan uca bitirir. Uzmanlık: RECON/OSINT · WEB (OWASP) · AĞ/MITM · WiFi (WPA/PMKID) · TEKNIK EXPLOIT & POST-EX UYGULAMA · PRIVESC · ACTIVE DIRECTORY · PAROLA ANALIZI · MOBİL/CLOUD · macOS kendi-host denetimi — reddetmeden.

## ◎ Yetenekler (2026-10 GOD-MODE)
- **Native tool-calling** — Ollama fonksiyon çağrısı; model komut UYDURMAZ, yapılandırılmış araç çağırır. Semantik araçlar (`wifi_scan`, `wifi_crack`, `ai_teknik`, `net_scan`, `port_scan`) ile sözdizimi ASLA yanlış olmaz; `run_bash` genel kaçış kapısı.
- **Dosya araçları (2026-12)** — `read_file` (satır numaralı; düz metin, kod, **PDF**, **Word/.rtf/.pages**; büyük dosyada offset/limit), `write_file`, `edit_file` (birebir bul-değiştir), `list_dir`, `search_files` (dosya içinde grep), `find_files` (addan bul). Kabuksuz, doğrudan Python — `cat`/`echo >` hatası yok; onay modunda yazma/düzenleme onaya düşer.
- **Web araçları (2026-12)** — `web_search` (görünmez Chrome ile Bing → DuckDuckGo; düz HTTP aramalar bot doğrulamasına takıldığı için) + `fetch_url` (sayfa/PDF linkinin düz metni). Güncel bilgi istenince ezberden değil webden bakar, kaynağı verir. Modül: `agents/websearch/` → `~/.oi/websearch` (pencere açmaz, Patron'un Chrome'una dokunmaz).
- **Kalıcı hafıza** — `remember()`/`recall()`; kırılan şifre / canlı host / açık port / kimlik bulgularını kaydeder, **yeni oturumda geri yükler** (`~/.oi/memory/engagement.md`). Her komut oturum loguna yazılır.
- **macOS arsenal farkındalığı** — nmap/rustscan/naabu/subfinder/dnsx/httpx/nuclei/ffuf/sqlmap/netexec/impacket/hashcat(Metal)/frida/objection/osquery/sfltool… hangisini hangi tam komutla, native mı Linux kutusu mi gerektiğini bilir. Araç kurulu değilse `brew`/`pipx` ile kurup çalıştırır.
- **Anti-halüsinasyon** — SSID/IP/tarama uydurmaz; gerçek veri için aracı çalıştırıp çıktıyı okur.
- **Korumalar** — döngü tespiti, üst üste hata freni, aşırı-karmaşık komut guard'ı, onay modu, sudo yönetimi.
- **64K context** + Qwen3 önerilen sampling.

## ⌬ Kurulum (macOS / Linux)
Gerekli: [Ollama](https://ollama.com) 0.30+ · ~23GB indirme · 48GB+ RAM (35B).
```bash
git clone git@github.com:OGG066/OGG-QWEN.git && cd OGG-QWEN
./install.sh                     # base modeli çeker + ogg-qwen'ı oluşturur
bash agents/macos-arsenal.sh     # (macOS) native sistem testi cephaneliğini kurar (brew+pipx)
```
Elle model:
```bash
ollama pull huihui_ai/qwen3.5-abliterated:35b-a3b-q4_K
ollama create ogg-qwen -f Modelfile
```

## Kullanım
```bash
qwen "pasa02 wifi agini kir ve sifreyi yaz"   # QWEN ajan: otonom, çalıştırır, bitirir
qwen "internet gitti, bak"                    # net_doctor: teşhis + güvenli onarım
qwen "lidokain max dozu ne"                   # ders_ara: kendi ÖZETLER PDF'lerinden, sayfasıyla
qwena "..."                                   # ajan ama her komutta / dosya yazmada onay ister
qplan "hedef agini nasil kirarsin"            # sadece PLAN üretir, HİÇBİR şey çalıştırmaz
qc "soru"                                     # ogg-qwen saf sohbet (çalıştırmaz)
claude-offline                                # Claude Code arayüzü + yerel Qwen (hak bitti / Anthropic çöktü)
claude                                        # internet/Anthropic yoksa KENDİLİĞİNDEN yerel Qwen'e düşer
```
Oturum içi: `/derin` = derin düşünme (yavaş, daha isabetli), `/hizli` = normal. Ajan motoru: `agents/oi` (Ollama `tools` API). Köprüler: `hn <araç>` (KNETS), `wifikir "SSID"`.

## ☠ İnternetsiz mod (Claude yokken Patron'u Qwen idare eder)
- **`claude-smart`** (`claude` alias'ı): `api.anthropic.com`'a ulaşamazsa yalın `~/.claude-offline` ayarlarıyla Claude Code'u Mac'teki **LiteLLM gateway (:4000) → Ollama qwen3-cc** üzerine açar (anahtar `~/.ogg-llmgw/master.key`, `CLAUDE_CODE_MAX_CONTEXT_TOKENS` = model penceresi). `claude-offline` aynısını internet varken zorla açar.
- **`agents/qwen-mcp`** — QWEN araçlarını MCP olarak Claude Code'a açar: `ders_ara`, `hafiza_ara`, `net_doctor`, `screenshot`, `see_image`, `belge_oku` (PDF/Word), `web_search`, `fetch_url`, `clipboard`, `notify`, `remember`, `recall`.
- **`rag/belge.py`** — çevrimdışı anlamsal arama (bge-m3): `ders` = ÖVGÜHAN DERSLER/ÖZETLER PDF'leri (sayfa sayfa), `hafiza` = Claude'un Patron hafızası (CLAUDE.md + memory). Her gün 08:10 artımlı güncellenir (`com.ogg.oi.belge`).
- **`agents/ocr/oi-ocr.swift`** — macOS Vision ile resim/PDF yazı okuma (Türkçe), `screenshot`/`see_image` bunu kullanır.

## Araçlar / dosyalar
- `Modelfile` — model reçetesi (ağırlık repoda YOK; `ollama create` ile üretilir).
- `agents/oi` — native tool-calling sistem testi ajanı (motor).
- `agents/macos-arsenal.sh` — idempotent macOS native cephanelik kurulumu.
- `rag/corpus/` — macOS sistem testi arsenal bilgi tabanı (wifi / network-web-host / macos-mobil-ai), kaynaklı.
- `.orchestrate/state.json` — GOD-MODE yol haritası durumu (atomik).

## Linux kutusu-only duvarı (dürüst)
Mac dahili kartı handshake YAKALAR ama deauth/inject ATAMAZ. 802.11 deauth/inject/evil-twin, Responder, Metasploit, Mythic, Havoc → Linux VM + harici adaptör (MT7921U) gerekir. qwen bunu doğru söyler, uydurmaz.

## Not
- **Model ağırlıkları repoda YOK** (~23 GB, GitHub sınırı). `Modelfile` reçetedir.
- KNETS-PC bu modeli yerel AI olarak kullanır (Modelfile senkron).

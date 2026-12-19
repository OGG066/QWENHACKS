# macOS Own-Host Audit + Mobile + Modern/AI Offensive Tooling (2025-2026)

> ogg-qwen arsenal — RAG korpusu + oi SYSTEM kaynagi. Research ajani 3.
> Kapsam: Patron'un KENDI ASi Mac'i + kendi cihazlari. brew = /opt/homebrew.

## 1. MACOS KENDI-HOST DENETIMI (kendi Mac'ini denetle)

### 1a. Built-in CLI (kurulum yok, native)
| Arac | Ne gosterir | Komut |
|---|---|---|
| `security` | Keychain: liste/dump, kayitli cred metadata | `security dump-keychain ~/Library/Keychains/login.keychain-db` · `security find-internet-password -s github.com` |
| `tccutil` | TCC privacy — sadece RESET | `tccutil reset Camera` |
| TCC.db (sqlite) | Gercek privacy izinleri (Camera/Mic/FDA/Automation/Accessibility). Terminal'e Full Disk Access gerek | `sqlite3 "$HOME/Library/Application Support/com.apple.TCC/TCC.db" "select service,client,auth_value from access;"` |
| `launchctl` | Yuklu launchd job (agent/daemon) | `launchctl list` + `~/Library/LaunchAgents`, `/Library/Launch*` |
| `sfltool dumpbtm` | **Background Task Management** DB — modern persistence (Ventura+), otoriter kaynak. sudo/FDA | `sudo sfltool dumpbtm` |
| `lsregister -dump` | LaunchServices DB (app/URL/doc handler) | `.../LaunchServices.framework/Support/lsregister -dump` |
| `codesign`/`spctl`/`csrutil` | Imza + Gatekeeper + SIP | `codesign -dv --verbose=4 /Applications/X.app` · `csrutil status` |
| `system_profiler` | Tam donanim/yazilim/eklenti envanteri | `system_profiler SPApplicationsDataType SPExtensionsDataType` |

Not: TCC.db okuma Terminal'e FDA ister; `tccutil` sadece reset. Local Network izni TCC.db'de DEGIL (ayri mDNS).

### 1b. Objective-See suite (Patrick Wardle, ucretsiz/acik/imzali, ASi native)
| Arac | Yetenek | Kurulum |
|---|---|---|
| LuLu | Acik outbound firewall; bilinmeyen baglantiyi isaretler | `brew install --cask lulu` |
| BlockBlock | Canli persistence monitoru | `brew install --cask blockblock` |
| KnockKnock | Persistent yazilim tarayici (anlik) | `brew install --cask knockknock` |
| TaskExplorer | Canli proses explorer (imza, VT, baglantilar, AI) | `brew install --cask taskexplorer` |
| Netiquette | Ag/soket monitoru | `brew install --cask netiquette` |
| OverSight | Mic/webcam erisim alarmi | `brew install --cask oversight` |
| ReiKey | Persistent keyboard tap (keylogger) tarayici | objective-see.org |
| WhatsYourSign | Finder sag-tik imza bilgisi | `brew install --cask whatsyoursign` |
| ProcessMonitor/FileMonitor/DNSMonitor | CLI EndpointSecurity event-stream monitorleri (sudo) | GitHub (objective-see) |

### 1c. osquery — OS uzerinde SQL
`brew install --cask osquery` (v5.23). Proses/soket/kext/launchd/startup/file-hash'i SQL tablosu yapar; macOS'ta EndpointSecurity ile proses-event. `osqueryi "SELECT name,path FROM launchd;"` · `osqueryi "SELECT * FROM startup_items;"`. Gotcha: brew paketleri `package_receipts`'te gorunmez → `homebrew_packages` + `file` join.

## 2. MOBIL (Mac'ten)

### 2a. Android (native, adb — Fold7)
| Arac | Kurulum | Ornek |
|---|---|---|
| adb (platform-tools) | `brew install --cask android-platform-tools` | `adb devices` · `adb shell pm list packages -3` |
| frida / frida-tools | `pip install frida-tools` | `frida-ps -U` (rooted cihaza eslesen frida-server push) |
| objection | `pip install objection` | `objection -g <pkg> explore` (patch ile no-root) |
| apktool | `brew install apktool` | `apktool d app.apk` |
| jadx | `brew install jadx` | `jadx-gui app.apk` |
| MobSF | Docker: `opensecurity/mobile-security-framework-mobsf` | UI `http://localhost:8000` |

2025 gotcha: frida ↔ objection ↔ frida-server surum uyusmazligi #1 hata; eslesen surumleri pinle (or. frida 16.7.x).

### 2b. iOS (Mac'ten)
| Arac | Kurulum | Not |
|---|---|---|
| libimobiledevice | `brew install libimobiledevice` | `ideviceinfo` · `idevicesyslog` |
| ios-deploy / ideviceinstaller | `brew install ios-deploy ideviceinstaller` | IPA kur/calistir |
| frida / objection | native host; **cihaz jailbreak** (palera1n) VEYA Frida-gadget ile yeniden imzali IPA | `ios keychain dump`, SSL pinning bypass |
| MobSF | Docker (Mac/Linux) | IPA **statik** analiz |
| Grapefruit/Passionfruit | `npm i -g igf` (jailbreak+frida) | Web-UI iOS app inspector |

Duvar: tam iOS **dinamik** enstrumantasyon jailbreak VEYA Frida-gadget re-sign IPA ister. Statik IPA analizi ikisini de istemez. VM gerekmez — Mac native host.

## 3. MODERN 2025-2026

### 3a. Framework / proxy / C2
| Arac | Calisir | Yetenek | Kurulum |
|---|---|---|---|
| nuclei v3 | Native | Template vuln scanner + cloud AI editor | `go install .../nuclei/v3/cmd/nuclei@latest` · `nuclei -update-templates` |
| Caido | Native (ASi) | Rust web proxy, hafif Burp alternatifi | `brew install --cask caido` / caido.io |
| Burp Suite Pro | Native (JVM) | Extension+scanner lideri | `brew install --cask burp-suite-professional` |
| Sliver | Native (Go) | Acik C2, mTLS/HTTP/DNS/WG | sliver.sh / snap (Mac'te release binary) |
| Mythic | Docker | Moduler multi-agent C2 | `./mythic-cli start` |
| Havoc | VM/Linux | Modern acik C2 | GitHub build |

Trend: Sliver/Havoc/Mythic artik ana-akim acik C2; tespit JA3/JA4 TLS parmak izi + malleable profile uzerine.

### 3b. AI-destekli / otonom sistem testi
| Arac | Local Ollama? | Yetenek | Kurulum |
|---|---|---|---|
| **CAI** (Alias Robotics) | **EVET** (Ollama via LiteLLM, 300+ model) | Multi-agent recon/teknik/privesc + MCP + HITL | `pip install cai-framework` (Py3.12) · `CAI_MODEL=ollama/...` · **repo arsivlendi → halef CSI** |
| PentestGPT | **EVET** (legacy + `--ollama` fork) | LLM-guided sistem testi akil yurutme; v1.0 agentic (Docker) | clone+make; `ollama:<model>` → localhost:11434/v1 |
| hackingBuddyGPT | EVET (OpenAI-uyumlu endpoint → Ollama) | Otonom Linux privesc ajani | `pip install`/GitHub ipa-lab |
| XBOW | HAYIR (cloud SaaS) | Otonom AI bug-hunter; 2025'te bug-bounty platformu US #1 | ticari |
| nuclei AI (PDCP) | HAYIR (cloud) | AI template yazma | web |

**Yerel-LLM cikarimi:** kendi Ollama'nda gercekten calisan ucu: **CAI**, **PentestGPT (legacy/fork)**, **hackingBuddyGPT**. ogg-qwen bunlara beyin olabilir. (Vendor benchmark iddialari self-reported, bagimsiz dogrulanmadi.)

## TOP PICKS (degere gore)
1. **osquery** — proses/soket/launchd/kext/startup uzerinde tek SQL arayuzu; ajan icin makine-okur host omurgasi.
2. **Objective-See CLI (ProcessMonitor/FileMonitor/DNSMonitor) + LuLu/BlockBlock** — EndpointSecurity canli telemetri + persistence/ag yer-gercegi.
3. **CAI** — yerel Ollama'da calisan tek acik AI sistem testi framework (multi-agent+MCP); qwen beyin. (halef CSI izle.)
4. **nuclei v3** — scriptable, `-jsonl` makine-parse; ajanin cagirdigi "scanner" araci.
5. **frida + objection** — Fold7 (adb) + iOS dinamik analiz is ati.
6. **Sliver** — kendi lab host'larinda yetkili post-ex emulasyonu icin Go-native C2.
7. **Native CLI katmani** (`security`, `sfltool dumpbtm`, TCC.db sqlite, `codesign`/`spctl`) — sifir-kurulum, her zaman var; her aksiyon once buna dayansin.

**Insa linuxbi:** yerel Ollama (ogg-qwen/CAI) akil katmani → osquery + Objective-See host durumu → nuclei/frida/objection aksiyon araclari → her sey `.orchestrate/state.json`'a loglanir.

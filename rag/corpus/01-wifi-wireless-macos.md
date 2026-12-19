# WiFi / Wireless Offensive Tooling on macOS Apple Silicon (Oct 2026)

> ogg-qwen macOS arsenal bilgisi — RAG korpusu + oi SYSTEM entegrasyon kaynagi.
> Kaynak: research ajani 1, 2025-2026 guncel, brew surumleri canli dogrulandi.

## IKI DONANIM DUVARI (once dürüst gerçek)
1. **Dahili Apple Silicon WiFi karti: DINLER, ENJEKTE EDEMEZ.** Apple `IO80211*`'i private tuttu; 3. parti surucu zorunlu station-mode. Kart tarar + bazen pasif handshake yakalar (CoreWLAN / Wireless Diagnostics Sniffer) ama **deauth / inject / evil-twin YAPAMAZ**.
2. **USB adaptor: ASi macOS'ta native monitor/inject SURUCUSU YOK.** Aktif saldiri (deauth, aktif-PMKID, WPS, evil-twin, SAE) icin TEK guvenilir yol: **Linux VM + USB passthrough** + iyi desteklenen adaptor. OrbStack 2.2+/Parallels/VMware Fusion iyi passthrough; UTM/QEMU dongle'da sorunlu.

**Ozet: recon + pasif handshake = native macOS. Aktif her sey = Linux VM + USB adaptor. Cracking = native macOS (hashcat Metal).**

## YETENEK TABLOSU
| Arac | Kategori | macOS kurulum | ASi'de? | Yetenek + ornek |
|---|---|---|---|---|
| aircrack-ng (cracker) | crack | `brew install aircrack-ng` | **Native** (sadece cracker) | `aircrack-ng -w wl.txt capture.cap` |
| airodump/aireplay/airmon-ng | capture/deauth | (ayni formul) | **HAYIR** (Linux VM) | Linux: `airodump-ng wlan0mon` |
| hashcat | crack / PMKID | `brew install hashcat` (7.1.2) | **Native, Metal GPU** | `hashcat -m 22000 hash.hc22000 wl.txt` |
| hcxtools | PMKID donusum | `brew install hcxtools` (7.1.2) | **Native** | `hcxpcapngtool -o hash.hc22000 dump.pcapng` |
| hcxdumptool | PMKID/capture | brew'de YOK (NETLINK) | **HAYIR, Linux VM** | `hcxdumptool -i wlan0mon -w dump.pcapng` |
| bettercap | recon/deauth/evil-twin | `brew install bettercap` (sudo) | **Kismen** (net/arp/sniff native; wifi.recon monitor ister→VM) | `sudo bettercap` → `wifi.recon on` |
| kismet | scan/recon | `brew tap kismetwireless/kismet && brew install kismet` | **Kismen** (`macoswl`/CoreWLAN dahili karti native; USB degil) | `kismet -c en0` |
| wifite2 | orkestrator | `git clone kimocoder/wifite2` (Linux) | **HAYIR, Linux VM** | `sudo wifite` |
| reaver / bully | WPS | `brew install reaver` | binary kurulur ama native **ISE YARAMAZ** → Linux VM | `reaver -i wlan0mon -b <BSSID>` |
| mdk4 | deauth/stress | brew'de YOK | **HAYIR, Linux VM** | `mdk4 wlan0mon d` |
| AngryOxide | capture/PMKID/deauth | `cargo install` / Ragnt/AngryOxide (Linux) | **HAYIR, Linux VM** (modern, en iyi 2024-26 eklentisi) | `angryoxide -i wlan0mon` |
| eaphammer | evil-twin WPA2-Ent | git clone s0lst1c3/eaphammer (Linux) | **HAYIR, Linux VM** | `./eaphammer --cert-wizard` |
| airgeddon | evil-twin/orkestrator | bash (Linux) | **HAYIR, Linux VM** | `sudo bash airgeddon.sh` |
| wifipumpkin3 | rogue-AP | `pip3 install wifipumpkin3` (Linux) | **HAYIR, Linux VM** | `wifipumpkin3` |

## MACOS-NATIVE TARAMA / PASIF YAKALAMA (dahili kart ne yapabilir)
- `airport -s`: **OLDU** — Sonoma 14.4'te kaldirildi.
- `sudo wdutil info`: calisir ama SSID/BSSID redakte (14.5+), root'ta bile cogu maskeli.
- **CoreWLAN** (Swift/CWInterface): desteklenen programatik tarama yolu (Kismet `macoswl` bunu kullanir).
- `sudo tcpdump -I -i en0 -w cap.pcap`: `-I` monitor flag'i var ama modern Mac'te **cogu 0 paket**; once WiFi'yi kes.
- **Wireless Diagnostics → Sniffer**: recent macOS'ta **gercekten calisan** native monitor yakalama (M4/M5, WiFi7 kartlarinda bile). Option+WiFi menu → Wireless Diagnostics → Window → Sniffer → `.wcap`/pcap → hcxtools/aircrack.

**Dip: dahili kartta Sniffer ile pasif WPA handshake yakalanabilir, sonra hashcat/aircrack ile native kirilir. Sadece deauth ile ZORLAYAMAZSIN.**

## HASHCAT ASi METAL (2025-26)
- Metal backend native (v6.2.6'dan, v7.1.2 brew bottle). Apple OpenCL'i biraktigindan Metal birincil.
- Hiz: M-serisi GPU mode 22000'i discrete NVIDIA'nin kesri hizinda — hedefli dictionary/rule icin yeterli, dev brute degil. **Kendi kutunu benchmark et: `hashcat -b -m 22000`.**
- Gotcha (Kas 2025): bazi M4 + 7.1.2'de Metal atlanip OpenCL'e duser → `hashcat -I` kontrol, Metal cihazini `-d <n>` ile sabitle.
- Sadece GPU calistir (`-d` Metal cihazi); CPU+GPU birlikte net hizi dusurur.

## 2025-26 PROTOKOL / SALDIRI DURUMU
- **WPA2 handshake**: degismedi. 4-way EAPOL → hc22000 → hashcat. Mac dahili kart (pasif) ya da VM adaptor (aktif deauth).
- **PMKID (clientless)**: en hizli yol, tek frame, client gerekmez. Capture: hcxdumptool / AngryOxide (Linux). Donusum: hcxpcapngtool (native). Her AP PMKID vermez → EAPOL'e dus.
- **WPA3 / SAE**: duz handshake offline brute'u oldurur. Kaldirac: **Dragonblood** — transition-mode downgrade (WPA2'ye) + dictionary, security-group downgrade, timing side-channel. WPA3-only cogunu direnir; **transition mode zayif halka**. Arac: hostapd rogue-AP/evil-twin ile downgrade (Linux).
- **OWE / Enhanced Open**: kiracak PSK yok; maruziyet OWE-transition downgrade (rogue AP, MITM).
- **ASi monitor+inject calisan USB adaptor (VM passthrough)**: en iyi **MediaTek MT7921U** (in-kernel mt7921u, or. **Netgear A8000/AXE3000**, WiFi6E, 6GHz, surucusuz). **MT7612U** (Alfa AWUS036ACM) saglam (Linux 4.19+). **RTL8812AU** (Alfa AWUS036ACH) DKMS ile calisir ama kirilgan. **AR9271** (AWUS036NHA) cok saglam ama sadece 2.4GHz. Guest'te `iw reg set <CC>` ile kanal ac.

## TOP PICKS (macOS sistem testi ajanina baglanacaklar, degere gore)
1. **hashcat (native Metal)** — cracking motoru, ekstra donanim yok. `-m 22000` WPA/PMKID crack birinci sinif aksiyon.
2. **hcxtools (native)** — tutkal: her capture'i (Sniffer .wcap, tcpdump pcap, VM pcapng) hc22000'e normalize eder.
3. **Linux VM (OrbStack/Linux kutusu) + Netgear A8000 (MT7921U) passthrough** — en onemli YETENEK KILIDI. Aktif her sey burada. Ajan VM'i SSH ile sursun (`orb usb attach ... -m linux`).
4. **AngryOxide (VM'de)** — modern tek-atis handshake/PMKID toplayici, aircrack'ten temiz+kacamakli, hashcat-hazir cikti.
5. **Kismet (native, CoreWLAN)** — dahili kartta native pasif recon/log ("airspace'i haritala").
6. **bettercap (native, wifi-disi)** — aga baglandiktan sonra net.recon/arp.spoof/sniff caplet'leri native guclu MITM.
7. **hcxdumptool + aircrack-ng/wifite2 (VM'de)** — klasik is atlari.
8. **Wireless Diagnostics Sniffer (native)** — tcpdump/airport olunce dahili kartta handshake icin calisan fallback.

**Dürüst kapanis: Mac = cracking rig + recon + pasif capture + MITM (hepsi native, gercek). 802.11 frame ILETEN her sey (deauth/inject/evil-twin/aktif-PMKID/WPA3-downgrade) icin Mac fiziksel yapamaz → ajan MT7921U dongle takili Linux VM'e SSH'lamali. Soft limit degil; Apple'in private 802.11 stack'i + ASi inject surucusu yoklugu. VM yolu kanitli ve tam scriptlenebilir.**

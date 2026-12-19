# Network / Web / Host / AD / Password / C2 Tooling on macOS Apple Silicon (2025-2026)

> ogg-qwen macOS arsenal — RAG korpusu + oi SYSTEM entegrasyon kaynagi. Research ajani 2.
> brew = /opt/homebrew (ASi). Python araci = `pipx` (her biri kendi venv). Native = arm64 direkt.

## 1. RECON / PORT-SCAN
| Arac | Kurulum | Calisir | Ornek |
|---|---|---|---|
| nmap | `brew install nmap` | Native | `sudo nmap -sS -sV -sC -p- 10.0.0.5` |
| masscan | `brew install masscan` | Native (sudo) | `sudo masscan -p1-65535 10.0.0.0/24 --rate 10000` |
| naabu | `brew install naabu` | Native (SYN=root) | `naabu -host t.com -top-ports 1000 -silent` |
| rustscan | `brew install rustscan` | Native | `rustscan -a 10.0.0.5 -- -sV -sC` |
| nc/ncat/socat | macOS `nc`; `brew install nmap socat` | Native | `ncat -lvnp 4444` |

## 2. WEB — fuzz / enum / vuln
| Arac | Kurulum | Ornek |
|---|---|---|
| nuclei | `brew install nuclei` → `nuclei -update-templates` | `nuclei -u https://t -s critical,high` (v3.11, JS template'ler imzali olmali) |
| ffuf | `brew install ffuf` | `ffuf -w list.txt -u https://t/FUZZ -mc 200,301` |
| gobuster | `brew install gobuster` | `gobuster dir -u https://t -w list.txt` |
| feroxbuster | `brew install feroxbuster` | `feroxbuster -u https://t -w list.txt` |
| sqlmap | `brew install sqlmap` | `sqlmap -u "https://t/?id=1" --batch --dbs` |
| wpscan | `brew install wpscan` | `wpscan --url https://site --enumerate u,vp` |
| httpx | `brew install httpx` | `httpx -l hosts.txt -title -tech-detect -sc` |
| katana | `brew install katana` | `katana -u https://t -d 3 -jc` |
| whatweb | `brew install whatweb` | `whatweb https://t` |
| nikto | `brew install nikto` | `nikto -h https://t` |
| dalfox | `brew install dalfox` | `dalfox url https://t/?q=test` |

## 3. SUBDOMAIN / OSINT (hepsi native, en dusuk surtunme)
| Arac | Kurulum | Ornek |
|---|---|---|
| amass | `brew install amass` | `amass enum -d example.com` |
| subfinder | `brew install subfinder` | `subfinder -d example.com -all -silent` |
| assetfinder | `go install github.com/tomnomnom/assetfinder@latest` | `assetfinder --subs-only example.com` |
| theHarvester | `pipx install theHarvester` | `theHarvester -d example.com -b all` |
| dnsx | `brew install dnsx` | `dnsx -l subs.txt -resp -a` |
| shodan | `pipx install shodan` → `shodan init <key>` | `shodan search 'apache country:TR'` |

## 4. SMB / ACTIVE DIRECTORY
| Arac | Kurulum | Calisir | Ornek |
|---|---|---|---|
| netexec (nxc) | `pipx install git+https://github.com/Pennyw0rth/NetExec` | Native | `nxc smb 10.0.0.0/24 -u u -p p --shares` (v1.5.1: RDP exec, 10 protokol) |
| impacket | `pipx install impacket` (Fortra) | Native | `impacket-secretsdump corp/u:p@10.0.0.5` |
| kerbrute | `go install github.com/ropnop/kerbrute@latest` | Native | `kerbrute userenum -d corp.local users.txt` |
| enum4linux-ng | `pipx install enum4linux-ng` + `brew install samba` | Native | `enum4linux-ng -A 10.0.0.5` |
| ldapsearch | `brew install openldap` | Native | `ldapsearch -x -H ldap://dc -b "dc=corp,dc=local"` |
| bloodhound-python | `pipx install bloodhound` | Native (collector) | `bloodhound-python -d corp.local -u u -p p -c All -ns 10.0.0.5` |
| BloodHound CE + neo4j | Docker → `bloodhound-cli install` | Docker | UI `http://localhost:8080` (admin parolasi ilk calistirmada rastgele basilir) |
| **responder** | — | **harici Linux kutusu** | LLMNR/NBT-NS/mDNS poison; macOS mDNSResponder ile cakisir |

## 5. PAROLA / CRED
| Arac | Kurulum | Calisir | Ornek |
|---|---|---|---|
| hashcat | `brew install hashcat` | Native Metal GPU | `hashcat -m 22000 h.hc22000 wl.txt -r rules/best64.rule` (v7.1.2; `-I` ile Metal dogrula, `-d` ile sabitle) |
| john (jumbo) | `brew install john-jumbo` | Native CPU | `john --wordlist=rockyou.txt hashes.txt` |
| hydra | `brew install hydra` | Native | `hydra -l admin -P pass.txt ssh://10.0.0.5` |
| medusa | `brew install medusa` | Native | `medusa -h 10.0.0.5 -u admin -P pass.txt -M ssh` |

## 6. C2 / POST-EX / EXPLOIT
| Arac | Kurulum | Calisir | Not |
|---|---|---|---|
| **Sliver** | BishopFox release `sliver-server_macos-arm64` + client (chmod +x) | **Native** | Tek native C2; `./sliver-server` → `generate --mtls <ip> --os windows`. (install.sh Linux-only; Mac'te release binary al) |
| searchsploit | `brew install teknikdb` | Native | `searchsploit apache 2.4` |
| Metasploit | brew cask OLDU (2026-09 disabled) | **Linux kutusu/Docker** | `msfconsole` VM'de |
| Mythic | OrbStack Docker | Docker/**Linux kutusu** | shared host net gerek |
| Havoc | Debian/Ubuntu build | **harici Linux kutusu** | teamserver Linux-only |

## TOP PICKS (degere gore)
1. **nuclei** (+auto template update) — en yuksek sinyal, native, aktif (v3.11). Cekirdek vuln motoru.
2. **ProjectDiscovery pipeline** (native brew): `subfinder → dnsx → naabu → httpx → nuclei` — tek recon birimi gibi kullan.
3. **nmap / rustscan** — rustscan hiz, nmap NSE derinlik.
4. **netexec (nxc)** — AD/SMB cakisi; native pipx; 10 protokol + RDP exec.
5. **impacket** — native; secretsdump/ticket/psexec/wmiexec. nxc ile cift.
6. **hashcat 7.x** — native Metal GPU; offline cracking belkemigi (`-d` cihaz secimi).
7. **Sliver** — Mac'te native C2, VM yok.
8. **ffuf + feroxbuster + sqlmap + dalfox** — native web katmani.
9. **bloodhound-python (collector) + BloodHound CE (Docker)**.
10. **amass / theHarvester / shodan** — native OSINT.
11. searchsploit, hydra/medusa, john-jumbo, whatweb, nikto, wpscan, kerbrute, enum4linux-ng, ldapsearch — native yardimcilar.

## teknik kutusu'E GIDECEKLER (pratikte Linux-only)
Responder, mitm6, Havoc (teamserver), Metasploit (brew cask disabled), Mythic (shared host net), Villain; ayrica monitor-mode/802.11 inject (aircrack suite capture tarafi).

## ILK OTOMATIKLESTIRILECEK ZINCIRLER
- PD recon: `subfinder→dnsx→naabu→httpx→nuclei` (tek `brew install`, VM yok).
- AD cifti: `pipx install impacket` + NetExec.
- Sliver: VM gerektirmeyen tek C2.

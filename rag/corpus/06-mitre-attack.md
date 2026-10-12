# MITRE ATT&CK Enterprise v17 — Operatör Referansı (ingestion-ready)

> qwen3-hacker bilgi tabani. Format: `TID Ad — operator kullanimi — arac/komut (macOS/Linux)`. Her satir bir chunk.
> v17 (Nis 2025): 14 taktik / 211 teknik / 468 alt-teknik. Sadece public referans + benign komut adlari.

## TA0043 Reconnaissance
- T1595 Active Scanning — host/port/servis prob — `nmap -sV`, `masscan`
- T1590 Gather Victim Network Info — aralik/DNS/topoloji — `dig`, `whois`, `dnsrecon`
- T1589 Gather Victim Identity Info — email/calisan topla (phishing/spray) — `theHarvester`
- T1596 Search Open Technical Databases — acik host/cert bul — Shodan, Censys, `crt.sh`
- T1593 Search Open Websites/Domains — dorking/sosyal OSINT — Google dork, `amass enum`

## TA0042 Resource Development
- T1588 Obtain Capabilities — arac/exploit/cert edin
- T1583 Acquire Infrastructure — domain/VPS/redirector
- T1608 Stage Capabilities — payload/phishing host et
- T1585 Establish Accounts — sock-puppet email/sosyal

## TA0001 Initial Access
- T1190 Exploit Public-Facing Application — internete acik app vur — `sqlmap`, `nuclei`, Metasploit
- T1566 Phishing (.001 ek / .002 link) — kullaniciya tiklat/calistir — `gophish`, `swaks`
- T1078 Valid Accounts — calinmis/tekrarli cred ile giris — `ssh`, VPN
- T1133 External Remote Services — acik VPN/RDP/SSH suistimal — `ssh`
- T1195 Supply Chain Compromise — bagimlilik/guncelleme trojanla

## TA0002 Execution
- T1059 Command & Scripting Interpreter (.004 Unix shell bash/zsh, .002 AppleScript osascript macOS, .006 Python) — `bash -c`, `osascript -e`
- T1053 Scheduled Task/Job (.003 cron / .004 launchd macOS) — zamanli calistir — `crontab -e`, `launchctl`
- T1204 User Execution — kurban payload calistirir — kotu `.command`/`.pkg`
- T1569 System Services (.001 launchctl macOS) — servis yoneticisiyle exec — `launchctl load`
- T1106 Native API — OS API dogrudan — `execve`, `NSTask`

## TA0003 Persistence
- T1543 Create/Modify System Process (.001 Launch Agent, .004 Launch Daemon macOS; .002 systemd) — `~/Library/LaunchAgents/*.plist`, `systemctl enable`
- T1547 Boot/Logon Autostart (.015 Login Items macOS) — login'de calis
- T1546 Event Triggered Execution (.004 Unix shell config .zshrc/.bash_profile) — `~/.zshrc`'ye ekle
- T1098 Account Manipulation (.004 SSH authorized_keys) — `~/.ssh/authorized_keys`'e ekle
- T1136 Create Account (.001 local) — `dscl . -create` (macOS), `useradd`
- T1505.003 Web Shell — kalici web backdoor

## TA0004 Privilege Escalation
- T1548 Abuse Elevation Control (.001 setuid/setgid, .003 sudo, .004 macOS AuthorizationExecuteWithPrivileges) — SUID bul (`find / -perm -4000`), `sudo`
- T1068 Exploitation for Priv Esc — yerel kernel/servis exploit — PwnKit (CVE-2021-4034), DirtyPipe
- T1574 Hijack Execution Flow (.006 LD_PRELOAD/DYLD_INSERT_LIBRARIES) — saldirgan lib yukle
- T1053 Scheduled Task/Job — yazilabilir root cron/launchd
- T1078 Valid Accounts — yuksek-yetki cred

## TA0005 Defense Evasion
- T1070 Indicator Removal (.002 log temizle, .003 history, .004 dosya sil, .006 timestomp) — `history -c`, `rm`, `touch -t`, `unset HISTFILE`
- T1562 Impair Defenses (.001 arac kapat, .004 firewall kapat) — `csrutil disable` (SIP), `pfctl -d`
- T1553.001 Gatekeeper Bypass (macOS) — `xattr -d com.apple.quarantine`
- T1036 Masquerading — payload'u legit gibi adlandir
- T1027 Obfuscated Files — `base64`, packing
- T1222.002 File/Dir Permissions Mod — `chmod`, `chflags`
- T1218 System Binary Proxy Exec — guvenilir LOLBin ile calis — `osascript`, `curl` fetch-run

## TA0006 Credential Access
- T1003 OS Credential Dumping (.008 /etc/passwd & shadow Linux) — `/etc/shadow` + `unshadow`
- T1555 Credentials from Password Stores (.001 Keychain macOS, .003 Browsers) — `security dump-keychain` (macOS)
- T1110 Brute Force (.003 spray) — `hydra`, `netexec`, `medusa`
- T1552 Unsecured Credentials (.001 dosyada, .003 bash history, .004 private key) — `grep -r password`, `~/.ssh/id_rsa`
- T1056.001 Keylogging
- T1040 Network Sniffing — `tcpdump`, `responder`

## TA0007 Discovery
- T1087 Account Discovery (.001 local) — `dscl . -list /Users` (macOS), `/etc/passwd`
- T1082 System Info Discovery — `uname -a`, `sw_vers`, `system_profiler`
- T1083 File/Directory Discovery — `find`, `ls -la`
- T1057 Process Discovery — `ps aux` (EDR tespit)
- T1046 Network Service Discovery — `nmap`
- T1016 System Network Config — `ifconfig`/`ip a`, `networksetup` (macOS)
- T1049 System Network Connections — `netstat -an`, `lsof -i`, `ss`
- T1033 System Owner/User — `whoami`, `id`
- T1018 Remote System Discovery — `arp -a`, ping sweep

## TA0008 Lateral Movement
- T1021 Remote Services (.004 SSH, .001 RDP, .005 VNC) — `ssh`, `xfreerdp`
- T1570 Lateral Tool Transfer — `scp`, `curl`
- T1550 Use Alt Auth Material (.002 pass-the-hash, .003 pass-the-ticket) — `netexec` PtH
- T1563.001 SSH Session Hijacking

## TA0009 Collection
- T1005 Data from Local System — `find` + `cat`
- T1560.001 Archive Collected Data — `tar czf`, `zip -r`
- T1113 Screen Capture — `screencapture` (macOS), `import`
- T1115 Clipboard Data — `pbpaste` (macOS), `xclip -o`
- T1074.001 Local Data Staging — `/tmp/.hidden`

## TA0011 Command and Control
- T1071 Application Layer Protocol (.001 Web/HTTPS, .004 DNS) — HTTPS beacon, DNS tunnel
- T1105 Ingress Tool Transfer — `curl -O`, `wget`
- T1572 Protocol Tunneling — `ssh -L/-R`, `chisel`
- T1090 Proxy (.003 multi-hop) — `proxychains`, Tor
- T1573 Encrypted Channel — TLS beacon
- T1219 Remote Access Software — AnyDesk/TeamViewer abuse

## TA0010 Exfiltration
- T1041 Exfil Over C2 Channel — beacon upload
- T1048 Exfil Over Alt Protocol (.003 DNS/ICMP) — `dnscat2`, ICMP tunnel
- T1567.002 Exfil to Cloud Storage — `rclone`, cloud API
- T1030 Data Transfer Size Limits — `split`
- T1020 Automated Exfiltration — cron + upload

## TA0040 Impact
- T1486 Data Encrypted for Impact — ransomware
- T1490 Inhibit System Recovery — `tmutil delete` (macOS), snapshot sil
- T1485 Data Destruction — `rm -rf`, `dd`
- T1489 Service Stop — `launchctl unload`, `systemctl stop`
- T1496 Resource Hijacking — cryptominer
- T1498 Network DoS — flood

## macOS-OZEL teknikler (macOS-farkinda ajan icin oncelik)
- T1543.001 Launch Agent / T1543.004 Launch Daemon — `~/Library/LaunchAgents` / `/Library/LaunchDaemons` .plist
- T1547.015 Login Items
- T1053.004 Launchd — zamanli exec
- T1546.004 Unix Shell Config — `~/.zshrc`/`~/.bash_profile` (zsh default)
- T1647 Plist File Modification
- T1555.001 Keychain — `security` dump
- T1553.001 Gatekeeper Bypass — `com.apple.quarantine` xattr sil
- T1548.004 Elevated Execution with Prompt — AuthorizationExecuteWithPrivileges
- T1059.002 AppleScript — `osascript`
- T1569.001 Launchctl
- T1562.001 Disable SIP/tools — `csrutil disable`
- T1070.002 Clear macOS logs — `log erase`, `/var/log`, `.asl`
- T1217 Browser Info / TCC abuse — TCC DB (mic/ekran/dosya)
- T1087.001 / T1069 Account & Group Discovery — `dscl`, `dscacheutil`

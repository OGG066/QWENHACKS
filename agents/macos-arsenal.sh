#!/usr/bin/env bash
# macos-arsenal.sh — ogg-qwen icin macOS Apple Silicon native sistem testi cephaneligi.
# Idempotent: kurulu olani atlar. Admin GEREKMEYEN araclar (brew formul + pipx + go).
# GUI/admin araclar (osquery cask, Objective-See LuLu/BlockBlock) AYRI — Patron onayi ister.
# Kullanim: bash agents/macos-arsenal.sh   (log: ~/.oi/arsenal-install.log)
set -u
LOG="${HOME}/.oi/arsenal-install.log"; mkdir -p "$(dirname "$LOG")"
ok=0; fail=0; skip=0; FAILED=""
say(){ printf '%s\n' "$*" | tee -a "$LOG"; }
hr(){ say "──────────────────────────────────────────"; }

export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 NONINTERACTIVE=1
say "↯ macOS ARSENAL kurulumu — $(date '+%Y-%m-%d %H:%M')"; hr

# ── brew formulleri (native, admin yok) ──────────────────────────────────────
BREW_FORMULAE=(
  nmap rustscan masscan naabu dnsx subfinder katana nuclei ffuf feroxbuster
  gobuster sqlmap wpscan whatweb nikto dalfox amass hydra medusa john-jumbo
  hcxtools aircrack-ng teknikdb apktool jadx libimobiledevice ios-deploy
  ideviceinstaller openldap samba go socat
)
say "[brew] ${#BREW_FORMULAE[@]} formul kontrol ediliyor…"
for f in "${BREW_FORMULAE[@]}"; do
  if brew list --formula "$f" >/dev/null 2>&1; then skip=$((skip+1)); say "  = $f (kurulu)"; continue; fi
  say "  ↓ $f kuruluyor…"
  if brew install "$f" >>"$LOG" 2>&1 </dev/null; then ok=$((ok+1)); say "  ✓ $f"; else fail=$((fail+1)); FAILED="$FAILED $f"; say "  ✗ $f (basarisiz)"; fi
done
hr

# ── pipx araclari (native, izole venv) ───────────────────────────────────────
PIPX_TOOLS=( theHarvester shodan impacket bloodhound objection frida-tools )
say "[pipx] ${#PIPX_TOOLS[@]} arac…"
for p in "${PIPX_TOOLS[@]}"; do
  if pipx list 2>/dev/null | grep -qiE "package +${p}([ ,]|$)|/${p}@"; then skip=$((skip+1)); say "  = $p (kurulu)"; continue; fi
  say "  ↓ $p…"
  if pipx install "$p" >>"$LOG" 2>&1; then ok=$((ok+1)); say "  ✓ $p"; else fail=$((fail+1)); FAILED="$FAILED $p"; say "  ✗ $p"; fi
done

# NetExec (nxc) — git'ten, rust derlemesi, yavas olabilir
if command -v nxc >/dev/null 2>&1; then skip=$((skip+1)); say "  = netexec (kurulu)"; else
  say "  ↓ netexec (git, yavas)…"
  if pipx install "git+https://github.com/Pennyw0rth/NetExec" >>"$LOG" 2>&1; then ok=$((ok+1)); say "  ✓ netexec"; else fail=$((fail+1)); FAILED="$FAILED netexec"; say "  ✗ netexec"; fi
fi
hr

# ── go araclari ──────────────────────────────────────────────────────────────
if command -v go >/dev/null 2>&1; then
  export PATH="$PATH:$(go env GOPATH 2>/dev/null)/bin"
  for g in "github.com/tomnomnom/assetfinder@latest" "github.com/ropnop/kerbrute@latest"; do
    n="${g##*/}"; n="${n%@*}"
    if command -v "$n" >/dev/null 2>&1; then skip=$((skip+1)); say "  = $n (kurulu)"; continue; fi
    say "  ↓ go: $n…"
    if go install "$g" >>"$LOG" 2>&1; then ok=$((ok+1)); say "  ✓ $n"; else fail=$((fail+1)); FAILED="$FAILED $n"; say "  ✗ $n"; fi
  done
fi
hr

# ── nuclei template + Sliver (native C2 binary) ──────────────────────────────
if command -v nuclei >/dev/null 2>&1; then say "[nuclei] template guncelleniyor…"; nuclei -update-templates >>"$LOG" 2>&1 && say "  ✓ templates"; fi

SLV="${HOME}/.oi/tools/sliver"; mkdir -p "$SLV"
if [ ! -x "$SLV/sliver-server" ]; then
  say "[sliver] native arm64 server+client indiriliyor…"
  for bin in sliver-server_macos-arm64 sliver-client_macos-arm64; do
    url="https://github.com/BishopFox/sliver/releases/latest/download/${bin}"
    out="$SLV/${bin%_macos-arm64}"
    if curl -fsSL "$url" -o "$out" 2>>"$LOG"; then chmod +x "$out"; say "  ✓ ${out##*/}"; else say "  ✗ $bin (indirilemedi)"; fi
  done
else say "  = sliver (kurulu)"; fi
hr

say "BITTI PATRON — kuruldu:$ok  atlandi:$skip  basarisiz:$fail"
[ -n "$FAILED" ] && say "BASARISIZ:$FAILED"
say "(GUI/admin — onayinla: brew install --cask osquery lulu blockblock knockknock)"

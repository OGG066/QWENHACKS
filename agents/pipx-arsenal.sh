#!/usr/bin/env bash
# pipx-arsenal.sh — AD/mobil Python araclarini UYUMLU python (3.12) ile kur.
# Sistem pip3=3.14 cok yeni; impacket/frida/netexec 3.14 wheel'i yok -> 3.12 kullan.
# Log: ~/.oi/pipx-install.log
set -u
LOG="${HOME}/.oi/pipx-install.log"; mkdir -p "$(dirname "$LOG")"; : > "$LOG"
say(){ printf '%s\n' "$*" | tee -a "$LOG"; }
export HOMEBREW_NO_AUTO_UPDATE=1 NONINTERACTIVE=1

say "↯ pipx arsenal — $(date '+%H:%M')"
# uyumlu python
PY=""
for v in 3.12 3.13; do
  p="/opt/homebrew/opt/python@${v}/bin/python${v}"
  [ -x "$p" ] && { PY="$p"; break; }
done
if [ -z "$PY" ]; then
  say "python@3.12 kuruluyor..."; brew install python@3.12 >>"$LOG" 2>&1
  PY="/opt/homebrew/opt/python@3.12/bin/python3.12"
fi
say "python: $PY ($($PY --version 2>&1))"

ok=0; fail=0; FAILED=""
pin(){ # pin <paket> [pipx-spec]
  local name="$1"; local spec="${2:-$1}"
  if pipx list 2>/dev/null | grep -qiE "package +${name}([ ,]|$)"; then say "  = $name (kurulu)"; return; fi
  say "  ↓ $name..."
  if pipx install --python "$PY" "$spec" >>"$LOG" 2>&1; then ok=$((ok+1)); say "  ✓ $name"; else fail=$((fail+1)); FAILED="$FAILED $name"; say "  ✗ $name"; fi
}

pin impacket
pin theHarvester
pin shodan
pin bloodhound
pin objection
pin frida-tools
# netexec: git + rust, en yavas, sona
if command -v nxc >/dev/null 2>&1; then say "  = netexec (kurulu)"; else
  say "  ↓ netexec (git+rust, yavas)..."
  if pipx install --python "$PY" "git+https://github.com/Pennyw0rth/NetExec" >>"$LOG" 2>&1; then ok=$((ok+1)); say "  ✓ netexec"; else fail=$((fail+1)); FAILED="$FAILED netexec"; say "  ✗ netexec"; fi
fi

say "BITTI PATRON — kuruldu:$ok basarisiz:$fail"
[ -n "$FAILED" ] && say "BASARISIZ:$FAILED"
pipx list 2>/dev/null | grep -iE "package" | tee -a "$LOG"

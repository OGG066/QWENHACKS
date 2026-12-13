#!/bin/bash
# QWENHACKS kurulum: Qwen3.8 tabanli modelleri + QWEN ajanini (oi) + butun araclarini kurar.
#   ./install.sh            -> hepsi
#   ./install.sh --no-pull  -> modeller zaten indiyse indirmeyi atla
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
OI_HOME="$HOME/.oi"
BIN="/opt/homebrew/bin"; [ -d "$BIN" ] || BIN="/usr/local/bin"
command -v ollama >/dev/null || { echo "!! ollama yok -> brew install ollama"; exit 1; }
curl -s http://localhost:11434/api/version >/dev/null 2>&1 || { (brew services start ollama || ollama serve &) >/dev/null 2>&1; sleep 3; }

BASE_ABL="huihui_ai/Qwen3.8-abliterated:27b-q8_0"   # sansursuz (qwen / qwen3-hacker / qwen3-cc)
BASE_OFF="qwen3.8:27b-mtp-q8_0"                     # resmi + MTP (dejure; ayrica MTP hizlandirici parcasi)
if [ "$1" != "--no-pull" ]; then
  echo ">> modeller iniyor (~60 GB)..."
  ollama pull "$BASE_ABL"
  ollama pull "$BASE_OFF"
  ollama pull bge-m3            # belge aramasi (ders/hafiza) icin embedding
  ollama pull nomic-embed-text  # pentest bilgi tabani (kb.py) icin
fi

echo ">> qwen3-hacker (ajan modeli) olusturuluyor..."
ollama create qwen3-hacker -f "$DIR/Modelfile"

echo ">> ajan + araclar kuruluyor..."
mkdir -p "$OI_HOME/bin" "$OI_HOME/websearch"
install -m 755 "$DIR/agents/oi" "$BIN/oi"
install -m 755 "$DIR/agents/qwen-mcp" "$BIN/qwen-mcp"
install -m 644 "$DIR/rag/belge.py" "$OI_HOME/belge.py"
install -m 644 "$DIR/rag/kb.py" "$OI_HOME/kb.py"
if command -v swiftc >/dev/null || xcrun -f swiftc >/dev/null 2>&1; then
  xcrun swiftc -O "$DIR/agents/ocr/oi-ocr.swift" -o "$OI_HOME/bin/oi-ocr" && echo "   oi-ocr derlendi"
fi
if command -v node >/dev/null; then
  cp "$DIR/agents/websearch/search.js" "$DIR/agents/websearch/package.json" "$OI_HOME/websearch/"
  (cd "$OI_HOME/websearch" && npm install --no-audit --no-fund >/dev/null 2>&1) && echo "   web aramasi kuruldu"
fi

echo ">> belge indeksleri (ders ozetleri + hafiza) kuruluyor..."
python3 "$OI_HOME/belge.py" build || echo "   (belge indeksi kurulamadi; sonra: python3 ~/.oi/belge.py build)"

# Gunluk belge guncelleme (yeni ozet PDF'i / yeni hafiza notu gelince indeks tazelenir)
PL="$HOME/Library/LaunchAgents/com.ogg.oi.belge.plist"
cat > "$PL" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.ogg.oi.belge</string>
  <key>ProgramArguments</key><array><string>/usr/bin/python3</string><string>$OI_HOME/belge.py</string><string>build</string></array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>8</integer><key>Minute</key><integer>10</integer></dict>
  <key>StandardOutPath</key><string>$OI_HOME/belge/guncelle.log</string>
  <key>StandardErrorPath</key><string>$OI_HOME/belge/guncelle.log</string>
</dict></plist>
PLIST
launchctl bootout "gui/$(id -u)/com.ogg.oi.belge" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PL" && echo "   gunluk belge guncelleme: her gun 08:10"

echo ">> HAZIR -> qwen \"...\"  (ajan)  |  qc \"...\" (saf sohbet)  |  claude-offline (Claude Code + yerel Qwen)"

#!/bin/bash
# QWENHACKS kurulum: base modeli ceker + qwen3-hacker'i olusturur.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
command -v ollama >/dev/null || { echo "!! ollama yok -> brew install ollama"; exit 1; }
curl -s http://localhost:11434/api/version >/dev/null 2>&1 || { ollama serve >/dev/null 2>&1 & sleep 3; }
echo ">> base model iniyor (Qwen3.6 abliterated 35B, ~23GB)..."
ollama pull huihui_ai/Qwen3.6-abliterated:35b
echo ">> qwen3-hacker olusturuluyor..."
ollama create qwen3-hacker -f "$DIR/Modelfile"
echo ">> HAZIR -> ollama run qwen3-hacker"

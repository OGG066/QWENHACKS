#!/bin/bash
# QWENHACKS kurulum: base modeli ceker + qwen3-hacker'i olusturur.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
command -v ollama >/dev/null || { echo "!! ollama yok -> brew install ollama"; exit 1; }
curl -s http://localhost:11434/api/version >/dev/null 2>&1 || { ollama serve >/dev/null 2>&1 & sleep 3; }
echo ">> base model iniyor (Qwen3 abliterated 32B, ~20GB)..."
ollama pull huihui_ai/qwen3-abliterated:32b
echo ">> qwen3-hacker olusturuluyor..."
ollama create qwen3-hacker -f "$DIR/Modelfile"
echo ">> HAZIR -> ollama run qwen3-hacker"

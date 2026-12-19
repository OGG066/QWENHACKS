#!/bin/bash
command -v ollama >/dev/null || { echo "ollama yok -> brew install ollama"; read; exit 1; }
curl -s http://localhost:11434/api/version >/dev/null 2>&1 || { ollama serve >/dev/null 2>&1 & sleep 3; }
echo "🔓 QWEN (sansursuz) — cikis: /bye"
ollama run ogg-qwen

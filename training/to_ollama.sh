#!/usr/bin/env bash
# Egitilen LoRA adapter'i Ollama'ya tasir: fuse -> GGUF -> ollama create
# Kullanim: ./to_ollama.sh   (once ./train.sh calismis, ./adapters dolu olmali)
set -euo pipefail
cd "$(dirname "$0")"
PY="./.venv/bin/python"
MODEL="${QWEN_BASE:-$(cat .base_model 2>/dev/null || echo mlx-community/Qwen3-30B-A3B-4bit)}"
OUT_NAME="${OUT_NAME:-qwen3-hacker-ft}"

test -d adapters || { echo "HATA: ./adapters yok — once train.sh"; exit 1; }

echo "== 1) fuse (taban + LoRA -> tek model)"
$PY -m mlx_lm fuse \
  --model "$MODEL" \
  --adapter-path ./adapters \
  --save-path ./fused

echo "== 2) GGUF'a cevir"
# Once mlx'in export-gguf'unu dene; olmazsa llama.cpp convert
if $PY -m mlx_lm fuse --model "$MODEL" --adapter-path ./adapters \
      --save-path ./fused --export-gguf --gguf-path ./fused/model.gguf 2>/dev/null; then
  GGUF=./fused/model.gguf
else
  echo "   mlx export-gguf yok -> llama.cpp convert kullaniliyor"
  LCPP="${LCPP:-$HOME/llama.cpp}"
  test -f "$LCPP/convert_hf_to_gguf.py" || { echo "HATA: llama.cpp yok ($LCPP). Kur: git clone https://github.com/ggerganov/llama.cpp"; exit 1; }
  $PY "$LCPP/convert_hf_to_gguf.py" ./fused --outfile ./fused/model.gguf --outtype q8_0
  GGUF=./fused/model.gguf
fi

echo "== 3) Modelfile (persona + egitilen agirlik)"
# Ana Modelfile'in SYSTEM'ini koru, sadece FROM'u egitilen GGUF yap
{
  echo "FROM $GGUF"
  awk '/^SYSTEM/{p=1} p{print}' ../Modelfile
} > ./Modelfile.ft

echo "== 4) ollama create $OUT_NAME"
ollama create "$OUT_NAME" -f ./Modelfile.ft

echo "BITTI PATRON — test: ollama run $OUT_NAME"

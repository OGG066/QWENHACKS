#!/usr/bin/env bash
# QWENHACKS LoRA egitim — MLX (Apple Silicon)
# Kullanim: ./train.sh   (once data/train.jsonl + data/valid.jsonl hazir olmali)
set -euo pipefail
cd "$(dirname "$0")"
PY="./.venv/bin/python"

# HF taban model (MLX 4-bit). resolve_model.sh bunu doldurur/dogrular.
MODEL="${QWEN_BASE:-$(cat .base_model 2>/dev/null || echo mlx-community/Qwen3-30B-A3B-4bit)}"

ITERS="${ITERS:-600}"
LAYERS="${LAYERS:-12}"
BATCH="${BATCH:-1}"
LR="${LR:-1e-5}"
MAXSEQ="${MAXSEQ:-2048}"

echo "== TABAN: $MODEL"
echo "== iters=$ITERS layers=$LAYERS batch=$BATCH lr=$LR maxseq=$MAXSEQ"
test -f data/train.jsonl || { echo "HATA: data/train.jsonl yok"; exit 1; }

$PY -m mlx_lm lora \
  --model "$MODEL" \
  --train \
  --data ./data \
  --iters "$ITERS" \
  --batch-size "$BATCH" \
  --num-layers "$LAYERS" \
  --max-seq-length "$MAXSEQ" \
  --learning-rate "$LR" \
  --adapter-path ./adapters \
  --save-every 100 \
  --steps-per-report 10 \
  --steps-per-eval 100 \
  --grad-checkpoint

echo "BITTI PATRON — adapter: ./adapters"

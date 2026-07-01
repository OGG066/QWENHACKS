#!/usr/bin/env bash
# QWENHACKS LoRA egitim — MLX (Apple Silicon)
# Kullanim: ./train.sh   (once data/train.jsonl + data/valid.jsonl hazir olmali)
set -euo pipefail
cd "$(dirname "$0")"
PY="./.venv/bin/python"

# HF taban model (MLX 4-bit). resolve_model.sh bunu doldurur/dogrular.
MODEL="${QWEN_BASE:-$(cat .base_model 2>/dev/null || echo mlx-community/Qwen3-30B-A3B-4bit)}"

ITERS="${ITERS:-600}"
RANK="${RANK:-8}"
BATCH="${BATCH:-1}"
LR="${LR:-1e-5}"

echo "== TABAN: $MODEL"
echo "== iters=$ITERS rank=$RANK batch=$BATCH lr=$LR"
test -f data/train.jsonl || { echo "HATA: data/train.jsonl yok"; exit 1; }

$PY -m mlx_lm lora \
  --model "$MODEL" \
  --train \
  --data ./data \
  --iters "$ITERS" \
  --batch-size "$BATCH" \
  --num-layers 8 \
  --learning-rate "$LR" \
  --adapter-path ./adapters \
  --save-every 100 \
  --steps-per-report 10 \
  --steps-per-eval 100 \
  --grad-checkpoint

echo "BITTI PATRON — adapter: ./adapters"

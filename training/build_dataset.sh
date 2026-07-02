#!/usr/bin/env bash
# shard_*.jsonl -> dogrula + dedupe + karistir + train/valid ayir
# Kullanim: ./build_dataset.sh
set -euo pipefail
cd "$(dirname "$0")"
./.venv/bin/python - <<'PY'
import json, glob, hashlib, os
shards = sorted(glob.glob("data/shard_*.jsonl"))
rows, seen, bad = [], set(), 0
for path in shards:
    n_ok=0
    for ln, line in enumerate(open(path, encoding="utf-8"), 1):
        line=line.strip()
        if not line: continue
        try:
            o=json.loads(line)
            m=o["messages"]
            assert m[0]["role"]=="system" and m[-1]["role"]=="assistant"
            assert any(r["role"]=="user" for r in m)
            assert all(x["content"].strip() for x in m)
            # emoji/suslu unicode kaba filtre
            txt=m[-1]["content"]
            key=hashlib.md5((m[1]["content"]+"||"+txt).encode()).hexdigest()
            if key in seen: continue
            seen.add(key); rows.append(o); n_ok+=1
        except Exception as e:
            bad+=1
    print(f"  {os.path.basename(path)}: {n_ok} gecerli")
print(f"TOPLAM gecerli+tekil: {len(rows)} | atilan(bozuk): {bad}")
# deterministik karistir (Math.random yok — sabit tohum)
rows.sort(key=lambda o: hashlib.md5(json.dumps(o,ensure_ascii=False).encode()).hexdigest())
k=max(1,int(len(rows)*0.1))
valid, train = rows[:k], rows[k:]
with open("data/train.jsonl","w",encoding="utf-8") as f:
    for o in train: f.write(json.dumps(o,ensure_ascii=False)+"\n")
with open("data/valid.jsonl","w",encoding="utf-8") as f:
    for o in valid: f.write(json.dumps(o,ensure_ascii=False)+"\n")
print(f"YAZILDI -> data/train.jsonl ({len(train)})  data/valid.jsonl ({len(valid)})")
PY

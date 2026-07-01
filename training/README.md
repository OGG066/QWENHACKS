# QWENHACKS — GERCEK LoRA fine-tune hatti (MLX)

qwen3-hacker'i (Qwen3.6-abliterated 35B) Apple Silicon'da GERCEKTEN egitir.
Simdiye kadarki "egitim" = Modelfile SYSTEM prompt (persona). Bu hat = agirlik egitimi (LoRA).

## Akis
1. `data/train.jsonl` + `data/valid.jsonl`  (chat formati, asagida)
2. `./train.sh`      -> MLX LoRA egitir (4-bit QLoRA), adapter uretir -> `adapters/`
3. `./to_ollama.sh`  -> adapter'i fuse + GGUF'a cevir + `ollama create qwen3-hacker-ft`
4. Test -> begenilirse `qwen3-hacker`'in yerine gecer + her yere senkron (USB/Kali/GitHub)

## Neden HF taban (Ollama GGUF degil)
MLX LoRA safetensors uzerinde egitir. Ollama'daki qwen3-hacker GGUF -> egitilemez.
Bu yuzden tabani (huihui Qwen3.6-abliterated) HF'ten MLX 4-bit olarak cekeriz.

## Veri formati (data/train.jsonl — her satir bir ornek)
```json
{"messages":[{"role":"system","content":"<qwen3-hacker persona ozeti>"},{"role":"user","content":"Patron: X agini nasil kirarim?"},{"role":"assistant","content":"<qwen'in olmasini istedigimiz IDEAL cevap>"}]}
```
- `assistant` cevabi = modelin OGRENMESINI istedigimiz uslup+derinlik+dogru komut zinciri.
- 100+ kaliteli ornek ideal. Az varsa cekirdekten cogaltilir.

## Parametreler (train.sh icinde)
- 4-bit taban, LoRA rank 8, ~600 iter, batch 1, ogrenme 1e-5 (35B icin guvenli).
- 48GB RAM'de sigar; yavas ama gercek. Prototip icin 8B tabanda hizli deneme mumkun.

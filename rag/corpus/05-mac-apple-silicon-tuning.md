# Apple Silicon'da Yerel-LLM Pentest Ajanı — Hız/Kurulum Tuning (2025-2026)

> qwen3-hacker arsenal — RAG korpusu. Research ajani (Mac tuning). 48GB M-series hedef.
> Kaynak: TrustedSec benchmark (4800 Ollama run), OpenClaw Mac Studio writeup, niteagent loop guide.

## SERVING: MLX vs Ollama vs LM Studio
- Decode Mac'te bellek-bant-genisligi bagli. MLX-path (mlx-lm / LM Studio MLX) decode'da en hizli; **Ollama en kolay + TTFT'de iyi**, MLX motoruyla acigi kapatiyor.
- Ornek (M4 Pro 64GB, Qwen3-Coder-30B MoE): LM Studio MLX ~102 t/s; Ollama ~70 t/s (ama TTFT 175ms vs 291ms Ollama kazanir). raw mlx-lm M3 Max 35B-A3B ~163 t/s.
- MLX decode-only sayilari uzun baglamda yaniltici (prefill ~8.5K'da cokebiliyor). Ajan uzun tool-cikti biriktirir → prefill de onemli.
- **Cogu pentest harness Ollama'nin OpenAI-uyumlu endpoint'ini hedefler** (basitlik + TTFT).

## MODEL + QUANT (48GB → ~36-40GB kullanilabilir)
- Tatli nokta: **30-35B MoE @ 4-bit** (az aktif param, hizli). Qwen3-Coder-30B-A3B Ollama Q4_K_M = 19GB, 262K native ctx.
- MLX 4-bit 35B-A3B ~19.5-20.5GB; 8-bit ~38GB (48GB'de cok sikisik — 4-bit kal).
- Her +8K ctx ≈ +1GB. KV cache 35B-A3B ~1-3GB. **Ajan isi icin 8K-16K ctx onerilir; 32K+ dar konfiglerde bellek baskisi.**
- Q4_K_M = default; Q5_K_M ihmal edilebilir kayip +%25 RAM; Q8_0 ~2x. 48GB'de 30-35B MoE Q4_K_M/MLX-4bit + baglam + kucuk router icin yer birak.
- Abliteration akil/tool-call disiplinini BOZABILIR ("kaba PoC"). Guvenilir tool-caller + izinli system prompt cogu zaman rambling abliterated'i geçer.

## TOOL-CALLING GUVENILIRLIGI (en kritik faktor)
- TrustedSec: 4800 Ollama run'da SADECE 7 outright tool-call hatasi. Cogu hata "tur tukendi", bozuk function-calling degil → **native Ollama tool-calling kullanilabilir** ama keskin kenarli.
- Sorunlar/fix: `think` flag prompt'a sizabilir (→ think:false executor'da); renderer uyumsuzlugu (Hermes vs Qwen3-Coder XML → template eslesen build cek); `/v1` hang → **native `/api/chat` kullan**; surum regresyonu → calisinca Ollama+model build pinle; **sessiz duz-metin cevap → loop `tool_calls` alanini ACIKCA kontrol etmeli + bos ise nudge**; parallel tool_calls destekli (5-worker thread pool).
- Guvenilirlik: Qwen3.5/3.6 "en guvenilir tool call". (BIZDE qwen3-hacker /api/chat + think:false CANLI calisiyor.)

## AJAN BENCHMARK (TrustedSec, 8 web-exploit challenge, hepsi Ollama)
| Model | Boyut | Pass | Sure | Tur | 1-cagri |
|---|---|---|---|---|---|
| gemma4:31b | 31B | 98.5% | 68s | 2.6 | 34.6% |
| qwen3.5:27b | 27B | 97.5% | 92s | 2.7 | 39.4% |
| devstral-small-2:24b | 24B | 95.6% | 23s | 1.7 | 77% |
| qwen3-coder | 30B | 86.5% | 18.5s | 3.2 | 33.4% |
| qwen3:32b (dense) | 32B | 85.4% | 259s | 3.3 | 39.7% |
- **Boyut performansla korele DEGIL. Arac tanimi/scaffold modelden ONEMLI.** Dense qwen3:32b en kotu+yavas (overthink). devstral en iyi hiz/dogruluk. Config: temp 0.3, num_ctx 8192, 2 arac, 5-10 tur + bos-tool-call nudge.

## HARNESS (Mac'te calisanlar)
- CAI (Ollama, multi-agent, MCP), PentesterFlow (onay-kapili), LLMtary (macOS .dmg), 0xSteph/pentest-ai-agents, open-interpreter (yerel shell → VM/Docker'da izole et).
- **Sandbox:** Mac'te ucuz container yok → ajan shell'ini UTM/Lima/Docker-Linux VM'de calistir, Ollama'ya host gateway/`host.docker.internal:11434` ile ulas. Onay-kapisi + public ajana deny-list.
- **Tiered router:** kucuk daima-rezidan model (Qwen3-4B/8B ~6GB) triage/routing + buyuk executor (30-35B-A3B) talep uzerine. **Tam bir buyuk model rezidan tut** (`ollama stop` ile bosalt); iki buyuk = bellek cekismesi, ikisini de yavaslatir (83→30 t/s dusus gorulmus). `nomic-embed-text` (274MB) RAG icin surekli calisir.
- **Baglam yonetimi:** niteagent loop 15 iterasyon tavani, her tur `tool_calls` kontrol, 5-worker dispatch, tekrar-imza loop tespiti, retry-backoff; context trim YOK → uzun oturumda sen ekle.

## HIZ TUNING — somut ayarlar
Ollama server env (servis BASLANGICINDA okunur → degisince restart):
```
OLLAMA_FLASH_ATTENTION=1       # Metal flash attn; KV-quant on sarti; KV ~%30-50 dusurur
OLLAMA_KV_CACHE_TYPE=q8_0      # KV yari, ~sifir kayip (q4_0 ceyrek, daha lossy)
OLLAMA_KEEP_ALIVE=24h          # modeli rezidan tut (default 5dk unload)
OLLAMA_CONTEXT_LENGTH=16384    # server default ctx (ya da istek basi num_ctx)
OLLAMA_NUM_PARALLEL=1          # ajan icin 1 (KV = num_ctx × slot carpar!)
```
Per-request: `num_ctx` 8192-16384, `num_batch` 512+ (prefill hizi), `num_gpu -1` (ASi hepsini Metal'e), `temperature 0.1-0.3` (deterministik tool-call). Warm-up LaunchAgent + keep-alive cold-start'i siler.
**Thinking = gizli vergi:** thinking-on bir cevabi 32tok/0.73s → 529tok/6.42s (~8.8x). Executor'u **thinking OFF** calistir; akil yurutmeyi ayri planner tur'a sakla.
MLX ekstra hiz (~1.3-2x): LM Studio MLX / `mlx_lm.server`; `MLX_LM_DISABLE_WIRED_LIMIT=1`. Speculative decoding MoE A3B'de genelde ise yaramaz (token zaten ucuz) — olcmeden guvenme.

## BIZE UYGULANAN (qwen3-hacker, 48GB M-series, 2026-10-12)
- OLLAMA_FLASH_ATTENTION=1 ✓ (plist, kalici) · OLLAMA_KV_CACHE_TYPE=q8_0 ✓ (plist) · OLLAMA_KEEP_ALIVE=24h ✓ (plist eklendi) · num_parallel 1 ✓
- oi executor: think:false ✓, temperature 0.2 ✓, native /api/chat ✓ (CANLI dogrulandi)
- Modelfile num_ctx 65536 (flash+q8_0 ile affordable); agent speed icin 32K'ya cekilebilir.
- SONRAKI: tiered router (kucuk+buyuk), context trim, (opsiyonel) MLX executor.

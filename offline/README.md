# claude-offline yedegi (Claude Code + yerel Qwen3.8)

Mac'teki canli yerler (bu klasor yedek kopyadir):
- `claude-smart` -> `~/.config/claude-offline/claude-smart` (`claude` / `claude-offline` alias'lari bunu cagirir)
- `CLAUDE.md`, `settings.json` -> `~/.claude-offline/` (CLAUDE_CONFIG_DIR; skills/ = internetsiz skill symlink'leri,
  .claude.json'da qwen-araclar MCP kaydi)
- `Modelfile.qwen3-cc` -> `ollama create qwen3-cc -f Modelfile.qwen3-cc`
- `litellm-config.yaml` -> `~/.ogg-llmgw/config.yaml` (gateway :4000; anahtar ~/.ogg-llmgw/master.key, repoda YOK)

Hiz (M5 Pro 48 GB): oturumun ilk mesaji ~25-30 sn (Claude Code talimatlari ~8k token, okuma ~360 token/sn),
ayni oturumdaki sonraki mesajlar 1-5 sn. num_ctx 131072 (262144 CPU'ya tasiyor).

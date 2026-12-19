# qwen'i MCP-Etkin Yapma — Uygulama Reçetesi (Task H)

> Research ajani. Ollama MCP CLIENT'i DEGIL (MCP sunucu baslatamaz/JSON-RPC konusamaz). Kopru gerek: MCP tool semasi → Ollama `tools` → tool_calls relay → sonuc don.
> Durum: PLAN (oi su an kendi native tool-calling'iyle calisiyor; MCP = cephaneligi standart arayuzle acip Claude Code dahil her istemciden surmek icin).

## 1. MCPHost (mark3labs) — hazir kopru
DIKKAT: mcphost ARSIVLENDI (calisir ama halef = `github.com/mark3labs/kit`). Model string SLASH: `ollama/ogg-qwen` (colon degil). Modelfile'da `think=false` (qwen3 thinking token tool-call parse'i bozabilir).
```bash
go install github.com/mark3labs/mcphost@latest
echo 'export PATH="$PATH:$(go env GOPATH)/bin"' >> ~/.zshrc && source ~/.zshrc
```
`~/.mcphost.yml`:
```yaml
model: "ollama/ogg-qwen"
mcpServers:
  hn:
    type: "local"
    command: ["python3", "/Users/ovguhan/Github/OGG-QWEN/hn_mcp.py"]
```
Calistir: `mcphost -m ollama/ogg-qwen --config ~/.mcphost.yml` (ya da `-p "127.0.0.1 portlarini tara" --quiet`). mcphost `tools/list` → Ollama function semasi map'ini otomatik yapar, tool_calls'i `tools/call` ile calistirir, `role:tool` ile geri besler. macOS: Go bin PATH, `brew install node uv`, ollama serve acik.

## 2. Minimal ozel kopru (~40 satir) — mcphost istemezsen
`pip install mcp ollama`. Akis: stdio_client → ClientSession.list_tools() → Ollama tools'a cevir (MCP inputSchema zaten JSON Schema, pass-through) → AsyncClient.chat(tools=) → tool_calls'ta session.call_tool() → `role:tool` ekle → max_rounds guard'li loop. (Tam iskelet research ciktisinda; `tool_name` tool-mesaji Ollama>=0.6, MCP SDK Python>=3.10.)

## 3. Kendi `hn` CLI'ini FastMCP sunucu yap (en guvenli — tam kontrol)
`pip install fastmcp`. `hn_mcp.py`: her `@mcp.tool` bir `hn <arac>` sarar, `subprocess.run([HN, *args], shell=False)` (shell-injection yok), girdi dogrulama (`ipaddress.ip_address(ip)`, metachar reddi), cikti cap (20000). Docstring = tool aciklamasi, type hint = sema. **stdio GOTCHA: tool icinde ASLA print() yapma** (stdout JSON-RPC tasir; stderr/dosyaya logla).
```python
@mcp.tool
def hn_ports(ip: str) -> str:
    """Nmap port scan of ONE host (own lab)."""
    ipaddress.ip_address(ip)                    # girdi kapisi
    return _run(["ports", ip])
```

## 4. Hazir sistem testi MCP sunuculari
| Sunucu | Stack/transport | Araclar | Auth | Air-gap |
|---|---|---|---|---|
| sistem testi-mcp (DMontgomery40, npm) | Node stdio | nmap/nikto/gobuster/nuclei/hydra | yok | **En temiz hafif** (HTTP yuzeyi yok) |
| HexStrike AI (0x4m4, v6) | Python FastMCP; HTTP :8888 + stdio bridge | 150+ (nmap/nuclei/sqlmap/ffuf/RE/cloud) | **YOK** | Guclu ama agir; :8888'i SADECE loopback+firewall |
| ramkansal/sistem testiMCP | Python stdio/Docker | 20+ (nmap/nuclei/ZAP/sqlmap) | yok | Docker+SecLists, air-gap once stage et |
Oneri: once **sistem testi-mcp** (stdio, phone-home yok); genislik icin HexStrike (loopback kilitli). En guvenli = kendi FastMCP wrapper (§3).

## 5. MCP GUVENLIK (kapilar)
- **Tool poisoning**: tool aciklamasina/metadata'ya gizli talimat (model tam aciklamayi okur, UI gostermese bile). **Prompt injection** aciklama/sema/cikti uzerinden. **Rug-pull**: temiz sunucu sonra kotu guncelleme (aciklamalar sadece connect'te guvenilir, re-check yok). **Resource URI** (file://, http://) sinir disi okuma/exfil.
- Kapilar: (a) sunucu allowlist (sadece kendi yazdigin/vet ettigin); (b) tool tanimlarini **hash-pinle**, her acilista diff, degisirse BLOCK (rug-pull); (c) resource-URI allowlist (sandbox disi file:// + tool-driven http reddet); (d) privilege separation (SSH key/.env hn_mcp CWD'de olmasin, kisitli user); (e) sema-valide cikti; (f) yikici/exfil aksiyonda server-side insan onayi; (g) 3. parti sunucuyu `mcp-watch` ile tara.

## BUILD SIRASI
1. Base dogrula (ollama serve, ogg-qwen think=false, tool-calling calisiyor — ZATEN ✓).
2. `hn_mcp.py` FastMCP wrapper (en guvenli, tam kontrol).
3. mcphost kur+config, `hn_ports(127.0.0.1)` uctan uca kanitla.
4. Ozel kopru fallback (script'lenebilir).
5. sistem testi-mcp ekle; sonra HexStrike (loopback kilitli).
6. Kilitle: hash-pin + allowlist + resource-URI + kisitli user + mcp-watch + outbound deny (yetkili subnet haric).

## NEDEN DEGERLI
MCP ile cephanelik tek standart arayuz olur → oi, mcphost VE Claude Code ayni araclari surer. qwen'in native tool-calling'i korunur; MCP ust katman.

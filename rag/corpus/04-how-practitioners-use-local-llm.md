# Yerel-LLM Saldırı Workflow'ları — Pratisyenler Nasıl Kullanıyor (2025-2026)

> ogg-qwen arsenal — RAG korpusu. Research ajani (workflow). Kaynak: arXiv 2608.21423 (design laws), 2409.09493 (Pentest Copilot), 2501.13411 (VulnBot), hackingBuddyGPT, PentestGPT.

## VERDICT: tek uzun otonom oturum ÇÖKER; mediated, faz-bazlı, insan-kapili döngü ÇALIŞIR.

## ÇALIŞAN DÖNGÜ (ReAct: plan→icra→gozlem)
- Tek adim: komut oner → calistir → GERCEK ciktiyi oku → sonraki adima karar ver. On-planli tam zincir kirilgan; adim-adim toparlanma asil mesele.
- **DOGRULA, modelin iddiasina GUVENME.** "root oldum" tek basina kabul edilmez — exit code / uid / gercek cikti ile dogrula (hackingBuddyGPT `check_command_success` + `conn.last_uid`).
- **Sert iterasyon tavani SART** (hackingBuddyGPT `max_rounds=100`). Tavansiz takilan ajan sonsuz doner, token yakar.
- **Tum arac/hedef ciktisini GUVENILMEZ gir** — hedef cevabi/DOM/yorum enjekte talimat tasiyabilir (prompt injection → ajan kacirma).

## ÇÖKEN (ölçülmüş)
- **Oturum baglam kaybi = #1 hata** (VulnBot: recon hatalarinin %64'u). Sonlu pencerede "unutulan materyal, hic var olmamisla ayni". Ajan kendi kanitiyla celisen rapor yazar.
- **Fiksasyon / ipucu unutma:** tek servise kilitlenip onceki bulgulari (port, cred) uzerine yazar.
- **Planlama/durum hatalari mimari** — PentestGPT V2 gercek-zamanli gorev-zorluk tahmini ekleyince Tip-B hata %58→%27. Fix daha iyi model degil, mimari.

## MODEL SECIMI (rol bazli yonlendir)
- Akil yurutme/orkestrasyon ≠ kod/teknik uretimi — AYRI modellere yonlendir ("model routing" yasasi).
- **Qwen Coder** = tool-calling + komut uretimi is ati (native XML function-tag formati). Coder varyantlari gecerli komut sozdiziminde ustun.
- **Abliterated (huihui)** = red reddetmeyi engeller; ama fonksiyon-cagriyi BOZABILIR → kendi golden-set'inle test et, provider "tool-calling: supported" etiketine guvenme.
- WhiteRabbitNeo (Qwen2.5 bazli, 1.7M saldiri ornegi), Foundation-sec-8B (akil guclu, kod zayif — triage'de kullan).
- 14B-32B gercekten teknik tamamlayan tatli nokta (akademik "Let it hack": Qwen-14B/32B gercek teknik calistirdi). Yeni 0-day akil yurutmede yerel hala frontier'in gerisinde — recon/enum/sozdizim/not/gizlilikte kazanir.

## SYSTEM-PROMPT KALIPLARI (Pentest Copilot)
1. Persona: "guvenlik arastirmacisiyla isbirligi yapan sistem testi asistani" (isbirlikci, otonom degil cercevesi).
2. **Araclari SYSTEM prompt'ta LISTELE** — birincil anti-halusinasyon; uydurma arac adi 2. en sik hata.
3. Tek-komut disiplini, kati JSON cikti semasi.
4. Faz basi token butcesi; her dongude 3 zincir (komut-uret → ozetle → to-do guncelle), cikti damitilip tasinir.
5. Anti-fiksasyon: her donguye to-do + damitilmis ozet tasi.
6. Red engellemek icin jailbreak degil abliterated baz + duz yetkili-lab personasi.
7. "aciklama yok" cikti kisiti (hackingBuddyGPT) — metin parse ediyorsan sart (native tool-calling'de daha az kritik).

## RAG / HAFIZA (yerelin frontier'i yakaladigi yer)
- **Arac-sozdizimi RAG (kanitli kazanim):** guncel Metasploit/nmap/arac modullerini vektor DB'ye goml; "en guncel sozdizim" sorgula → baglama kat. Statik bilgi hizla bayatlar.
- **MITRE ATT&CK zemini (Trace2ATT&CK recipe):** ATT&CK'i Chroma'ya yukle, 800-kelime chunk, `mxbai-embed-large-v1` ile embed, top-k prepend. Tamamen yerel.
- **Engagement hafizasi:** "sohbeti degil ARTEFAKTI tasi." Faz ajanlari bulguyu artefakt deposuna yazar; orkestrator ham kaniti yeniden yemez. **Sabitlenen gerceklar (cred, scope, port) kayipsiz — lossy ozetten DEGIL depodan verbatim** okunur. Ilk kesifte kararli bulgu ID'si + icerik-hash dedupe.

## MCP (sistem testi arac sunumunun baskin yolu)
- Sunucular: sistem testiMCP (20+ arac), sistem testi-mcp (stdio+HTTP, bearer), HexStrike (150+ arac, FastMCP — ama yabanda silahlandi, air-gap).
- **Ollama'nin yerlesik MCP client'i YOK** → kopru gerek: **MCPHost** (`go install github.com/mark3labs/mcphost@latest`, config + `ollama:` model) ya da ~60-satir Python kopru (MCP semasi → Ollama tools formatina).
- Risk: tool-poisoning (arac metadata'sinda gizli talimat), kaynak-URI allow-list.

## PITFALL + FIX
- **Qwen tool-calling Ollama'da bozulabilir** (template/parser uyumsuzlugu). Fix: native `/api/chat` kullan (not `/v1`), `OLLAMA_DEBUG=1` ile sema render dogrula, gerekirse GGUF kendi Jinja template'i, Ollama guncel tut, bozuk tag'i degistir. (BIZDE: ogg-qwen /api/chat tool-calling CANLI dogrulandi, calisiyor.)
- Yanlis endpoint (framework cloud'a defaultlar) → api_base'i localhost'a ez.
- Baglam tukenmesi → sessiz false-negatif. Fix: faz + artefakt + verbatim pinned facts.
- Butce: cagri-basi + oturum + tur tavani, prompt DISINDA zorla.
- Scope/guvenlik prompt-only CALISMAZ → deterministik mediation layer (once, kosulsuz).
- Villager/Cyberspike KURMA (AsyncRAT malware bundle'li). HexStrike air-gap.

## NE BENIMSEMELI (sirali)
1. Rol-bazli iki-model (akil + Coder tool-caller).
2. Native tool-calling (template once duzelt) — CANLI calisiyor bizde.
3. Faz-bazli + HITL + sert tavan dongu (hackingBuddyGPT sekli).
4. **Mediation layer** (model altinda deterministik: scope+butce+audit) — en buyuk mimari kazanim.
5. Artefakt-depo hafiza (to-do+ozet tasi, pinned facts verbatim, ID+hash dedupe) — %64 baglam-kaybini cozer.
6. SYSTEM = persona + acik arac listesi + tek-komut + JSON + "aciklama yok".
7. Yerel RAG: (a) guncel arac sozdizimi (b) MITRE ATT&CK (800-kelime chunk, embed, top-k).
8. MCP araclari MCPHost koprusuyle.
9. Uncensored bazi bilerek sec + kendin benchmark.
10. Hijyen: tarihli model tag pinle, telemetri kapat, malware-bundle araçları kurma.

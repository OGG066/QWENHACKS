# oi v2 Mimari Yol Haritası — Güvenilir Otonom Pentest Ajanı

> Research sentezi (arXiv 2608.21423 design-laws, VulnBot 2501.13411, agent-frameworkler). oi'nin bir sonraki buyuk yukseltmesi. Bu bir INSA rehberi (runtime bilgi degil).
> Tez: "model onerir, deterministik kod karar verir."

## UYGULAMA SIRASI (ilk 3 kazancin %80'i)
1. **Mediation layer** (~80 satir): her arac cagrisi deterministik `Mediator.invoke(a)`'dan gecer. Sira KATI: audit → scope (kosulsuz, `target∈D` predikati) → session butce → arg-smuggling (2. hedef gizli mi) → per-call deadline → execute → sonucu VERI olarak don (talimat DEGIL). Theorem 6: hicbir model ciktisi bunu bypass edemez. Scope/butce PROMPT'ta DEGIL kodda.
2. **Artefakt-depo hafiza** (~70 satir): #1 hatayi (baglam kaybi, recon hatalarinin %64'u) cozer. Finding{id(stable, ilk kesifte sha1), kind, target, key, data, content_hash(dedup), phase, pinned}. `render_pinned()` = scope/cred/acik-port VERBATIM her hop re-inject (lossy ozet DEGIL). `todo()` = enumere edilmemis acik portlar. Kaynak gercek = depo, sohbet degil.
3. **Verify-with-real-signals** (~40 satir): `check_command_success(tool, raw, exit)` — `success=True` SADECE buradan set edilir, modelin cumlesinden ASLA. root iddiasi → `id -u` kendin calistir. nmap → exit 0 + "Nmap done". hydra → "valid password found". Partial scan = "BOUNDED_BY_TIME" (temiz degil).
4. **Faz orkestrasyon** (~60 satir): recon→enum→teknik→post_ex→report, her faz TAZE `messages=[]` + kendi arac alt-kumesi + max_steps. Fazlar arasi SADECE damitilmis ozet + pinned (ham kanit DEGIL). Horizon'u carpar (VulnBot 5→3 faz).
5. **Iterasyon kontrolu** (~40 satir): 3 bagimsiz tavan — per-call deadline + per-session butce + hard max_rounds (ayri olc). nudge-on-empty-toolcall (2 kez bos → faz bitir). Transient'te retry+backoff; validation fail'de LOG+SKIP, pahali modele AUTO-ESCALATE ETME.
6. **Context yonetimi + loop tespiti** (~50 satir): >8000 char tool ciktisini LLM-condense (ham depoda). Budget 0.5·num_ctx asilinca en eski orta turu at (HEAD + son tool sonucu korunur), pinned'i en taze re-inject. Loop: `md5(name+args)` 20'lik pencere; 1 tekrar→WARN, 2→HALT (hard halt'i model konusarak asamaz).
7. **Prompt-injection savunmasi** (~40 satir): tool/hedef ciktisi GUVENILMEZ. (a) delimited-data zarfi + per-call RANDOM marker (sabit tag spoof edilir). (b) privilege separation: reader/extractor alt-ajan tools=[] + egress yok, sadece schema-valide JSON cikarir; planner ham tam yetkili byte'i ASLA gormez. Ollama `format=schema` structured output.

## OI'NIN ŞU ANKI DURUMU (nelerin karsiligi var)
- Loop tespiti ✓ (recent/sig), hard cap ✓ (steps<40), hata-serisi freni ✓, karmasiklik guard ✓.
- Linux kutusuci hafiza ✓ (remember/recall) — ama "artefakt-depo + stable-ID + pinned-verbatim + content-hash dedup + todo()" degil (basit append).
- Verify: SYSTEM'de "double-check/kaniti oku" prompt-seviyesi — deterministik `check_command_success` YOK.
- Mediation layer: YOK (scope/butce prompt'ta degil, hic yok — kendi lab, acik scope).
- Faz orkestrasyon: YOK (tek loop). Prompt-injection: SYSTEM uyarisi var, mimari ayrim yok.

## SONRAKI MILESTONE (oi v2) — ne zaman degerli
Patron coklu-host gercek engagement'a gecince (tek lab host degil). O zaman: mediation (scope birden cok hedefte onemli) + artefakt-depo + faz + verify. Tek-host/basit gorevde mevcut oi yeterli. RAG (kb_search) + metodoloji bilgisi (corpus) simdi uygulandi → asil akil kazanimi zaten geldi.

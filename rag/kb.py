#!/usr/bin/env python3
# kb.py — qwen3-hacker yerel RAG bilgi tabani.
# corpus/*.md (+ engagement hafizasi) -> Ollama embedding (nomic-embed-text) -> ~/.oi/kb_index.json
# Bagimlilik YOK: urllib + json + stdlib. Kucuk korpus icin saf-Python cosine yeterli.
#
# Kullanim:
#   python3 kb.py build            # indeksi (yeniden) olustur
#   python3 kb.py search "sorgu"   # test aramasi
import json, os, re, sys, glob, math, urllib.request

HOST        = os.environ.get("OI_HOST", "http://127.0.0.1:11434")
EMBED_MODEL = os.environ.get("KB_EMBED_MODEL", "nomic-embed-text")
INDEX       = os.path.expanduser("~/.oi/kb_index.json")
REPO_CORPUS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus")
EXTRA_FILES = [os.path.expanduser("~/.oi/memory/engagement.md")]  # bulgular da aranabilir
TARGET_WORDS = 280   # chunk hedef kelime
OVERLAP_LINES = 2

def _post(path, obj, timeout=600):
    data = json.dumps(obj).encode()
    req = urllib.request.Request(HOST + path, data=data, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())

def _pfx(prefix):
    # nomic-embed-text task-prefix ZORUNLU (search_document:/search_query:); arctic/bge kullanmaz.
    return prefix if "nomic" in EMBED_MODEL else ""

def embed(texts, prefix=""):
    """Ollama /api/embed — liste girer, vektor listesi doner. prefix: 'search_document: '|'search_query: '."""
    p = _pfx(prefix)
    inp = [p + t for t in texts]
    return _post("/api/embed", {"model": EMBED_MODEL, "input": inp, "keep_alive": "30m"})["embeddings"]

def ensure_model():
    try:
        tags = _post("/api/tags", {}, timeout=10) if False else None
    except Exception:
        pass
    # embed modeli yoksa cek
    try:
        embed(["test"]); return True
    except Exception:
        sys.stderr.write(f"[kb] {EMBED_MODEL} cekiliyor...\n")
        os.system(f"ollama pull {EMBED_MODEL}")
        try: embed(["test"]); return True
        except Exception as e: sys.stderr.write(f"[kb] embed model hatasi: {e}\n"); return False

def chunk_md(text, source):
    """Baslik-farkinda chunk: en yakin # / ## baslik metadata, ~TARGET_WORDS kelime pencere."""
    chunks, cur, words, heading = [], [], 0, ""
    lines = text.splitlines()
    for ln in lines:
        h = re.match(r"^#{1,3}\s+(.*)", ln)
        if h:
            if cur and words > 0:
                chunks.append((heading, "\n".join(cur).strip()))
                cur, words = cur[-OVERLAP_LINES:], 0
            heading = h.group(1).strip()
        cur.append(ln); words += len(ln.split())
        if words >= TARGET_WORDS:
            chunks.append((heading, "\n".join(cur).strip()))
            cur, words = cur[-OVERLAP_LINES:], 0
    if cur and "\n".join(cur).strip():
        chunks.append((heading, "\n".join(cur).strip()))
    out = []
    for hd, body in chunks:
        if len(body.split()) < 8:   # cok kisa parcayi atla
            continue
        out.append({"source": os.path.basename(source), "heading": hd, "text": body})
    return out

def gather():
    files = sorted(glob.glob(os.path.join(REPO_CORPUS, "*.md"))) + [f for f in EXTRA_FILES if os.path.exists(f)]
    allc = []
    for f in files:
        try:
            allc += chunk_md(open(f, encoding="utf-8").read(), f)
        except Exception as e:
            sys.stderr.write(f"[kb] {f} okunamadi: {e}\n")
    return allc

def build():
    if not ensure_model():
        sys.exit("[kb] embed model yok, durduruldu")
    chunks = gather()
    if not chunks:
        sys.exit("[kb] corpus bos")
    sys.stderr.write(f"[kb] {len(chunks)} chunk embed ediliyor ({EMBED_MODEL})...\n")
    vecs = []
    B = 16
    for i in range(0, len(chunks), B):
        batch = [c["text"] for c in chunks[i:i+B]]
        vecs += embed(batch, "search_document: ")
        sys.stderr.write(f"\r[kb] {min(i+B,len(chunks))}/{len(chunks)}"); sys.stderr.flush()
    sys.stderr.write("\n")
    for c, v in zip(chunks, vecs):
        c["vec"] = v
    os.makedirs(os.path.dirname(INDEX), exist_ok=True)
    tmp = INDEX + ".tmp"
    json.dump({"model": EMBED_MODEL, "dim": len(vecs[0]), "chunks": chunks}, open(tmp, "w"))
    os.replace(tmp, INDEX)
    print(f"[kb] BITTI: {len(chunks)} chunk -> {INDEX} (dim {len(vecs[0])})")

def _cos(a, b):
    s = sum(x*y for x, y in zip(a, b))
    na = math.sqrt(sum(x*x for x in a)); nb = math.sqrt(sum(y*y for y in b))
    return s/(na*nb) if na and nb else 0.0

def search(query, k=4, min_score=0.0):
    if not os.path.exists(INDEX):
        return []
    idx = json.load(open(INDEX))
    qv = embed([query], "search_query: ")[0]
    scored = [(_cos(qv, c["vec"]), c) for c in idx["chunks"]]
    scored.sort(key=lambda x: x[0], reverse=True)
    return [(s, c) for s, c in scored[:k] if s >= min_score]

def search_text(query, k=4):
    hits = search(query, k)
    if not hits:
        return "[bilgi tabani bos ya da olusturulmadi — 'python3 kb.py build']"
    out = []
    for s, c in hits:
        out.append(f"[{c['source']} · {c['heading']} · {s:.2f}]\n{c['text']}")
    return "\n\n---\n\n".join(out)

if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "build":
        build()
    elif len(sys.argv) >= 3 and sys.argv[1] == "search":
        print(search_text(" ".join(sys.argv[2:])))
    else:
        print("kullanim: kb.py build | kb.py search <sorgu>")

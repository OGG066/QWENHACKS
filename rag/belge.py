#!/usr/bin/env python3
# belge.py — Patron'un KENDI belgelerinde cevrimdisi anlamsal arama (qwen / oi araci).
#   ders   : OVGUHAN DERSLER/OZETLER altindaki ozet PDF'leri (sayfa sayfa)
#   hafiza : Claude'un Patron hakkindaki hafizasi (CLAUDE.md + memory/*.md) -> Patron'u, projelerini, kurallarini bilir
# Embedding: Ollama bge-m3 (cok dilli, Turkce iyi). Bagimlilik YOK (stdlib + pdftotext). Artimli: degismeyen dosya yeniden islenmez.
#
#   python3 belge.py build [ders|hafiza]      # indeksi kur/guncelle (varsayilan: ikisi)
#   python3 belge.py search ders "sorgu"      # ara
import array, base64, glob, json, math, os, re, subprocess, sys, time, urllib.request

HOST = os.environ.get("OI_HOST", "http://127.0.0.1:11434")
EMBED = os.environ.get("BELGE_EMBED_MODEL", "bge-m3")
HOME = os.path.expanduser("~")
IDX_DIR = os.path.join(HOME, ".oi", "belge")
OZETLER = os.environ.get("BELGE_OZETLER", os.path.join(
    HOME, "Library/Mobile Documents/com~apple~CloudDocs/OKUL IPAD/ATLAS/ÖVGÜHAN DERSLER/ÖZETLER"))

def sources(col):
    if col == "ders":
        return sorted(glob.glob(os.path.join(OZETLER, "**", "*.pdf"), recursive=True))
    if col == "hafiza":
        fs = [os.path.join(HOME, ".claude", "CLAUDE.md")]
        fs += sorted(glob.glob(os.path.join(HOME, ".claude", "projects", "*", "memory", "*.md")))
        fs += [os.path.join(HOME, ".tutor", "ogrenci.md")]
        return [f for f in fs if os.path.isfile(f)]
    raise SystemExit(f"bilinmeyen koleksiyon: {col}")

def _post(path, obj, timeout=900):
    req = urllib.request.Request(HOST + path, data=json.dumps(obj).encode(), headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())

def embed(texts):
    out = []
    for i in range(0, len(texts), 32):
        out += _post("/api/embed", {"model": EMBED, "input": texts[i:i + 32], "keep_alive": "5m"})["embeddings"]
    return out

def _norm(v):
    n = math.sqrt(sum(x * x for x in v)) or 1.0
    return [x / n for x in v]

def _pack(v): return base64.b64encode(array.array("f", _norm(v)).tobytes()).decode()
def _unpack(s): a = array.array("f"); a.frombytes(base64.b64decode(s)); return a

def _chunks(text, words=220, overlap=40):
    w = text.split()
    if len(w) <= words: return [" ".join(w)] if w else []
    return [" ".join(w[i:i + words]) for i in range(0, len(w) - overlap, words - overlap)]

def extract(col, f):
    """[(konum, metin)] — PDF'te sayfa no, md'de baslik."""
    if col == "ders":
        try:
            n = int(re.search(r"Pages:\s+(\d+)", subprocess.run(["pdfinfo", f], capture_output=True, text=True, timeout=60).stdout).group(1))
        except Exception:
            n = 0
        txt = subprocess.run(["pdftotext", "-layout", f, "-"], capture_output=True, text=True, timeout=300).stdout
        pages = txt.split("\f") if txt else []
        out = []
        for i, p in enumerate(pages[:n or len(pages)], 1):
            p = re.sub(r"[ \t]+", " ", p).strip()
            for c in _chunks(p):
                if len(c) > 40: out.append((f"s.{i}", c))
        return out
    t = open(f, encoding="utf-8", errors="replace").read()
    out, head = [], os.path.basename(f)
    for sec in re.split(r"\n(?=#{1,3} )", t):
        h = sec.strip().split("\n", 1)[0][:80] if sec.strip().startswith("#") else head
        for c in _chunks(sec, 180, 30):
            if len(c) > 30: out.append((h, c))
    return out

def load(col):
    p = os.path.join(IDX_DIR, col + ".json")
    if not os.path.exists(p): return {"files": {}}
    return json.load(open(p))

def build(col):
    os.makedirs(IDX_DIR, exist_ok=True)
    idx = load(col); old = idx["files"]; new = {}; srcs = sources(col); done = 0
    for f in srcs:
        st = os.stat(f); sig = f"{st.st_size}:{int(st.st_mtime)}"
        if f in old and old[f]["sig"] == sig:
            new[f] = old[f]; continue
        parts = extract(col, f)
        vecs = embed([f"{os.path.basename(f)} — {c}" for _, c in parts]) if parts else []
        new[f] = {"sig": sig, "chunks": [{"loc": l, "text": c, "v": _pack(v)} for (l, c), v in zip(parts, vecs)]}
        done += 1
        print(f"  + {os.path.relpath(f, OZETLER) if col == 'ders' else os.path.basename(f)} ({len(parts)} parca)", flush=True)
    idx = {"files": new, "built": time.strftime("%Y-%m-%d %H:%M"), "model": EMBED}
    tmp = os.path.join(IDX_DIR, col + ".json.tmp")
    json.dump(idx, open(tmp, "w"), ensure_ascii=False)
    os.replace(tmp, os.path.join(IDX_DIR, col + ".json"))
    print(f"[{col}] {len(new)} dosya ({done} yeni/degisen), {sum(len(x['chunks']) for x in new.values())} parca")

def search(col, q, k=6):
    idx = load(col)
    if not idx["files"]:
        return f"[{col} indeksi yok — 'python3 belge.py build {col}' calistir]"
    qv = array.array("f", _norm(embed([q])[0]))
    scored = []
    for f, d in idx["files"].items():
        for c in d["chunks"]:
            v = _unpack(c["v"])
            scored.append((sum(a * b for a, b in zip(qv, v)), f, c))
    scored.sort(key=lambda x: -x[0])
    # kelime eslesmesi de olan sonuclari biraz one al (ozel terimler: 'radikuler', 'odontoblast'...)
    terms = [t for t in re.findall(r"\w{4,}", q.lower())]
    best = sorted(scored[:40], key=lambda x: -(x[0] + 0.03 * sum(t in x[2]["text"].lower() for t in terms)))[:k]
    out = []
    for s, f, c in best:
        name = os.path.relpath(f, OZETLER) if col == "ders" else f.replace(HOME, "~")
        out.append(f"[{s:.2f}] {name} ({c['loc']})\n{c['text'][:900]}")
    return "\n\n".join(out)

if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] not in ("build", "search"):
        print(__doc__ or "kullanim: belge.py build [ders|hafiza] | belge.py search <ders|hafiza> 'sorgu'"); sys.exit(1)
    if a[0] == "build":
        for c in (a[1:] or ["hafiza", "ders"]): build(c)
    else:
        print(search(a[1], " ".join(a[2:])))

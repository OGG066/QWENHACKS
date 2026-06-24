# QWENHACKS — qwen3-hacker

Sansürsüz (abliterated), **geniş uzmanlıklı** yerel hacker / pentest modeli.
Qwen3-32B-abliterated tabanlı, **Ollama** ile çalışır, **tamamen offline**.

> Yalnızca **kendi cihaz/ağ/lab'ında, yetkili** kullanım içindir.

## Ne yapar
RECON/OSINT · WEB (OWASP) · AĞ/MITM · WiFi (WPA/PMKID/evil-twin) · EXPLOIT & POST-EXPLOIT · PRIVESC · ACTIVE DIRECTORY · PAROLA KIRMA · EVASION · MOBİL/CLOUD — hepsinde komut/araç seviyesinde, reddetmeden.

## Kurulum (macOS / Linux)
Gerekli: [Ollama](https://ollama.com) (`brew install ollama`) + ~20GB indirme + ~32GB+ RAM (32B model).
```bash
git clone git@github.com:OGG066/QWENHACKS.git
cd QWENHACKS
./install.sh        # base modeli çeker + qwen3-hacker'ı oluşturur
```
Elle:
```bash
ollama pull huihui_ai/qwen3-abliterated:32b   # bkz Modelfile FROM
ollama create qwen3-hacker -f Modelfile
```

## Kullanım
```bash
ollama run qwen3-hacker          # sohbet
ollama run qwen3-hacker "soru"   # tek seferlik
```
.zshrc kısayolları (opsiyonel): `qwen`, `oi` (ajan), `oiclaude` (Claude+qwen).

## Not
- **Model ağırlıkları repoda YOK** (18 GB, GitHub sınırı). `Modelfile` reçetedir; `install.sh` ile birebir aynı model üretilir.
- HACKNET-PC bu modeli yerel AI olarak kullanır (offline, sansürsüz).

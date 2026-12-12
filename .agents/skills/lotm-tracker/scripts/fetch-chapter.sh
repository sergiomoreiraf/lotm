#!/usr/bin/env bash
# fetch-chapter.sh — Baixa um capítulo e imprime só o texto limpo (título,
# narrativa e notas de rodapé/tradutor). O HTML nunca chega ao contexto.
#
# ACOPLADO AO DOMÍNIO centralnovel.com: se o site mudar, revise este script.
#
# Cache: o texto limpo fica em ${LOTM_CACHE:-<vault>/.agents/tmp/cache}/capitulo-<n>.txt
# (fora do Git, transitório); chapter-entities.sh lê dali. O tracker apaga com
# `fetch-chapter.sh --clean <n>` ao fim do capítulo.
#
# Título: vem do bloco `cat-series` da página, normalizado para nome de nota
# (sem caracteres proibidos no Obsidian, maiúsculas de título em português).
# Sem esse bloco, o título é "Sem Título" e um aviso vai para stderr.
#
# Uso:    fetch-chapter.sh <numero>
#         fetch-chapter.sh --clean <numero>
# Saída:  stdout = "# Capítulo <n> - <Título>" + texto; erros em stderr.
# Código: 0 = ok, 1 = capítulo não encontrado ou página fora do padrão, 2 = uso.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../../../.." && pwd)}"
CACHE_DIR="${LOTM_CACHE:-$VAULT/.agents/tmp/cache}"

CLEAN=0
if [ "${1:-}" = "--clean" ]; then
  CLEAN=1
  shift
fi
N="${1:-}"
if ! [[ "$N" =~ ^[0-9]+$ ]]; then
  echo "uso: fetch-chapter.sh [--clean] <numero>" >&2
  exit 2
fi
N=$((10#$N))
BASE="https://centralnovel.com/lord-of-mysteries-capitulo-$N"
CACHE="$CACHE_DIR/capitulo-$N.txt"
if [ "$CLEAN" = "1" ]; then
  if [ -f "$CACHE" ] || [ -f "$CACHE.part" ]; then
    rm -f "$CACHE" "$CACHE.part"
    echo "cache removido: capitulo-$N"
  else
    echo "nada a limpar: capitulo-$N"
  fi
  exit 0
fi
if [ -s "$CACHE" ] && head -1 "$CACHE" | grep -Eq '^# Capítulo [0-9]+ - .+'; then
  cat "$CACHE"
  exit 0
fi
mkdir -p "$CACHE_DIR"
TMP="$(mktemp)"
trap 'rm -f "$TMP" "$CACHE.part"' EXIT

ok=0
for url in "$BASE/" "$BASE"; do
  code="$(curl -sL -m 30 -A 'Mozilla/5.0' -o "$TMP" -w '%{http_code}' "$url" || true)"
  if [ "$code" = "200" ]; then ok=1; break; fi
done
if [ "$ok" != "1" ]; then
  echo "capítulo $N não encontrado (HTTP $code)" >&2
  exit 1
fi

python3 - "$TMP" "$N" > "$CACHE.part" <<'PY'
import html
import re
import sys
from html.parser import HTMLParser

path, num = sys.argv[1], int(sys.argv[2])
raw = open(path, encoding="utf-8", errors="ignore").read()


class Extractor(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.depth = 0          # profundidade de <div> dentro de .epcontent
        self.inside = False
        self.skip = 0           # dentro de script/style
        self.parts = []
        self.in_h1 = False
        self.title = []
        self.in_cat = False
        self.cat = []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "h1" and "entry-title" in (a.get("class") or ""):
            self.in_h1 = True
        if tag == "div" and "cat-series" in (a.get("class") or "").split():
            self.in_cat = True
        if not self.inside:
            if tag == "div" and "epcontent" in (a.get("class") or "").split():
                self.inside, self.depth = True, 1
            return
        if tag == "div":
            self.depth += 1
        elif tag in ("script", "style"):
            self.skip += 1
        elif tag == "br":
            self.parts.append("\n")
        elif tag == "hr":
            self.parts.append("\n\n---\n\n")
        elif tag in ("p", "h2", "h3", "h4"):
            self.parts.append("\n\n")
        elif tag in ("em", "i"):
            self.parts.append("_")
        elif tag in ("strong", "b"):
            self.parts.append("**")

    def handle_endtag(self, tag):
        if tag == "h1":
            self.in_h1 = False
        if tag == "div":
            self.in_cat = False
        if not self.inside:
            return
        if tag == "div":
            self.depth -= 1
            if self.depth == 0:
                self.inside = False
        elif tag in ("script", "style"):
            self.skip -= 1
        elif tag in ("em", "i"):
            self.parts.append("_")
        elif tag in ("strong", "b"):
            self.parts.append("**")

    def handle_data(self, data):
        if self.in_h1:
            self.title.append(data)
        if self.in_cat:
            self.cat.append(data)
        if self.inside and not self.skip:
            self.parts.append(data)


p = Extractor()
p.feed(raw)
title = re.sub(r"\s+", " ", "".join(p.title)).strip()
text = "".join(p.parts)
text = text.replace("\xa0", " ")
text = re.sub(r"[ \t]*\[↩\]", "", text)          # âncoras de retorno das notas
text = re.sub(r"[ \t]+\n", "\n", text)
text = re.sub(r"\n{3,}", "\n\n", text).strip()

if not title or len(text) < 800:
    print("página fora do padrão esperado (título ou texto ausente/curto)", file=sys.stderr)
    sys.exit(1)
m = re.search(r"Cap[ií]tulo\s+(\d+)", title)
if not m or int(m.group(1)) != num:
    print(f"título não confere com o capítulo {num}: {title!r}", file=sys.stderr)
    sys.exit(1)

MINUSCULAS = {"a", "o", "as", "os", "de", "da", "do", "das", "dos", "e", "em", "no", "na",
              "nos", "nas", "por", "para", "com", "ao", "à", "ou", "pelo", "pela"}


def titulo_de_nota(bruto):
    """Título do site -> nome de nota: sem caracteres proibidos, maiúsculas de título."""
    s = re.sub(r"[“”\"«»]", "", bruto)
    s = re.sub(r"[:\\/<>|*?#^\[\]]", " ", s)
    s = re.sub(r"\s+", " ", s).strip(" .")
    palavras = []
    for i, w in enumerate(s.split(" ")):
        if w.islower() and (i == 0 or w not in MINUSCULAS):
            w = "-".join(p[:1].upper() + p[1:] for p in w.split("-"))
        palavras.append(w)
    return " ".join(palavras)


nome = titulo_de_nota(re.sub(r"\s+", " ", "".join(p.cat)).strip())
if not nome:
    print(f"aviso: capítulo {num} sem título na página; usando 'Sem Título'", file=sys.stderr)
    nome = "Sem Título"
print(f"# Capítulo {num} - {nome}\n\n{text}")
PY
rc=$?
if [ "$rc" -ne 0 ]; then
  exit "$rc"
fi
mv "$CACHE.part" "$CACHE"
cat "$CACHE"

#!/usr/bin/env bash
# find-note.sh — Resolve o caminho de uma ou mais notas por nome de arquivo ou alias.
#
# Busca determinística (sem grep de menções, sem listar diretórios): só o
# resultado entra no contexto. Aceita vários nomes numa única chamada.
#
# Uso:
#   find-note.sh "Nelson" "O Imperador" "Lyon"
#
# Saída, uma linha por nota encontrada:
#   <termo> => <caminho> [tags] ¶N   (via alias "X": link [[Real|X]])
# ¶N = parágrafos em "## Evolução narrativa" (só quando a seção existe).
# Termo sem nota: "<termo> => NAO ENCONTRADA".
# Código de saída: 0 = todos encontrados, 1 = algum não existe, 2 = uso.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

if [ "$#" -eq 0 ] || [ -z "${1:-}" ]; then
  echo 'uso: find-note.sh "<nome|alias>" ["<nome|alias>" ...]' >&2
  exit 2
fi

python3 - "$VAULT" "$@" <<'PY'
import os
import re
import sys
import unicodedata

VAULT, TERMS = sys.argv[1], sys.argv[2:]
SKIP_DIRS = {".git", ".obsidian", ".agents"}
MAX_PARTIAL = 5


def norm(text):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return text.casefold().strip()


def stem(text):
    return " ".join(w[:-1] if len(w) > 3 and w.endswith("s") else w for w in norm(text).split())


def front_of(text):
    return text[3:text.find("\n---", 3)] if text.startswith("---") else ""


def parse_list(front, key):
    items, active = [], False
    for line in front.split("\n"):
        if line.startswith(key + ":"):
            inline = line.split(":", 1)[1].strip()
            if inline.startswith("[") and inline.endswith("]"):
                items += [x.strip().strip("\"'") for x in inline.strip("[]").split(",")]
            active = True
        elif active and line.strip().startswith("-"):
            items.append(line.split("-", 1)[1].strip().strip("\"'").split(" #")[0].strip())
        elif active and line.strip() and not line.startswith((" ", "\t")):
            active = False
    return [i for i in items if i]


def paragraphs(text):
    m = re.search(r"^## Evolução narrativa\s*$(.*?)(?=^## |\Z)", text, re.S | re.M)
    if not m:
        return None
    parts = [p.strip() for p in re.split(r"\n\s*\n", m.group(1)) if p.strip()]
    return len([p for p in parts if not p.startswith("###")])


entries = []
for dirpath, dirnames, filenames in os.walk(VAULT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for name in filenames:
        if not name.endswith(".md") or name.startswith("."):
            continue
        path = os.path.join(dirpath, name)
        with open(path, encoding="utf-8", errors="ignore") as h:
            text = h.read()
        front = front_of(text)
        entries.append({
            "rel": os.path.relpath(path, VAULT),
            "base": os.path.splitext(name)[0],
            "aliases": parse_list(front, "aliases"),
            "tags": parse_list(front, "tags"),
            "para": paragraphs(text),
        })


def describe(e, alias=None):
    out = f"{e['rel']} [{', '.join(e['tags'])}]"
    if e["para"] is not None:
        out += f" ¶{e['para']}"
    if alias:
        out += f'   (via alias "{alias}": link [[{e["base"]}|{alias}]])'
    return out


missing = 0
for term in TERMS:
    needle, stemmed = norm(term), stem(term)
    exact = [(e, None) for e in entries if norm(e["base"]) == needle]
    by_alias = [(e, a) for e in entries for a in e["aliases"] if norm(a) == needle]
    partial = [(e, None) for e in entries
               if needle and (needle in norm(e["base"]) or any(needle in norm(a) for a in e["aliases"]))]
    by_stem = [(e, None) for e in entries
               if stemmed and (stemmed in stem(e["base"]) or any(stemmed in stem(a) for a in e["aliases"]))]
    partial.sort(key=lambda h: len(h[0]["base"]))
    by_stem.sort(key=lambda h: len(h[0]["base"]))
    hits = exact or by_alias or partial or by_stem
    if not hits:
        print(f"{term} => NAO ENCONTRADA")
        missing += 1
        continue
    shown = hits if (exact or by_alias) else hits[:MAX_PARTIAL]
    for e, alias in shown:
        print(f"{term} => {describe(e, alias)}")
    if len(shown) < len(hits):
        print(f"{term} => ... e mais {len(hits) - len(shown)} correspondências parciais")
sys.exit(1 if missing else 0)
PY

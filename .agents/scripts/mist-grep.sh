#!/usr/bin/env bash
# mist-grep.sh — Devolve só as linhas de misterios.md que citam as entidades dadas.
#
# Substitui N greps (e a leitura do arquivo inteiro) por uma chamada. A busca
# ignora acentos e caixa; cada linha vem com número e a seção H2 a que pertence.
#
# Uso:    mist-grep.sh "Napoleão Bonaparte" "Horatio Nelson"
# Saída:  L<n> [<seção>] <linha>      (sem resultado: "nenhuma menção")
# Código: 0 = ok, 2 = uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
[ "$#" -ge 1 ] || { echo 'uso: mist-grep.sh "<nome>" ["<nome>" ...]' >&2; exit 2; }

python3 - "$VAULT/misterios.md" "$@" <<'PY'
import sys, unicodedata

def norm(t):
    t = unicodedata.normalize("NFKD", t)
    return "".join(c for c in t if not unicodedata.combining(c)).casefold()

path, terms = sys.argv[1], [norm(t) for t in sys.argv[2:] if t.strip()]
section, found = "", False
for n, line in enumerate(open(path, encoding="utf-8").read().split("\n"), start=1):
    if line.startswith("## "):
        section = line[3:].strip()
        continue
    if line.startswith("- ") and any(t in norm(line) for t in terms):
        print(f"L{n} [{section}] {line}")
        found = True
if not found:
    print("nenhuma menção")
PY

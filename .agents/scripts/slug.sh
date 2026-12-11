#!/usr/bin/env bash
# slug.sh — Calcula o slug da pasta de um personagem MOC a partir do título.
# Mesma regra do validate.sh: sem acentos, minúsculas, não alfanuméricos viram "-".
#
# Uso:    slug.sh "Napoleão Bonaparte"   ->  napoleao-bonaparte
# Código: 0 = ok, 2 = uso.
set -uo pipefail
[ -n "${1:-}" ] || { echo 'uso: slug.sh "<título>"' >&2; exit 2; }
python3 - "$1" <<'PY'
import re, sys, unicodedata
t = unicodedata.normalize("NFKD", sys.argv[1])
t = "".join(c for c in t if not unicodedata.combining(c)).casefold()
print(re.sub(r"[^a-z0-9]+", "-", t).strip("-"))
PY

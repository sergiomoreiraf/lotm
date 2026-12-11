#!/usr/bin/env bash
# tags.sh — Consulta pontual à taxonomia de tags (references/tags.md do tracker).
#
# Uso:
#   tags.sh              # lista só os nomes das tags
#   tags.sh local        # linhas (tag | descrição | exclusiva) com o prefixo
# Código: 0 = ok, 1 = prefixo sem resultado, 2 = erro.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOC="$SCRIPT_DIR/../skills/lotm-tracker/references/tags.md"
[ -f "$DOC" ] || { echo "tags.md ausente: $DOC" >&2; exit 2; }

python3 - "$DOC" "${1:-}" <<'PY'
import re, sys
doc, prefix = sys.argv[1], sys.argv[2].lstrip("#")
rows = re.findall(r"^\|\s*`#([^`]+)`\s*\|(.*)$", open(doc, encoding="utf-8").read(), re.M)
if not prefix:
    print("\n".join(t for t, _ in rows)); sys.exit(0)
sel = [(t, r) for t, r in rows if t.startswith(prefix)]
for t, r in sel:
    print(f"#{t} |{r}")
sys.exit(0 if sel else 1)
PY

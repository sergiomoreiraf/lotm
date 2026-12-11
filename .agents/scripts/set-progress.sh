#!/usr/bin/env bash
# set-progress.sh — Atualiza a linha "Último Capítulo Processado" de progresso.md.
#
# Só reescreve essa linha. Recusa pular capítulos: o número precisa ser o
# atual + 1 (use --force para corrigir manualmente).
#
# Uso:    set-progress.sh <numero> "<título do capítulo>" [--force]
# Código: 0 = ok, 1 = recusado, 2 = uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
[ "$#" -ge 2 ] || { echo 'uso: set-progress.sh <numero> "<título>" [--force]' >&2; exit 2; }

python3 - "$VAULT/progresso.md" "$1" "$2" "${3:-}" <<'PY'
import re, sys
path, num, title, force = sys.argv[1], sys.argv[2], sys.argv[3].strip(), sys.argv[4] == "--force"
if not num.isdigit() or not title:
    print("número inválido ou título vazio", file=sys.stderr); sys.exit(2)
num = int(num)
text = open(path, encoding="utf-8").read()
pat = re.compile(r"^(- \*\*Último Capítulo Processado:\*\* )Cap[ií]tulo\s+(\d+).*$", re.M)
m = pat.search(text)
if not m:
    print("linha 'Último Capítulo Processado' não encontrada", file=sys.stderr); sys.exit(1)
atual = int(m.group(2))
if num != atual + 1 and not force:
    print(f"recusado: atual é {atual}, esperado {atual + 1} (use --force)", file=sys.stderr); sys.exit(1)
text = pat.sub(lambda _m: f"{_m.group(1)}Capítulo {num} - {title}", text, count=1)
open(path, "w", encoding="utf-8").write(text)
print(f"progresso: Capítulo {num} - {title}")
PY

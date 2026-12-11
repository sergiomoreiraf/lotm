#!/usr/bin/env bash
# set-progress.sh — Atualiza a linha "Último Capítulo Processado" de progresso.md.
#
# Só reescreve essa linha. Recusa pular capítulos: o número precisa ser o
# atual + 1 (use --force para corrigir manualmente). Se progresso.md não
# existe, só o capítulo 1 o cria.
#
# Uso:    set-progress.sh <numero> [--force]
#         (o título vem de chapter-title.sh; "<título>" explícito ainda é aceito)
# Código: 0 = ok, 1 = recusado, 2 = uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
[ "$#" -ge 1 ] || { echo 'uso: set-progress.sh <numero> [--force]' >&2; exit 2; }
NUM="$1"; TITULO=""; FORCE=""
shift
for a in "$@"; do
  if [ "$a" = "--force" ]; then FORCE="--force"; else TITULO="$a"; fi
done
if [ -z "$TITULO" ]; then
  TITULO="$("$SCRIPT_DIR/chapter-title.sh" "$NUM")" || { echo "título do capítulo $NUM indisponível" >&2; exit 1; }
fi

python3 - "$VAULT/progresso.md" "$NUM" "$TITULO" "$FORCE" <<'PY'
import re, sys
path, num, title, force = sys.argv[1], sys.argv[2], sys.argv[3].strip(), sys.argv[4] == "--force"
if not num.isdigit() or not title:
    print("número inválido ou título vazio", file=sys.stderr); sys.exit(2)
num = int(num)
import os
if not os.path.exists(path):
    if num != 1 and not force:
        print("progresso.md não existe: só o capítulo 1 o cria (use --force)", file=sys.stderr); sys.exit(1)
    text = ("---\ntags:\n  - meta/progresso\n---\n\n# Progresso de Leitura: Lord of the Mysteries\n\n"
            "- **Último Capítulo Processado:** Capítulo 0 - início\n")
else:
    text = open(path, encoding="utf-8").read()
pat = re.compile(r"^(- \*\*Último Capítulo Processado:\*\* )Cap[ií]tulo\s+(\d+).*$", re.M)
m = pat.search(text)
if not m:
    print("linha 'Último Capítulo Processado' não encontrada", file=sys.stderr); sys.exit(1)
atual = int(m.group(2))
if num != atual + 1 and not force and not (atual == 0 and num == 1):
    print(f"recusado: atual é {atual}, esperado {atual + 1} (use --force)", file=sys.stderr); sys.exit(1)
text = pat.sub(lambda _m: f"{_m.group(1)}Capítulo {num} - {title}", text, count=1)
open(path, "w", encoding="utf-8").write(text)
print(f"progresso: Capítulo {num} - {title}")
PY

#!/usr/bin/env bash
# read-note.sh — Lê uma nota inteira, exceto `## Evolução narrativa` quando ela
# é longa (mais de LOTM_LEITURA_LIMIAR parágrafos ou LOTM_LEITURA_PALAVRAS
# palavras): nesse caso mostra só os últimos LOTM_LEITURA_TAIL parágrafos (o
# merge é sempre no fim). As demais seções saem inteiras.
#
# Nota acima do teto de palavras (limits.sh): imprime um aviso para condensar ou
# dividir no merge. O aviso não altera a nota.
#
# Uso:
#   read-note.sh "<nome|alias|caminho>"            # trunca acima do limiar (limits.sh)
#   read-note.sh "<nome>" --tail N                 # mantém os N últimos parágrafos
#   read-note.sh "<nome>" --full                   # nota inteira
#
# O corte avisa quantos parágrafos foram omitidos e lista os H3 omitidos.
# Código: 0 = ok, 1 = não encontrada ou ambígua, 2 = uso.
set -uo pipefail
export PYTHONDONTWRITEBYTECODE=1
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
. "$SCRIPT_DIR/limits.sh"

TERM_="${1:-}"
[ -n "$TERM_" ] || { echo 'uso: read-note.sh "<nome|alias|caminho>" [--tail N | --full]' >&2; exit 2; }
MODE="${2:-}"; TAIL="$LOTM_LEITURA_TAIL"
case "$MODE" in
  "") ;;
  --full) ;;
  --tail)
    TAIL="${3:-}"
    case "$TAIL" in ''|*[!0-9]*|0) echo "--tail exige inteiro >= 1" >&2; exit 2 ;; esac
    ;;
  *) echo "argumento desconhecido: $MODE" >&2; exit 2 ;;
esac

PYTHONPATH="$SCRIPT_DIR" python3 - "$VAULT" "$TERM_" "$MODE" "$TAIL" <<'PY'
import os
import sys

from _vault import count_paragraphs, evo_blocks, evo_words, is_heading, read, resolve, teto_palavras

vault, term, mode, tail = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
LIMIAR = int(os.environ["LOTM_LEITURA_LIMIAR"])
LIMIAR_PAL = int(os.environ["LOTM_LEITURA_PALAVRAS"])

hits = resolve(vault, term)
if not hits:
    print(f"NAO ENCONTRADA: {term}", file=sys.stderr)
    sys.exit(1)
if len(hits) > 1:
    print("AMBIGUA — use o caminho:", file=sys.stderr)
    for h in hits:
        print(f"  {h}", file=sys.stderr)
    sys.exit(1)

rel = hits[0]
text = read(os.path.join(vault, rel))
n = count_paragraphs(text)
palavras = evo_words(text)
total = len(text.split())
TETO = teto_palavras(text)
print(f"<!-- {rel} -->")
if total > TETO:
    print(
        f"[aviso: nota com {total} palavras (teto {TETO}, limits.sh); "
        "registre para a manutenção (não condensar no capítulo)]"
    )
if mode == "--full" or n is None:
    print(text.rstrip("\n"))
    sys.exit(0)

# `--tail N` explícito manda no N; o modo padrão usa o limiar de parágrafos.
# Em ambos, uma seção acima do teto de palavras também é cortada.
longa = n > (tail if mode == "--tail" else max(LIMIAR, tail)) or palavras > LIMIAR_PAL
if not longa or n <= tail:
    print(text.rstrip("\n"))
    sys.exit(0)

ini, fim, blocos = evo_blocks(text)
idx_par = [i for i, b in enumerate(blocos) if not is_heading(b)]
primeiro_mantido = idx_par[-tail]
omitidos = idx_par[:-tail]
h3_omitidos = [b.strip() for b in blocos[:primeiro_mantido] if is_heading(b)]
# mantém o H3 imediatamente anterior ao primeiro parágrafo mantido
inicio_mantido = primeiro_mantido
if primeiro_mantido > 0 and is_heading(blocos[primeiro_mantido - 1]):
    inicio_mantido = primeiro_mantido - 1
    h3_omitidos = [h for h in h3_omitidos if h != blocos[inicio_mantido].strip()]
aviso = f"[... {len(omitidos)} de {n} parágrafos anteriores omitidos; use --full para lê-los"
if h3_omitidos:
    aviso += "; subseções omitidas: " + ", ".join(h.lstrip("# ").strip() for h in h3_omitidos)
aviso += "]"

print(text[:ini].rstrip("\n") + "\n")
print(aviso + "\n")
print("\n\n".join(blocos[inicio_mantido:]))
resto = text[fim:].strip("\n")
if resto:
    print("\n" + resto)
PY

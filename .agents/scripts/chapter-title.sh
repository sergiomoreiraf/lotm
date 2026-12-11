#!/usr/bin/env bash
# chapter-title.sh — Imprime só o título de um capítulo, já normalizado como
# nome de nota (vem de fetch-chapter.sh, com cache). Usado por new-note.sh
# (resumo) e set-progress.sh, para o título nunca ser digitado à mão.
#
# Uso:    chapter-title.sh <numero>
# Código: 0 = ok, 1 = capítulo indisponível, 2 = uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
N="${1:-}"
[[ "$N" =~ ^[0-9]+$ ]] || { echo "uso: chapter-title.sh <numero>" >&2; exit 2; }
LINE="$("$SCRIPT_DIR/../skills/lotm-tracker/scripts/fetch-chapter.sh" "$N" | head -1)" || exit 1
printf '%s\n' "${LINE#\# Capítulo * - }"

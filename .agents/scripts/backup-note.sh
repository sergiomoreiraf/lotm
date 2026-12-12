#!/usr/bin/env bash
# backup-note.sh — Copia uma nota para .agents/tmp/backups/ antes de uma
# reescrita destrutiva (lotm-promoter). O arquivo fica fora do Git.
#
# Uso:    backup-note.sh "<caminho relativo ao cofre>"
# Saída:  caminho absoluto do backup criado.
# Código: 0 = ok, 1 = nota não encontrada, 2 = uso.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
REL="${1:-}"
[ -n "$REL" ] || { echo 'uso: backup-note.sh "<caminho relativo ao cofre>"' >&2; exit 2; }

SRC="$VAULT/$REL"
[ -f "$SRC" ] || { echo "nota não encontrada: $REL" >&2; exit 1; }

DEST_DIR="$VAULT/.agents/tmp/backups"
mkdir -p "$DEST_DIR" || { echo "não foi possível criar $DEST_DIR" >&2; exit 1; }

STAMP="$(date +%Y%m%d-%H%M%S)"
SAFE="$(printf '%s' "$REL" | tr '/' '_')"
DEST="$DEST_DIR/$STAMP-$SAFE"
cp -p "$SRC" "$DEST" || { echo "falha ao copiar $REL" >&2; exit 1; }

printf '%s\n' "$DEST"

#!/usr/bin/env bash
# check-name.sh — Verifica se já existe nota com o mesmo nome no cofre.
#
# Nomes de nota são únicos no vault: o Obsidian resolve [[links]] pelo nome do
# arquivo, então dois arquivos com o mesmo nome tornam os links ambíguos.
# A comparação ignora acentos, caixa e diferenças de normalização.
#
# Uso:
#   scripts/check-name.sh "<Nome>"
#   scripts/check-name.sh "<Nome>" --exclude "personagens/pasta/Nota.md"
#
# Código de saída: 0 = nome livre, 1 = já existe, 2 = erro de uso.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../../../.." && pwd)}"

python3 - "$VAULT" "$@" <<'PY'
import os
import sys
import unicodedata

VAULT = sys.argv[1]
ARGS = sys.argv[2:]

if not ARGS or not ARGS[0].strip():
    print('uso: check-name.sh "<Nome>" [--exclude <caminho relativo>]', file=sys.stderr)
    sys.exit(2)

NOME = ARGS[0].strip()
EXCLUIR = set()
indice = 1
while indice < len(ARGS):
    if ARGS[indice] == "--exclude" and indice + 1 < len(ARGS):
        EXCLUIR.add(ARGS[indice + 1])
        indice += 2
    else:
        print(f"argumento desconhecido: {ARGS[indice]}", file=sys.stderr)
        sys.exit(2)

SKIP_DIRS = {".git", ".obsidian", ".agents"}


def norm(text):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return text.casefold().strip()


alvo = norm(NOME)
hits = []
for dirpath, dirnames, filenames in os.walk(VAULT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for name in filenames:
        if not name.endswith(".md"):
            continue
        rel = os.path.relpath(os.path.join(dirpath, name), VAULT)
        if rel in EXCLUIR:
            continue
        if norm(os.path.splitext(name)[0]) == alvo:
            hits.append(rel)

if not hits:
    print(f"nome livre: {NOME}")
    sys.exit(0)

print(f"JA EXISTE nota com este nome ({len(hits)}):")
for hit in sorted(hits):
    print(f"  {hit}")
sys.exit(1)
PY

#!/usr/bin/env bash
# check-size.sh — Checagem determinística do limite de parágrafos das notas.
#
# Evita a repetição do problema das subnotas que crescem até 14 parágrafos:
# o limite de 5 parágrafos em `## Evolução narrativa` deixa de ser uma regra
# que o agente precisa lembrar e passa a ser verificável.
#
# Uso:
#   scripts/check-size.sh                 # auditoria do cofre inteiro
#   scripts/check-size.sh "<Nota>"        # antes de anexar parágrafo a uma nota
#
# Na auditoria, o código de saída é 1 se houver qualquer violação.
# Na checagem de uma nota, o código é 1 quando anexar mais um parágrafo
# alcançaria o limite de 5 (ou seja, a nota já está com 4+).
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

python3 - "$VAULT" "$@" <<'PY'
import os
import re
import sys
import unicodedata

VAULT = sys.argv[1]
ARGS = sys.argv[2:]
SKIP_DIRS = {".git", ".obsidian", ".agents"}


def norm(text):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return text.casefold().strip()


def ler(path):
    with open(path, encoding="utf-8", errors="ignore") as handle:
        return handle.read()


def paragrafos(texto):
    """Conta parágrafos de `## Evolução narrativa` (ignora H3 e listas)."""
    match = re.search(r"^## Evolução narrativa\s*$(.*?)(?=^## |\Z)", texto, re.S | re.M)
    if not match:
        return None
    corpo = match.group(1)
    itens = [p.strip() for p in re.split(r"\n\s*\n", corpo) if p.strip()]
    return len([p for p in itens if not p.startswith("###")])


def tem_h3(texto):
    return bool(re.search(r"^### ", texto, re.M))


def is_moc(texto):
    front = texto.split("---", 2)[1] if texto.startswith("---") else ""
    return "personagem/moc" in front


def arquivos():
    for dirpath, dirnames, filenames in os.walk(VAULT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for name in filenames:
            if name.endswith(".md") and not name.startswith("."):
                yield os.path.join(dirpath, name)


def rel(path):
    return os.path.relpath(path, VAULT)


# ---------------------------------------------------------------- checagem de uma nota
if ARGS:
    alvo = norm(" ".join(ARGS))
    encontrados = [p for p in arquivos() if norm(os.path.splitext(os.path.basename(p))[0]) == alvo]
    if not encontrados:
        print(f"NAO ENCONTRADA: {' '.join(ARGS)}", file=sys.stderr)
        sys.exit(2)
    if len(encontrados) > 1:
        print("NOME AMBIGUO — use o caminho completo:", file=sys.stderr)
        for p in encontrados:
            print(f"  {rel(p)}", file=sys.stderr)
        sys.exit(2)
    texto = ler(encontrados[0])
    n = paragrafos(texto)
    if n is None:
        print(f"{rel(encontrados[0])}: sem '## Evolução narrativa' — nada a checar.")
        sys.exit(0)
    r = rel(encontrados[0])
    partes = r.split(os.sep)
    subnota = len(partes) == 3 and partes[0] == "personagens" and "archived" not in partes
    raiz = len(partes) == 2 and partes[0] == "personagens" and not is_moc(texto)

    if subnota and n >= 4:
        print(
            f"{r}: {n} parágrafos — anexar mais um alcançaria o limite (5).\n"
            "Crie a nova subnota ativa com nome de arco descritivo, adicione o link no MOC\n"
            "e deixe esta nota intocada (arquivamento manual posterior).",
            file=sys.stderr,
        )
        sys.exit(1)
    if raiz and n >= 5 and not tem_h3(texto):
        print(
            f"{r}: {n} parágrafos sem H3 — estruture em subseções H3 por fases\n"
            "ou avalie a promoção do personagem a MOC.",
            file=sys.stderr,
        )
        sys.exit(1)
    print(f"{r}: {n} parágrafos — dentro do limite aplicável.")
    sys.exit(0)

# ---------------------------------------------------------------- auditoria
subnotas = []
raizes = []
longas = []
for path in arquivos():
    texto = ler(path)
    n = paragrafos(texto)
    if n is None:
        continue
    r = rel(path)
    partes = r.split(os.sep)
    em_personagens = partes[0] == "personagens"
    arquivada = "archived" in partes
    if em_personagens and len(partes) == 3 and not arquivada and n >= 5:
        subnotas.append((n, r))
    elif em_personagens and len(partes) == 2 and not is_moc(texto):
        if n >= 5 and not tem_h3(texto):
            raizes.append((n, r))
        if len(texto.split()) > 800:
            longas.append((len(texto.split()), r))

print(f"check-size.sh — vault: {VAULT}\n")
if subnotas:
    print(f"  ERRO Subnotas ativas com 5+ parágrafos (dividir): {len(subnotas)}")
    for n, r in sorted(subnotas, reverse=True):
        print(f"         {n:2} parágrafos  {r}")
else:
    print("  ok   Subnotas ativas dentro do limite")

if raizes:
    print(f"  ERRO Notas da raiz com 5+ parágrafos e sem H3: {len(raizes)}")
    for n, r in sorted(raizes, reverse=True):
        print(f"         {n:2} parágrafos  {r}")
else:
    print("  ok   Notas da raiz dentro do limite estrutural")

if longas:
    print(f"  AVISO Notas acima de 800 palavras (avaliar promoção): {len(longas)}")
    for n, r in sorted(longas, reverse=True):
        print(f"         {n:4} palavras  {r}")

print()
if subnotas or raizes:
    print(f"RESULTADO: {len(subnotas) + len(raizes)} nota(s) precisam de divisão estrutural.")
    sys.exit(1)
print("RESULTADO: limites de tamanho respeitados.")
sys.exit(0)
PY

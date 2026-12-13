#!/usr/bin/env bash
# check-size.sh — Checagem determinística do limite de parágrafos das notas.
#
# Evita subnotas que crescem sem limite: o teto de parágrafos em
# `## Evolução narrativa` (limits.sh) passa a ser verificável.
#
# Uso:
#   scripts/check-size.sh                 # auditoria do cofre inteiro
#   scripts/check-size.sh "<Nota>"        # antes de anexar parágrafo a uma nota
#
# Na auditoria, o código de saída é 1 se houver violação estrutural (subnota
# ativa acima do teto ou nota da raiz acima do limite sem H3). Notas acima do
# teto de palavras (LOTM_MAX_PALAVRAS padrão / LOTM_MAX_PALAVRAS_REFERENCIA para
# os tipos de referência) são AVISO e não mudam o código de saída.
# Na checagem de uma nota, o código é 1 quando a subnota já está no teto
# (LOTM_MAX_SUBNOTA) ou quando a nota única passou de LOTM_MAX_NOTA_UNICA sem H3:
# o próximo parágrafo vai para uma nota nova ou a nota precisa de H3.
# Limites: limits.sh.
set -uo pipefail
export PYTHONDONTWRITEBYTECODE=1

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/limits.sh"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"

python3 - "$VAULT" "$@" <<'PY'
import os
import re
import sys
import unicodedata

VAULT = sys.argv[1]
ARGS = sys.argv[2:]
SKIP_DIRS = {".git", ".obsidian", ".agents"}
MAX_SUB = int(os.environ["LOTM_MAX_SUBNOTA"])
MAX_UNICA = int(os.environ["LOTM_MAX_NOTA_UNICA"])
MAX_PAL = int(os.environ["LOTM_MAX_PALAVRAS"])
MAX_PAL_REF = int(os.environ["LOTM_MAX_PALAVRAS_REFERENCIA"])
TIPOS_REF = set(os.environ["LOTM_TIPOS_REFERENCIA"].split())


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


def front_tags(texto):
    front = texto.split("---", 2)[1] if texto.startswith("---") else ""
    tags = re.findall(r"^\s+-\s+([^\s#]+)", front, re.M)
    m = re.search(r"^tags:[ \t]*\[(.*?)\]", front, re.M)
    if m:
        tags += [x.strip().strip("\"'") for x in m.group(1).split(",")]
    return tags


def teto_palavras(texto):
    for tag in front_tags(texto):
        if tag.split("/")[0] in TIPOS_REF:
            return MAX_PAL_REF
    return MAX_PAL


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

    if subnota and n >= MAX_SUB:
        print(
            f"{r}: {n} parágrafos — no teto ({MAX_SUB}); o próximo vai para nota nova.\n"
            "Crie-a com new-note.sh personagem-subnota (adiciona o link no MOC)\n"
            "e deixe esta nota intocada.",
            file=sys.stderr,
        )
        sys.exit(1)
    if raiz and n > MAX_UNICA and not tem_h3(texto):
        print(
            f"{r}: {n} parágrafos sem H3 — estruture em subseções H3 por fases\n"
            "ou avalie a promoção do personagem a MOC.",
            file=sys.stderr,
        )
        sys.exit(1)
    print(f"{r}: {n} parágrafos — dentro do limite aplicável.")
    sys.exit(0)

# ---------------------------------------------------------------- auditoria
EXEMPT_WORDS = {
    "misterios.md",
    "diario_de_roselle.md",
    "linha_do_tempo.md",
    "moc-geopolitica.md",
    "progresso.md",
    "README.md",
}


def isento_palavras(texto, partes):
    """Notas-mestras, MOCs, históricos e índices arquivados não entram no teto."""
    if partes[-1] in EXEMPT_WORDS:
        return True
    if "archived" in partes:
        return True
    if "meta/historico" in front_tags(texto):
        return True
    if partes[0] == "personagens" and len(partes) == 2 and is_moc(texto):
        return True
    return False


subnotas = []
raizes = []
longas = []
for path in arquivos():
    texto = ler(path)
    r = rel(path)
    partes = r.split(os.sep)
    palavras = len(texto.split())
    teto = teto_palavras(texto)
    if not isento_palavras(texto, partes) and palavras > teto:
        longas.append((palavras, teto, r))
    n = paragrafos(texto)
    if n is None:
        continue
    em_personagens = partes[0] == "personagens"
    arquivada = "archived" in partes
    if em_personagens and len(partes) == 3 and not arquivada and n > MAX_SUB:
        subnotas.append((n, r))
    elif em_personagens and len(partes) == 2 and not is_moc(texto):
        if n > MAX_UNICA and not tem_h3(texto):
            raizes.append((n, r))

print(f"check-size.sh — vault: {VAULT}\n")
if subnotas:
    print(f"  ERRO Subnotas ativas acima de {MAX_SUB} parágrafos (dividir): {len(subnotas)}")
    for n, r in sorted(subnotas, reverse=True):
        print(f"         {n:2} parágrafos  {r}")
else:
    print("  ok   Subnotas ativas dentro do limite")

if raizes:
    print(f"  ERRO Notas da raiz acima de {MAX_UNICA} parágrafos e sem H3: {len(raizes)}")
    for n, r in sorted(raizes, reverse=True):
        print(f"         {n:2} parágrafos  {r}")
else:
    print("  ok   Notas da raiz dentro do limite estrutural")

if longas:
    print(
        f"  AVISO Notas acima do teto de palavras "
        f"({MAX_PAL} padrão / {MAX_PAL_REF} referência): {len(longas)}"
    )
    for n, teto, r in sorted(longas, reverse=True):
        print(f"         {n:4} palavras (teto {teto})  {r}")

print()
if subnotas or raizes:
    print(f"RESULTADO: {len(subnotas) + len(raizes)} nota(s) precisam de divisão estrutural.")
    sys.exit(1)
if longas:
    print(
        f"RESULTADO: estrutura ok; {len(longas)} nota(s) acima do teto de palavras "
        "(aviso, não bloqueia)."
    )
    sys.exit(0)
print("RESULTADO: limites de tamanho respeitados.")
sys.exit(0)
PY

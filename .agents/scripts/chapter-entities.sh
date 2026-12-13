#!/usr/bin/env bash
# chapter-entities.sh — Cruza o texto de um capítulo com os nomes e aliases do
# cofre e devolve uma tabela compacta: entidades existentes, ambiguidades e
# candidatas a notas novas. Substitui "listar entidades + find-note em lote".
#
# Lê o texto de ${LOTM_CACHE:-<vault>/.agents/tmp/cache}/capitulo-<n>.txt
# (gravado por fetch-chapter.sh; baixa se faltar). Nada do texto volta ao contexto.
#
# Uso:    chapter-entities.sh <numero>
# Saída:
#   EXISTENTES   <nome> => <caminho> [tags] ¶N  xK   (alias: [[Real|Alias]])
#   PARCIAIS     "<termo>" xK => candidatos (nome com o termo como palavra)
#   CANDIDATAS   "<termo>" xK   (capitalizadas sem nota; avaliar se são entidades)
# Subnotas de MOC e arquivadas ficam fora: o alvo é a nota principal (MOC).
# Heurístico: confirme pelo critério "mudou de estado" da skill.
# Código: 0 = ok, 1 = capítulo indisponível, 2 = uso.
set -uo pipefail
export PYTHONDONTWRITEBYTECODE=1
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
FETCH="$SCRIPT_DIR/../skills/lotm-tracker/scripts/fetch-chapter.sh"

N="${1:-}"
[[ "$N" =~ ^[0-9]+$ ]] || { echo "uso: chapter-entities.sh <numero>" >&2; exit 2; }
N=$((10#$N))
CACHE="${LOTM_CACHE:-$VAULT/.agents/tmp/cache}/capitulo-$N.txt"
if [ ! -s "$CACHE" ]; then
  "$FETCH" "$N" >/dev/null || exit 1
fi

PYTHONPATH="$SCRIPT_DIR" python3 - "$VAULT" "$CACHE" <<'PY'
import os
import re
import sys
import unicodedata
from collections import Counter

from _vault import front_of, iter_notes, norm, parse_list

vault, cache = sys.argv[1:3]
raw = unicodedata.normalize("NFC", open(cache, encoding="utf-8").read())
# O H1 é o título do capítulo; não é entidade e só gera candidata "Capítulo".
raw = re.sub(r"(?m)^# .*$\n?", "", raw, count=1)
text = re.sub(r"[ \t\u00a0]+", " ", raw)

STOP = {"o", "a", "os", "as", "de", "da", "do", "dos", "das", "e", "em", "um", "uma",
        "mas", "se", "que", "com", "para", "por", "no", "na", "nos", "nas", "ao", "ou"}
UP = "A-ZÀ-ÖØ-Þ"

# --- índice: nome de arquivo e aliases das notas principais
entries = {}   # termo (NFC) -> lista de (rel, tags, paras, alias_ou_None, base)
tokens = {}    # token normalizado -> set(rel)
meta = {}
from _vault import count_paragraphs
for rel, base, body in iter_notes(vault):
    partes = rel.split(os.sep)
    if partes[0] == "resumos" or (partes[0] == "personagens" and len(partes) > 2) or (partes[0] == "lore" and len(partes) > 2):
        continue
    if rel in {"misterios.md", "progresso.md", "README.md"}:
        continue
    fr = front_of(body)
    tags = parse_list(fr, "tags")
    if "meta/subnota" in tags or "meta/historico" in tags:
        continue
    meta[rel] = (tags, count_paragraphs(body), base)
    nomes = [(base, None)] + [(a, a) for a in parse_list(fr, "aliases")]
    for nome, alias in nomes:
        limpo = re.sub(r"\s*\([^)]*\)\s*$", "", nome).strip()
        if len(limpo) < 3:
            continue
        entries.setdefault(unicodedata.normalize("NFC", limpo), []).append((rel, alias))
    for tk in re.findall(r"[^\W\d_]{3,}", base):
        if norm(tk) not in STOP:
            tokens.setdefault(norm(tk), set()).add(rel)

# --- casamento exato, mais longo primeiro, sem sobreposição
work = text
achados = {}  # rel -> {"count":, "alias":set}
for termo in sorted(entries, key=len, reverse=True):
    pat = re.compile(r"(?<![\w])" + re.escape(termo) + r"(?![\w])")
    ms = list(pat.finditer(work))
    if not ms:
        continue
    for rel, alias in entries[termo]:
        a = achados.setdefault(rel, {"n": 0, "alias": Counter()})
        a["n"] += len(ms)
        if alias and norm(alias) != norm(meta[rel][2]):
            a["alias"][alias] += len(ms)
    work = pat.sub("\x00", work)

print(f"EXISTENTES ({len(achados)})")
for rel in sorted(achados, key=lambda r: -achados[r]["n"]):
    tags, paras, base = meta[rel]
    linha = f"  {base} => {rel} [{', '.join(tags)}]"
    if paras is not None:
        linha += f" ¶{paras}"
    linha += f"  x{achados[rel]['n']}"
    if achados[rel]["alias"]:
        via = ", ".join(f"[[{base}|{a}]]" for a in achados[rel]["alias"])
        linha += f"  (alias: {via})"
    print(linha)

# --- candidatas: sequências capitalizadas no que sobrou
cand = re.compile(
    rf"[{UP}][\w'’\-]+(?: (?:(?:de|da|do|dos|das|e|of) )?[{UP}][\w'’\-]+)*")
cont, inicio_so = Counter(), Counter()
for m in cand.finditer(work):
    termo = m.group(0)
    if norm(termo) in STOP or len(termo) < 3:
        continue
    antes = work[max(0, m.start() - 3):m.start()]
    comeco = not antes.strip() or re.search(r"[.!?…:“\"—-]\s*$", antes) is not None
    cont[termo] += 1
    if not comeco:
        inicio_so[termo] += 1
parciais, novas = [], []
for termo, k in cont.most_common():
    # palavra única só no início de frase: ruído (artigo, pronome, advérbio)
    if " " not in termo and inicio_so[termo] == 0:
        continue
    toks = [norm(t) for t in re.findall(r"[^\W\d_]{3,}", termo) if norm(t) not in STOP]
    rels = set()
    for t in toks:
        rels |= tokens.get(t, set())
    if rels:
        parciais.append((termo, k, sorted(rels)))
    else:
        novas.append((termo, k))

if parciais:
    print(f"\nPARCIAIS ({len(parciais)})")
    for termo, k, rels in parciais[:25]:
        nomes = ", ".join(meta[r][2] for r in rels[:4]) + (" ..." if len(rels) > 4 else "")
        print(f'  "{termo}" x{k} => {nomes}')
if novas:
    print(f"\nCANDIDATAS ({len(novas)})")
    print("  " + "; ".join(f"{t} x{k}" for t, k in novas[:40]))
PY

#!/usr/bin/env bash
# new-note.sh — Cria uma nota já no formato canônico (frontmatter + esqueleto),
# a partir do template da skill, roteada para a pasta correta, e imprime o
# esqueleto criado (o agente não precisa reler o arquivo nem ler templates).
#
# Trechos {{entre chaves duplas}} são instruções a substituir; validate.sh
# acusa qualquer {{ }} residual.
#
# Uso:
#   new-note.sh <tipo> "<Nome>"
#   new-note.sh resumo <numero>
#       O título vem do capítulo (chapter-title.sh, com cache); nunca digitado.
#   new-note.sh personagem-subnota "<Título do arco>" "<Personagem>" [handle]
#       Cria personagens/<slug>/<Título>.md e acrescenta a linha em
#       "## Fases da Narrativa" do MOC. O handle (tag personagem/<handle>) é
#       lido das subnotas já existentes; só é obrigatório na primeira subnota.
#
# Tipos: personagem, personagem-subnota, artefato, navio, organizacao, deus,
#        local-geopolitico, ponto-de-interesse, lore, caminho, sequencia,
#        ingrediente, era, evento, resumo
#
# Nunca sobrescreve arquivo existente. Código de saída: 0 = criado, 1 = existe
# ou pré-condição falhou, 2 = erro de uso.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SHARED="$SCRIPT_DIR/../../../scripts"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../../../.." && pwd)}"
TEMPLATES="$SKILL_DIR/references/templates"

TYPE="${1:-}"
NAME="${2:-}"
ARG3="${3:-}"
ARG4="${4:-}"

TIPOS="personagem, personagem-subnota, artefato, navio, organizacao, deus, local-geopolitico, ponto-de-interesse, lore, caminho, sequencia, ingrediente, era, evento, resumo"

if [ -z "$TYPE" ] || [ -z "$NAME" ]; then
  echo "uso: new-note.sh <tipo> \"<Nome>\"   |   resumo <numero>   |   personagem-subnota \"<Título>\" \"<Personagem>\" [handle]" >&2
  echo "tipos: $TIPOS" >&2
  exit 2
fi

case "$TYPE" in
  personagem)                DIR="personagens" ;;
  personagem-subnota)        DIR="personagens" ;;  # refinado abaixo (pasta do MOC)
  artefato)                  DIR="artefatos" ;;
  navio)                     DIR="navios" ;;
  organizacao)               DIR="organizacoes" ;;
  deus)                      DIR="deuses" ;;
  local-geopolitico)         DIR="locais/geopolitica" ;;
  ponto-de-interesse)        DIR="locais/pontos_interesse" ;;
  lore)                      DIR="lore" ;;
  caminho)                   DIR="beyonders/caminhos" ;;
  sequencia)                 DIR="beyonders/sequencias" ;;
  ingrediente)               DIR="beyonders/ingredientes" ;;
  era)                       DIR="historia/eras" ;;
  evento)                    DIR="historia/eventos" ;;
  resumo)                    DIR="resumos" ;;
  *)
    echo "tipo inválido: $TYPE" >&2
    echo "tipos: $TIPOS" >&2
    exit 2
    ;;
esac

# Nomes de nota não podem ter caracteres que o Obsidian rejeita nem separadores de pasta.
nome_invalido() {
  python3 -c 'import re,sys; n=sys.argv[1]; sys.exit(0 if (re.search(r"[\\/:*?\"<>|#^\[\]]", n) or n.startswith(".") or not n.strip()) else 1)' "$1"
}
if [ "$TYPE" != "resumo" ] && nome_invalido "$NAME"; then
  echo "nome inválido: $NAME" >&2
  echo "não use: \\ / : * ? \" < > | # ^ [ ] nem começar com ponto." >&2
  exit 2
fi

TEMPLATE="$TEMPLATES/$TYPE.md"
if [ ! -f "$TEMPLATE" ]; then
  echo "template ausente: $TEMPLATE" >&2
  exit 2
fi

CHAPTER=""
TITLE=""
HANDLE=""
MOC_REL=""

if [ "$TYPE" = "resumo" ]; then
  if ! [[ "$NAME" =~ ^[0-9]+$ ]]; then
    echo "resumo exige o número do capítulo: new-note.sh resumo 131" >&2
    exit 2
  fi
  if ! TITLE="$("$SHARED/chapter-title.sh" "$NAME")" || [ -z "$TITLE" ]; then
    echo "não foi possível obter o título do capítulo $NAME." >&2
    exit 1
  fi
  if nome_invalido "$TITLE"; then
    echo "título com caracteres inválidos: $TITLE" >&2
    exit 2
  fi
  CHAPTER="$(printf '%04d' "$((10#$NAME))")"
  REL="$DIR/$CHAPTER - $TITLE.md"
elif [ "$TYPE" = "personagem-subnota" ]; then
  PERSONAGEM="$ARG3"
  if [ -z "$PERSONAGEM" ]; then
    echo "personagem-subnota exige o personagem: new-note.sh personagem-subnota \"<Título>\" \"<Personagem>\" [handle]" >&2
    exit 2
  fi
  if nome_invalido "$PERSONAGEM"; then
    echo "nome de personagem inválido: $PERSONAGEM" >&2
    exit 2
  fi
  MOC_REL="personagens/$PERSONAGEM.md"
  if [ ! -f "$VAULT/$MOC_REL" ] || ! grep -Eq '^\s+-\s+personagem/moc\s*$' "$VAULT/$MOC_REL"; then
    echo "MOC não encontrado ou sem a tag personagem/moc: $MOC_REL" >&2
    exit 1
  fi
  SLUG="$("$SHARED/slug.sh" "$PERSONAGEM")"
  DIR="personagens/$SLUG"
  REL="$DIR/$NAME.md"
  # handle: o argumento, ou o das subnotas já existentes (ativas ou arquivadas)
  HANDLE="$ARG4"
  if [ -z "$HANDLE" ] && [ -d "$VAULT/$DIR" ]; then
    HANDLE="$(grep -rhE '^\s+-\s+personagem/[^/[:space:]]+\s*$' "$VAULT/$DIR" --include='*.md' 2>/dev/null \
      | sed -E 's|^\s+-\s+personagem/||; s|\s+$||' | grep -vx 'moc' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')"
  fi
  if [ -n "$HANDLE" ] && ! [[ "$HANDLE" =~ ^[a-z0-9-]+$ ]]; then
    echo "handle inválido: $HANDLE (use minúsculas, dígitos e hífen)" >&2
    exit 2
  fi
  if [ -z "$HANDLE" ]; then
    echo "sem subnotas de referência: informe o handle (ex: napoleao) como 4º argumento." >&2
    exit 2
  fi
else
  REL="$DIR/$NAME.md"
fi

TARGET="$VAULT/$REL"
if [ -e "$TARGET" ]; then
  echo "JÁ EXISTE (nada foi escrito): $REL" >&2
  exit 1
fi

BASE="$(basename "$REL" .md)"
if ! CHECK_OUT="$("$SHARED/check-name.sh" "$BASE" --exclude "$REL" 2>&1)"; then
  echo "JÁ EXISTE nota com este nome no cofre (nomes são únicos):" >&2
  printf '%s\n' "$CHECK_OUT" >&2
  echo "Escolha um nome distinto; para arcos compartilhados, sufixe com o personagem (ex: \"A Campanha do Egito (Napoleão)\")." >&2
  exit 1
fi

mkdir -p "$(dirname "$TARGET")" || {
  echo "não foi possível criar a pasta de $REL" >&2
  exit 1
}

if ! python3 - "$TEMPLATE" "$TARGET" "$NAME" "$TITLE" "$CHAPTER" "$HANDLE" <<'PY'
import os
import re
import sys

template_path, target_path, name, title, chapter, handle = sys.argv[1:7]
text = open(template_path, encoding="utf-8").read()

if title:  # resumo: NAME é o número; o título vem de TITLE
    text = text.replace("{{capitulo}}", chapter).replace("{{titulo}}", title)
else:
    text = text.replace("{{nome}}", name)
if handle:
    text = text.replace("{{handle}}", handle)

# `aliases:` só permanece se sobrar item real (o item-exemplo {{alias}} é descartado).
lines, out, i = text.split("\n"), [], 0
while i < len(lines):
    line = lines[i]
    if re.match(r"^aliases:[ \t]*$", line):
        j, kept = i + 1, []
        while j < len(lines) and re.match(r"^\s+-\s", lines[j]):
            if "{{" not in lines[j]:
                kept.append(lines[j])
            j += 1
        if kept:
            out.append(line)
            out.extend(kept)
        i = j
        continue
    out.append(line)
    i += 1
tmp = target_path + ".tmp"
with open(tmp, "w", encoding="utf-8") as handle_out:
    handle_out.write("\n".join(out))
os.replace(tmp, target_path)
PY
then
  echo "falha ao gravar a nota: $REL" >&2
  rm -f "$TARGET" "$TARGET.tmp"
  exit 1
fi

if [ -n "$MOC_REL" ]; then
  if ! python3 - "$VAULT/$MOC_REL" "$NAME" <<'PY'
import os
import re
import sys

path, nome = sys.argv[1:3]
text = open(path, encoding="utf-8").read()
linha = f"- [[{nome}]] — {{{{Mini-descrição de 1 frase do arco.}}}}"
m = re.search(r"^## Fases da Narrativa\s*$(.*?)(?=^## |\Z)", text, re.S | re.M)
if not m:
    text = text.rstrip("\n") + f"\n\n## Fases da Narrativa\n\n{linha}\n"
else:
    bloco = m.group(0).rstrip("\n")
    resto = text[m.end():].lstrip("\n")
    sep = "\n\n" if bloco.strip() == "## Fases da Narrativa" else "\n"
    text = text[:m.start()] + bloco + sep + linha + "\n" + ("\n" + resto if resto else "")
tmp = path + ".tmp"
with open(tmp, "w", encoding="utf-8") as handle_out:
    handle_out.write(text)
os.replace(tmp, path)
PY
  then
    echo "falha ao atualizar o MOC: $MOC_REL; removendo a subnota criada" >&2
    rm -f "$TARGET" "$TARGET.tmp" "$VAULT/$MOC_REL.tmp"
    exit 1
  fi
  echo "MOC atualizado: $MOC_REL (substitua a mini-descrição {{ }})"
fi

echo "criado: $REL"
echo "---"
cat "$TARGET"
echo

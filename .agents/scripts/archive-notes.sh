#!/usr/bin/env bash
# archive-notes.sh — Parte mecânica do arquivamento de subnotas de um MOC de personagem.
#
# O modelo escreve só os resumos; mover arquivos e editar os dois MOCs é aqui.
# Usa mv/escrita de arquivos; nunca executa Git.
#
# Uso:
#   archive-notes.sh plan  "<MOC.md>"
#       Valida pré-condições e lista as subnotas a arquivar e a que permanece.
#   archive-notes.sh apply "<MOC.md>" < resumos.tsv
#       stdin: uma linha por subnota arquivada, "Título<TAB>Resumo", na ordem do plan.
#       Move para archived/, atualiza o MOC arquivado (cria se preciso) e o MOC principal.
#
# <MOC.md>: caminho relativo ao cofre (ex: personagens/Alger Wilson.md).
# Código: 0 = ok, 1 = pré-condição falhou, 2 = erro de uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
MODE="${1:-}"; MOC="${2:-}"
if [ "$MODE" != "plan" ] && [ "$MODE" != "apply" ] || [ -z "$MOC" ]; then
  echo 'uso: archive-notes.sh plan|apply "<MOC.md>"  (apply lê "Título<TAB>Resumo" do stdin)' >&2
  exit 2
fi

RESUMOS=""
[ "$MODE" = "apply" ] && RESUMOS="$(cat)"
export RESUMOS

python3 - "$VAULT" "$SCRIPT_DIR" "$MODE" "$MOC" <<'PY'
import os, re, shutil, subprocess, sys, unicodedata

VAULT, SCRIPTS, MODE, MOC = sys.argv[1:5]
SKIP = {".git", ".obsidian", ".agents"}


def norm(t):
    t = unicodedata.normalize("NFKD", t)
    return "".join(c for c in t if not unicodedata.combining(c)).casefold().strip()


def slug(t):
    return re.sub(r"[^a-z0-9]+", "-", norm(t)).strip("-")


def fail(msg, code=1):
    print(msg, file=sys.stderr)
    sys.exit(code)


moc_path = os.path.join(VAULT, MOC)
if not os.path.isfile(moc_path):
    fail("Arquivo MOC não encontrado no caminho informado.")
text = open(moc_path, encoding="utf-8").read()
front = text[3:text.find("\n---", 3)] if text.startswith("---") else ""
if not re.search(r"^\s+-\s+personagem/moc\s*$", front, re.M):
    fail("O arquivo informado não é uma nota de personagem no formato MOC (tag personagem/moc).")

fases = re.search(r"^## Fases da Narrativa\s*$(.*?)(?=^## |\Z)", text, re.S | re.M)
links = re.findall(r"^- \[\[([^\]|]+)(?:\|[^\]]*)?\]\]", fases.group(1), re.M) if fases else []
if len(links) < 2:
    fail("O personagem possui apenas uma ou nenhuma fase ativa listada. Nenhuma ação de arquivamento foi realizada.")

nome = os.path.splitext(os.path.basename(MOC))[0]
pasta = os.path.join(VAULT, "personagens", slug(nome))
if not os.path.isdir(pasta):
    fail(f"Pasta do personagem não encontrada: personagens/{slug(nome)}/")
arquivar, ativa = links[:-1], links[-1]


def localizar(titulo):
    p = os.path.join(pasta, titulo + ".md")
    return p if os.path.isfile(p) else None


erros = []
for t in arquivar + [ativa]:
    if not localizar(t):
        erros.append(f"subnota ausente na pasta ativa: {t}")
for t in arquivar:
    r = subprocess.run([os.path.join(SCRIPTS, "check-name.sh"), t,
                        "--exclude", os.path.relpath(os.path.join(pasta, t + ".md"), VAULT)],
                       capture_output=True, text=True, env={**os.environ, "LOTM_VAULT": VAULT})
    if r.returncode == 1:
        erros.append(f"nome ambíguo (homônimo fora da pasta): {t}\n{(r.stdout + r.stderr).strip()}")
r = subprocess.run([os.path.join(SCRIPTS, "check-size.sh"), ativa], capture_output=True, text=True,
                   env={**os.environ, "LOTM_VAULT": VAULT})
if r.returncode == 1:
    erros.append(f"a subnota ativa já está no limite de tamanho; divida-a antes:\n{(r.stdout + r.stderr).strip()}")
if erros:
    fail("PRÉ-CONDIÇÕES FALHARAM:\n  " + "\n  ".join(erros))

if MODE == "plan":
    print("ARQUIVAR (ordem cronológica):")
    for t in arquivar:
        print(f"  {os.path.relpath(localizar(t), VAULT)}")
    print(f"PERMANECE ATIVA: {ativa}")
    sys.exit(0)

# ---------------------------------------------------------------- apply
resumos = {}
for line in os.environ.get("RESUMOS", "").split("\n"):
    if "\t" in line:
        t, r = line.split("\t", 1)
        resumos[t.strip()] = r.strip()
faltam = [t for t in arquivar if not resumos.get(t)]
if faltam:
    fail("resumos ausentes no stdin para: " + "; ".join(faltam))
if any(re.search(r"\bCap[ií]tulo\s+\d+|\bCaps?\.?\s+\d+", r) for r in resumos.values()):
    fail("resumo contém marcador de capítulo; reescreva sem referência numérica.")

arq_dir = os.path.join(pasta, "archived")
os.makedirs(arq_dir, exist_ok=True)
for t in arquivar:
    shutil.move(localizar(t), os.path.join(arq_dir, t + ".md"))

arq_path = os.path.join(arq_dir, f"{nome} (Arquivado).md")
if os.path.isfile(arq_path):
    arq = open(arq_path, encoding="utf-8").read()
else:
    arq = f"---\ntags:\n  - personagem/moc/arquivado\n---\n\n# {nome} (Arquivado)\n\n## Eventos Arquivados\n"
novas = [f"- **[[{t}]]:** {resumos[t]}" for t in arquivar if f"[[{t}]]" not in arq]
arq = arq.rstrip("\n")
if novas:
    sep = "\n" if re.search(r"^- ", arq, re.M) else "\n\n"
    arq += sep + "\n".join(novas)
arq += "\n"
open(arq_path, "w", encoding="utf-8").write(arq)

# MOC principal: manter só a linha da subnota ativa em Fases da Narrativa
rm = set(arquivar)
def keep(line):
    m = re.match(r"^- \[\[([^\]|]+)", line)
    return not (m and m.group(1) in rm)
bloco = fases.group(0)
novo_bloco = "\n".join(l for l in bloco.split("\n") if keep(l))
text = text.replace(bloco, novo_bloco)
if "## Eventos Arquivados" not in text:
    text = text.rstrip("\n") + f"\n\n## Eventos Arquivados\n\n- [[{nome} (Arquivado)|Ver Eventos Arquivados]]\n"
text = re.sub(r"\n{3,}", "\n\n", text)
open(moc_path, "w", encoding="utf-8").write(text)
print(f"arquivadas {len(arquivar)} subnota(s); ativa: {ativa}")
PY

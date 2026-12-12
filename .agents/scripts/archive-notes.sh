#!/usr/bin/env bash
# archive-notes.sh — Parte mecânica do arquivamento de subnotas de um MOC de personagem.
#
# O modelo escreve só os resumos; mover arquivos e editar os dois MOCs é aqui.
# Usa mv/escrita de arquivos; nunca executa Git.
#
# Uso:
#   archive-notes.sh due
#       Lista os MOCs com mais de LOTM_ARQUIVAR_ACIMA subnotas ativas (limits.sh)
#       e o comando plan sugerido (--keep LOTM_MANTER_ATIVAS); marca "LOTE GRANDE"
#       quando o lote passa de LOTM_ARQUIVAR_LOTE_MAX. Sem pendência: "nenhum".
#   archive-notes.sh plan  "<MOC.md>" [--keep N]
#       Valida pré-condições e lista as subnotas a arquivar e as N que permanecem
#       ativas (as últimas de ## Fases da Narrativa; padrão 1).
#   archive-notes.sh apply "<MOC.md>" [--keep N] < resumos.tsv
#       stdin: uma linha por subnota arquivada, "Título<TAB>Resumo", na ordem do plan.
#       Move para archived/, atualiza o MOC arquivado (cria se preciso) e o MOC principal.
#       Use o mesmo --keep do plan.
#
# <MOC.md>: caminho relativo ao cofre (ex: personagens/Napoleão Bonaparte.md).
# Código: 0 = ok, 1 = pré-condição falhou, 2 = erro de uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
. "$SCRIPT_DIR/limits.sh"
MODE="${1:-}"; MOC="${2:-}"; KEEP=1
if [ "$MODE" = "due" ]; then
  MOC="-"
elif { [ "$MODE" != "plan" ] && [ "$MODE" != "apply" ]; } || [ -z "$MOC" ]; then
  echo 'uso: archive-notes.sh due | plan|apply "<MOC.md>" [--keep N]  (apply lê "Título<TAB>Resumo" do stdin)' >&2
  exit 2
fi
if [ "${3:-}" = "--keep" ]; then
  KEEP="${4:-}"
  case "$KEEP" in ''|*[!0-9]*|0) echo "--keep exige inteiro >= 1" >&2; exit 2 ;; esac
fi

RESUMOS=""
[ "$MODE" = "apply" ] && RESUMOS="$(cat)"
export RESUMOS

python3 - "$VAULT" "$SCRIPT_DIR" "$MODE" "$MOC" "$KEEP" <<'PY'
import os, re, shutil, subprocess, sys, unicodedata

VAULT, SCRIPTS, MODE, MOC, KEEP = sys.argv[1:6]
KEEP = int(KEEP)
ACIMA = int(os.environ["LOTM_ARQUIVAR_ACIMA"])
MANTER = int(os.environ["LOTM_MANTER_ATIVAS"])
LOTE_MAX = int(os.environ["LOTM_ARQUIVAR_LOTE_MAX"])
SKIP = {".git", ".obsidian", ".agents"}


def norm(t):
    t = unicodedata.normalize("NFKD", t)
    return "".join(c for c in t if not unicodedata.combining(c)).casefold().strip()


def slug(t):
    return re.sub(r"[^a-z0-9]+", "-", norm(t)).strip("-")


def fail(msg, code=1):
    print(msg, file=sys.stderr)
    sys.exit(code)


def fases_de(texto):
    m = re.search(r"^## Fases da Narrativa\s*$(.*?)(?=^## |\Z)", texto, re.S | re.M)
    return m, (re.findall(r"^- \[\[([^\]|]+)(?:\|[^\]]*)?\]\]", m.group(1), re.M) if m else [])


if MODE == "due":
    raiz = os.path.join(VAULT, "personagens")
    pend = []
    for nm in sorted(os.listdir(raiz)):
        if not nm.endswith(".md"):
            continue
        tx = open(os.path.join(raiz, nm), encoding="utf-8").read()
        fr = tx[3:tx.find("\n---", 3)] if tx.startswith("---") else ""
        if not re.search(r"^\s+-\s+personagem/moc\s*$", fr, re.M):
            continue
        n = len(fases_de(tx)[1])
        if n > ACIMA:
            pend.append((nm, n))
    if not pend:
        print("nenhum")
    for nm, n in pend:
        lote = n - MANTER
        aviso = f"  LOTE GRANDE ({lote} a arquivar, máx. {LOTE_MAX}): NÃO arquive; avise o usuário" if lote > LOTE_MAX else ""
        print(f"personagens/{nm}: {n} ativas -> archive-notes.sh plan \"personagens/{nm}\" --keep {MANTER}{aviso}")
    sys.exit(0)


moc_path = os.path.join(VAULT, MOC)
if not os.path.isfile(moc_path):
    fail("Arquivo MOC não encontrado no caminho informado.")
text = open(moc_path, encoding="utf-8").read()
front = text[3:text.find("\n---", 3)] if text.startswith("---") else ""
if not re.search(r"^\s+-\s+personagem/moc\s*$", front, re.M):
    fail("O arquivo informado não é uma nota de personagem no formato MOC (tag personagem/moc).")

fases, links = fases_de(text)
if len(links) <= KEEP:
    fail(f"O personagem possui {len(links)} fase(s) ativa(s) e o plano mantém {KEEP}. Nenhuma ação de arquivamento foi realizada.")

nome = os.path.splitext(os.path.basename(MOC))[0]
pasta = os.path.join(VAULT, "personagens", slug(nome))
if not os.path.isdir(pasta):
    fail(f"Pasta do personagem não encontrada: personagens/{slug(nome)}/")
arquivar, ativas = links[:-KEEP], links[-KEEP:]


def localizar(titulo):
    p = os.path.join(pasta, titulo + ".md")
    return p if os.path.isfile(p) else None


erros = []
for t in arquivar + ativas:
    if not localizar(t):
        erros.append(f"subnota ausente na pasta ativa: {t}")
for t in arquivar:
    r = subprocess.run([os.path.join(SCRIPTS, "check-name.sh"), t,
                        "--exclude", os.path.relpath(os.path.join(pasta, t + ".md"), VAULT)],
                       capture_output=True, text=True, env={**os.environ, "LOTM_VAULT": VAULT})
    if r.returncode == 1:
        erros.append(f"nome ambíguo (homônimo fora da pasta): {t}\n{(r.stdout + r.stderr).strip()}")
if erros:
    fail("PRÉ-CONDIÇÕES FALHARAM:\n  " + "\n  ".join(erros))

if MODE == "plan":
    print("ARQUIVAR (ordem cronológica):")
    for t in arquivar:
        print(f"  {t}  ({os.path.relpath(localizar(t), VAULT)})")
    print("PERMANECEM ATIVAS: " + "; ".join(ativas))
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
print(f"arquivadas {len(arquivar)} subnota(s); ativas: {'; '.join(ativas)}")
PY

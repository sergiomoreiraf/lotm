#!/usr/bin/env bash
# archive-notes.sh — Parte mecânica do arquivamento de subnotas de um MOC de
# personagem e do histórico de qualquer nota com `## Evolução narrativa`.
#
# O modelo escreve só os resumos do MOC; mover arquivos e editar os MOCs é aqui.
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
#   archive-notes.sh history "<Nota.md>" [--keep N]
#       Move os parágrafos antigos de ## Evolução narrativa para
#       "<Nome> (Histórico).md" (tag meta/historico) e mantém os N últimos
#       (padrão 2) na nota principal, com o link do histórico.
#
# <MOC.md>/<Nota.md>: caminho relativo ao cofre.
# Código: 0 = ok (ou nada a mover), 1 = pré-condição falhou, 2 = erro de uso.
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
. "$SCRIPT_DIR/limits.sh"
MODE="${1:-}"; MOC="${2:-}"; KEEP=1
if [ "$MODE" = "due" ]; then
  MOC="-"
elif [ "$MODE" = "history" ]; then
  KEEP=2
  [ -n "$MOC" ] || { echo 'uso: archive-notes.sh history "<Nota.md>" [--keep N]' >&2; exit 2; }
elif { [ "$MODE" != "plan" ] && [ "$MODE" != "apply" ]; } || [ -z "$MOC" ]; then
  echo 'uso: archive-notes.sh due | plan|apply "<MOC.md>" [--keep N] | history "<Nota.md>" [--keep N]  (apply lê "Título<TAB>Resumo" do stdin)' >&2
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


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def write_atomic(path, text):
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as handle:
        handle.write(text)
    os.replace(tmp, path)


def front_of(text):
    return text[3:text.find("\n---", 3)] if text.startswith("---") else ""


def has_tag(front, tag):
    return re.search(r"^\s+-\s+" + re.escape(tag) + r"\s*$", front, re.M) is not None


def fases_de(texto):
    m = re.search(r"^## Fases da Narrativa\s*$(.*?)(?=^## |\Z)", texto, re.S | re.M)
    return m, (re.findall(r"^- \[\[([^\]|]+)(?:\|[^\]]*)?\]\]", m.group(1), re.M) if m else [])


if MODE == "history":
    if not os.path.isfile(os.path.join(VAULT, MOC)):
        fail("nota não encontrada no caminho informado.")
    if "archived" in MOC.split(os.sep):
        fail("nota em archived/: o modo history não se aplica.")
    caminho = os.path.join(VAULT, MOC)
    texto = read(caminho)
    front = front_of(texto)
    if re.search(r"^\s+-\s+personagem(?:/|\s|$)", front, re.M):
        fail("personagem: use o promoter/archiver de MOC, não o modo history.")
    if any(has_tag(front, t) for t in ("meta/moc", "meta/subnota", "meta/historico")):
        fail("nota de índice, subnota ou histórico: o modo history não se aplica.")
    m = re.search(r"^## Evolução narrativa\s*$(.*?)(?=^## |\Z)", texto, re.S | re.M)
    if not m:
        fail("nota sem ## Evolução narrativa.")
    blocos = [b.strip() for b in re.split(r"\n\s*\n", m.group(1)) if b.strip()]
    blocos = [b for b in blocos if not b.startswith("> Histórico completo:")]
    if any(b.startswith("### ") for b in blocos):
        fail("Evolução com H3: reestruture ou use o fluxo de personagem.")
    if len(blocos) <= KEEP:
        print(f"nada a mover: {MOC} tem {len(blocos)} parágrafo(s) e mantém {KEEP}.")
        sys.exit(0)

    mover, manter = blocos[:-KEEP], blocos[-KEEP:]
    nome = os.path.splitext(os.path.basename(MOC))[0]
    hist_nome = f"{nome} (Histórico)"
    pasta = os.path.dirname(MOC)
    hist_rel = os.path.join(pasta, hist_nome + ".md") if pasta else hist_nome + ".md"
    hist_path = os.path.join(VAULT, hist_rel)
    check = subprocess.run(
        [os.path.join(SCRIPTS, "check-name.sh"), hist_nome, "--exclude", hist_rel],
        capture_output=True, text=True, env={**os.environ, "LOTM_VAULT": VAULT},
    )
    if check.returncode == 1:
        fail("nome do histórico em conflito:\n" + (check.stdout + check.stderr).strip())

    if os.path.isfile(hist_path):
        hist = read(hist_path)
        if not has_tag(front_of(hist), "meta/historico"):
            fail(f"já existe nota sem tag meta/historico: {hist_rel}")
        if "## Histórico" not in hist:
            hist = hist.rstrip("\n") + "\n\n## Histórico\n"
        novos = [b for b in mover if b not in hist]
        if novos:
            hist = hist.rstrip("\n") + "\n\n" + "\n\n".join(novos) + "\n"
    else:
        hist = (
            "---\ntags:\n  - meta/historico\n---\n\n"
            f"# {hist_nome}\n\n"
            f"Histórico completo de [[{nome}]]; a nota principal mantém os eventos recentes.\n\n"
            "## Histórico\n\n" + "\n\n".join(mover) + "\n"
        )

    link = f"> Histórico completo: [[{hist_nome}]]"
    novo_corpo = "## Evolução narrativa\n\n" + link + "\n\n" + "\n\n".join(manter) + "\n"
    resto = texto[m.end():].lstrip("\n")
    if resto:
        novo_corpo += "\n" + resto
    write_atomic(hist_path, hist)
    write_atomic(os.path.join(VAULT, MOC), texto[:m.start()] + novo_corpo)
    print(
        f"histórico: {MOC}: {len(mover)} parágrafo(s) movido(s); "
        f"mantidos {len(manter)}; histórico em {hist_rel}"
    )
    sys.exit(0)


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

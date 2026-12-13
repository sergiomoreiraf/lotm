#!/usr/bin/env bash
# validate.sh — Verificação determinística do vault (substitui checklists mentais do LLM).
#
# Uso:
#   .agents/scripts/validate.sh            # relatório completo
#   .agents/scripts/validate.sh --brief    # só falhas e resultado (menos contexto)
#
# Código de saída: 0 = limpo, 1 = problemas encontrados, 2 = erro de uso.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT="${LOTM_VAULT:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
. "$SCRIPT_DIR/limits.sh"

BRIEF=0
for arg in "$@"; do
  case "$arg" in
    --brief) BRIEF=1 ;;
    -h|--help)
      echo "uso: validate.sh [--brief]"
      exit 0
      ;;
    *)
      echo "argumento desconhecido: $arg" >&2
      exit 2
      ;;
  esac
done

if [ ! -d "$VAULT" ]; then
  echo "vault não encontrado: $VAULT" >&2
  exit 2
fi

python3 - "$VAULT" "$BRIEF" <<'PY'
import os
import re
import sys
import unicodedata

VAULT = sys.argv[1]
BRIEF = sys.argv[2] == "1"

SKIP_DIRS = {".git", ".obsidian", ".agents"}
MAX_SUB = int(os.environ["LOTM_MAX_SUBNOTA"])
MAX_UNICA = int(os.environ["LOTM_MAX_NOTA_UNICA"])
MAX_PAL = int(os.environ["LOTM_MAX_PALAVRAS"])
MAX_PAL_REF = int(os.environ["LOTM_MAX_PALAVRAS_REFERENCIA"])
TIPOS_REF = set(os.environ["LOTM_TIPOS_REFERENCIA"].split())
# Notas de controle cujo H1 difere legitimamente do nome do arquivo.
H1_EXEMPT = {
    "resumos",
    "progresso.md",
    "misterios.md",
    "diario_de_roselle.md",
    "linha_do_tempo.md",
    "moc-geopolitica.md",
    "README.md",
}
# Onde marcadores de capítulo são legítimos (fora de resumos/, são proibidos).
CHAPTER_MARKER_ALLOWED = {"progresso.md"}
# Arquivos de documentação na raiz dispensados do campo `tags` (arquivos ocultos
# já ficam fora do índice).
TAG_EXEMPT = {"README.md"}


def norm(text):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return text.casefold().strip()


def read(path):
    with open(path, encoding="utf-8", errors="ignore") as handle:
        return handle.read()


def strip_code(text):
    """Remove blocos e trechos de código, onde [[links]] são exemplos.

    Substitui por um marcador (e não por vazio) para não criar sequências de
    linhas em branco artificiais que disparariam o check de \n\n\n.
    """
    text = re.sub(r"```.*?```", " [codigo] ", text, flags=re.S)
    text = re.sub(r"`[^`\n]*`", " [codigo] ", text)
    return text


def parse_frontmatter(text):
    if not text.startswith("---"):
        return ""
    end = text.find("\n---", 3)
    return text[3:end] if end != -1 else ""


def is_moc(text):
    return "personagem/moc" in parse_frontmatter(text)


def has_h3(text):
    return bool(re.search(r"^### ", text, re.M))


def parse_aliases(front):
    aliases = set()
    match = re.search(r"^aliases:[ \t]*(.*)$", front, re.M)
    if not match:
        return aliases
    inline = match.group(1).strip()
    if inline.startswith("[") and inline.endswith("]"):
        for item in inline.strip("[]").split(","):
            item = item.strip().strip("\"'")
            if item:
                aliases.add(norm(item))
        return aliases
    rest = front[match.end():]
    for line in rest.split("\n"):
        if re.match(r"^\s+-\s+", line):
            item = re.sub(r"^\s+-\s+", "", line).strip().strip("\"'")
            item = item.split(" #")[0].strip()
            if item:
                aliases.add(norm(item))
        elif line.strip() and not line.startswith((" ", "\t")):
            break
    return aliases


def parse_tags(front):
    tags = set()
    match = re.search(r"^tags:[ \t]*(.*)$", front, re.M)
    if not match:
        return tags
    inline = match.group(1).strip()
    if inline.startswith("[") and inline.endswith("]"):
        for item in inline.strip("[]").split(","):
            item = item.strip().strip("\"'")
            if item:
                tags.add(item)
        return tags
    for line in front[match.end():].split("\n"):
        item = re.match(r"^\s+-\s+(.+)$", line)
        if item:
            tags.add(item.group(1).strip().strip("\"'").split(" #")[0].strip())
        elif line.strip() and not line.startswith((" ", "\t")):
            break
    return tags


# ---------------------------------------------------------------- inventário
files = []
for dirpath, dirnames, filenames in os.walk(VAULT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for name in filenames:
        if not name.endswith(".md") or name.startswith("."):
            # arquivos ocultos (.prompt_llm.md etc.) são controle, não notas
            continue
        files.append(os.path.join(dirpath, name))
files.sort()

by_name = {}
used_tags = {}
for path in files:
    text = read(path)
    front = parse_frontmatter(text)
    base = os.path.splitext(os.path.basename(path))[0]
    by_name.setdefault(norm(base), []).append((path, parse_aliases(front)))
    for tag in parse_tags(front):
        used_tags.setdefault(tag, []).append(os.path.relpath(path, VAULT))

by_base = {}
for path in files:
    base = os.path.splitext(os.path.basename(path))[0]
    by_base.setdefault(norm(base), []).append(os.path.relpath(path, VAULT))
dup_names = sorted((v for v in by_base.values() if len(v) > 1), key=lambda v: v[0])

alias_owners = {}
for name, entries in by_name.items():
    for path, aliases in entries:
        for alias in aliases:
            alias_owners.setdefault(alias, []).append(os.path.relpath(path, VAULT))
alias_owner = {alias: (paths[0], alias) for alias, paths in alias_owners.items()}
dup_aliases = sorted((alias, paths) for alias, paths in alias_owners.items() if len(paths) > 1)

tags_doc_path = os.path.join(VAULT, ".agents", "skills", "lotm-tracker", "references", "tags.md")
doc_tags = set(re.findall(r"`#([^`]+)`", read(tags_doc_path))) if os.path.exists(tags_doc_path) else set()
unknown_tags = []
for tag, paths in used_tags.items():
    if tag in doc_tags or re.match(r"personagem/(?!moc)", tag):
        continue
    unknown_tags.append((tag, paths[0]))


def rel(path):
    return os.path.relpath(path, VAULT)


# Alias que repete o nome de outra nota: o Obsidian resolve [[alias]] pelo nome
# do arquivo, então o alias fica sombreado e o link aponta para a nota errada.
alias_name_collisions = []
for path in files:
    r = rel(path)
    base = norm(os.path.splitext(os.path.basename(path))[0])
    for alias in parse_aliases(parse_frontmatter(read(path))):
        if alias == base:
            continue
        conflitos = [rel(p) for p, _ in by_name.get(alias, []) if rel(p) != r]
        if conflitos:
            alias_name_collisions.append((r, alias, conflitos))


def exempt(path, names):
    parts = rel(path).split(os.sep)
    return parts[0] in names or parts[-1] in names


# ---------------------------------------------------------------- verificações
ghosts = []
alias_links = []
markers = []
headings = []
comments = []
placeholders = []
double_blanks = []
missing_tags = []
empty_sections = []

for path in files:
    raw = read(path)
    text = re.sub(r"\{\{.*?\}\}", " [placeholder] ", strip_code(raw), flags=re.S)
    body_start = raw.find("\n---", 3)
    body = raw[body_start + 4:] if body_start != -1 else raw
    front = parse_frontmatter(raw)

    # Seção vazia: H2 sem texto próprio nem H3 preenchido, ou H3 sem texto.
    corpo_secoes = strip_code(body)
    for m2 in re.finditer(r"(?m)^## .+$", corpo_secoes):
        start = m2.end()
        prox = re.search(r"(?m)^## ", corpo_secoes[start:])
        fim = start + prox.start() if prox else len(corpo_secoes)
        bloco = corpo_secoes[start:fim]
        sem_h3 = re.sub(r"(?m)^### .*$", "", bloco)
        if not sem_h3.strip():
            empty_sections.append((rel(path), m2.group(0).strip()))
            continue
        for m3 in re.finditer(r"(?m)^### .+$", bloco):
            s3 = start + m3.end()
            prox3 = re.search(r"(?m)^(?:##|###) ", corpo_secoes[s3:])
            fim3 = s3 + prox3.start() if prox3 else len(corpo_secoes)
            if not corpo_secoes[s3:fim3].strip():
                empty_sections.append((rel(path), m3.group(0).strip()))

    if rel(path) not in TAG_EXEMPT:
        if not raw.startswith("---"):
            missing_tags.append((rel(path), "sem frontmatter"))
        else:
            match = re.search(r"^tags:[ \t]*(.*)$", front, re.M)
            if not match:
                missing_tags.append((rel(path), "sem campo tags"))
            else:
                inline = match.group(1).strip()
                if inline.startswith("["):
                    has_item = bool(inline.strip("[]").strip())
                elif inline:
                    has_item = True
                else:
                    block = []
                    for line in front[match.end():].split("\n"):
                        if re.match(r"^\s+-\s+", line):
                            block.append(line)
                        elif line.strip() and not line.startswith((" ", "\t")):
                            break
                    has_item = any(re.match(r"^\s+-\s+\S", line) for line in block)
                if not has_item:
                    missing_tags.append((rel(path), "campo tags vazio"))

    for target in re.findall(r"\[\[([^\]\|#]+)(?:\|[^\]]*)?\]\]", text):
        target = target.strip()
        if not target:
            continue
        if norm(target) in by_name:
            continue
        if norm(target) in alias_owner:
            owner_path, owner_name = alias_owner[norm(target)]
            alias_links.append(
                (rel(path), target, os.path.splitext(os.path.basename(owner_path))[0])
            )
        else:
            ghosts.append((rel(path), target))

    if not exempt(path, CHAPTER_MARKER_ALLOWED) and not rel(path).startswith(
        "resumos" + os.sep
    ):
        for line_no, line in enumerate(body.split("\n"), start=1):
            if re.search(r"\bCap[ií]tulo\s+\d+", line):
                markers.append((rel(path), line_no, line.strip()[:90]))

    if not exempt(path, H1_EXEMPT):
        match = re.search(r"^#\s+(.+)$", body, re.M)
        if match:
            h1 = match.group(1).strip()
            base = os.path.splitext(os.path.basename(path))[0]
            front = parse_frontmatter(raw)
            aliases = parse_aliases(front)
            if norm(h1) != norm(base) and norm(h1) not in aliases:
                headings.append((rel(path), h1))

    for line_no, line in enumerate(raw.split("\n"), start=1):
        if "<!--" in line:
            comments.append((rel(path), line_no, line.strip()[:90]))

    for line_no, line in enumerate(strip_code(raw).split("\n"), start=1):
        if "{{" in line:
            placeholders.append((rel(path), line_no, line.strip()[:90]))

    if "\n\n\n" in text:
        double_blanks.append(rel(path))


# nomes de arquivo ou pasta com caracteres que o Obsidian rejeita
FORBIDDEN = re.compile(r'[\\:*?"<>|#^\[\]]')
bad_names = []
for path in files:
    partes = rel(path).split(os.sep)
    for i, parte in enumerate(partes):
        nome = os.path.splitext(parte)[0] if i == len(partes) - 1 else parte
        if FORBIDDEN.search(nome) or nome.startswith("."):
            bad_names.append(rel(path))
            break
for dirpath, dirnames, _ in os.walk(VAULT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for d in dirnames:
        if FORBIDDEN.search(d):
            bad_names.append(rel(os.path.join(dirpath, d)) + "/")

# padrão de resumos: arquivo "NNNN - Título.md" e H1 "# Capítulo NNNN - Título"
resumo_nome = []
for path in files:
    r = rel(path)
    if not r.startswith("resumos" + os.sep):
        continue
    base = os.path.splitext(os.path.basename(path))[0]
    if not re.match(r"^\d{4} - \S", base):
        resumo_nome.append((r, "nome fora do padrão 'NNNN - Título'"))
        continue
    m = re.search(r"^#\s+(.+)$", read(path), re.M)
    esperado = f"Capítulo {base}"
    if not m or m.group(1).strip() != esperado:
        achado = m.group(1).strip() if m else "(sem H1)"
        resumo_nome.append((r, f"H1 '{achado}' != '{esperado}'"))

# cobertura de resumos
missing_resumos = []
progress = os.path.join(VAULT, "progresso.md")
if os.path.exists(progress):
    match = re.search(r"Cap[ií]tulo\s+(\d+)", read(progress))
    if match:
        last = int(match.group(1))
        present = set()
        for name in os.listdir(os.path.join(VAULT, "resumos")):
            num = re.match(r"^(\d{4})\s*-\s*", name)
            if num:
                present.add(int(num.group(1)))
        # A numeração começa onde o acervo de resumos começa: lacunas antes
        # do primeiro resumo existente são política antiga, não erro.
        first = min(present) if present else 1
        missing_resumos = [n for n in range(first, last + 1) if n not in present]

# pastas de personagem (a pasta é o slug do título da MOC, nunca o handle da tag)
def slugify(text):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c)).casefold()
    return re.sub(r"[^a-z0-9]+", "-", text).strip("-")


char_root = os.path.join(VAULT, "personagens")
orphan_char_dirs = []
subnotes_without_tag = []
moc_orphans = []
archived_orphans = []


def fases_links(moc_path):
    if not os.path.isfile(moc_path):
        return set()
    m = re.search(
        r"^## Fases da Narrativa\s*$(.*?)(?=^## |\Z)",
        read(moc_path),
        re.S | re.M,
    )
    return set(re.findall(r"^- \[\[([^\]|#]+)", m.group(1), re.M)) if m else set()


def archived_links(arq_path):
    if not os.path.isfile(arq_path):
        return set()
    m = re.search(
        r"^## Eventos Arquivados\s*$(.*?)(?=^## |\Z)",
        read(arq_path),
        re.S | re.M,
    )
    return set(re.findall(r"^- (?:\*\*)?\[\[([^\]|#]+)", m.group(1), re.M)) if m else set()


if os.path.isdir(char_root):
    moc_by_slug = {}
    for name in os.listdir(char_root):
        if name.endswith(".md"):
            moc_by_slug[slugify(os.path.splitext(name)[0])] = os.path.join(char_root, name)
    for entry in sorted(os.listdir(char_root)):
        full = os.path.join(char_root, entry)
        if not os.path.isdir(full):
            continue
        moc = moc_by_slug.get(slugify(entry))
        if not moc:
            orphan_char_dirs.append(rel(full))
        links = fases_links(moc) if moc else set()
        for name in sorted(os.listdir(full)):
            path = os.path.join(full, name)
            if not name.endswith(".md") or not os.path.isfile(path):
                continue
            if not re.search(
                r"^\s+-\s+personagem/", parse_frontmatter(read(path)), re.M
            ):
                subnotes_without_tag.append(rel(path))
            if moc and os.path.splitext(name)[0] not in links:
                moc_orphans.append(rel(path))
        ad = os.path.join(full, "archived")
        if os.path.isdir(ad):
            arqm = next(
                (f for f in os.listdir(ad) if f.endswith("(Arquivado).md")),
                None,
            )
            links_arq = archived_links(os.path.join(ad, arqm)) if arqm else set()
            for name in sorted(os.listdir(ad)):
                if not name.endswith(".md") or name.endswith("(Arquivado).md"):
                    continue
                if os.path.splitext(name)[0] not in links_arq:
                    archived_orphans.append(rel(os.path.join(ad, name)))

# Pastas de splitter: <tipo>/<slug>/ com índice <tipo>/<Título>.md (meta/moc).
# A subnota leva meta/subnota e precisa estar linkada no índice.
split_without_tag = []
split_orphans = []
split_dirs_without_index = []


def tag_set(path):
    return parse_tags(parse_frontmatter(read(path)))


for tipo in (
    "lore",
    "artefatos",
    "organizacoes",
    "deuses",
    "locais/geopolitica",
    "beyonders/caminhos",
    "beyonders/sequencias",
    "beyonders/ingredientes",
    "navios",
):
    base_dir = os.path.join(VAULT, tipo)
    if not os.path.isdir(base_dir):
        continue
    indices = {}
    for name in os.listdir(base_dir):
        p = os.path.join(base_dir, name)
        if name.endswith(".md") and os.path.isfile(p) and "meta/moc" in tag_set(p):
            indices[slugify(os.path.splitext(name)[0])] = p
    for entry in sorted(os.listdir(base_dir)):
        full = os.path.join(base_dir, entry)
        if not os.path.isdir(full):
            continue
        md_files = [
            n for n in os.listdir(full)
            if n.endswith(".md") and os.path.isfile(os.path.join(full, n))
        ]
        if not md_files:
            continue
        parent = indices.get(slugify(entry))
        if not parent:
            split_dirs_without_index.append(rel(full) + "/")
            continue
        parent_text = read(parent)
        for name in md_files:
            path = os.path.join(full, name)
            if "meta/subnota" not in tag_set(path):
                split_without_tag.append(rel(path))
            base = os.path.splitext(name)[0]
            if f"[[{base}]]" not in parent_text and f"[[{base}|" not in parent_text:
                split_orphans.append(rel(path))

# Histórico: <Nome> (Histórico).md com meta/historico, linkado na nota principal.
history_bad_name = []
history_without_main = []
history_unlinked = []
for path in files:
    if "meta/historico" not in tag_set(path):
        continue
    base = os.path.splitext(os.path.basename(path))[0]
    sufixo = " (Histórico)"
    if not base.endswith(sufixo):
        history_bad_name.append(rel(path))
        continue
    main_name = base[: -len(sufixo)]
    mains = by_base.get(norm(main_name), [])
    if not mains:
        history_without_main.append(rel(path))
        continue
    main_text = read(os.path.join(VAULT, mains[0]))
    if f"[[{base}]]" not in main_text and f"[[{base}|" not in main_text:
        history_unlinked.append(rel(path))

# ---------------------------------------------------------------- relatório
problems = 0
warnings = 0


def warn(title, rows, render):
    """Aviso informativo: aparece no relatório mas não reprova o vault."""
    global warnings
    if not rows:
        if not BRIEF:
            print(f"  ok   {title}")
        return
    warnings += len(rows)
    print(f"  AVISO {title}: {len(rows)} (não bloqueia)")
    for row in rows[:5]:
        print(f"         {render(row)}")
    if len(rows) > 5:
        print(f"         ... e mais {len(rows) - 5}")


def evo_paragraphs(text):
    match = re.search(r"^## Evolução narrativa\s*$(.*?)(?=^## |\Z)", text, re.S | re.M)
    if not match:
        return 0
    corpo = [p.strip() for p in re.split(r"\n\s*\n", match.group(1)) if p.strip()]
    return len([p for p in corpo if not p.startswith("###")])


# Teto de palavras: notas-mestras, MOCs, históricos e índices arquivados são isentos.
EXEMPT_WORDS = {
    "misterios.md",
    "diario_de_roselle.md",
    "linha_do_tempo.md",
    "moc-geopolitica.md",
    "progresso.md",
    "README.md",
}


def teto_palavras(texto):
    for tag in parse_tags(parse_frontmatter(texto)):
        if tag.split("/")[0] in TIPOS_REF:
            return MAX_PAL_REF
    return MAX_PAL


def isento_palavras(path, texto, partes):
    if partes[-1] in EXEMPT_WORDS or "archived" in partes:
        return True
    if "meta/historico" in parse_tags(parse_frontmatter(texto)):
        return True
    if partes[0] == "personagens" and len(partes) == 2 and is_moc(texto):
        return True
    return False


root_over = []
long_notes = []
for path in files:
    texto = read(path)
    r = rel(path)
    partes = r.split(os.sep)
    teto = teto_palavras(texto)
    if not isento_palavras(path, texto, partes) and len(texto.split()) > teto:
        long_notes.append((len(texto.split()), teto, r))
    if len(partes) == 2 and partes[0] == "personagens" and not is_moc(texto):
        n = evo_paragraphs(texto)
        if n > MAX_UNICA and not has_h3(texto):
            root_over.append((n, r))

# Locais geopolíticos fora do MOC (o MOC hierárquico é obrigatório em local.md).
geopolitics_missing = []
geo_dir = os.path.join(VAULT, "locais", "geopolitica")
geo_moc_path = os.path.join(VAULT, "locais", "moc-geopolitica.md")
if os.path.isdir(geo_dir):
    geo_text = read(geo_moc_path) if os.path.exists(geo_moc_path) else ""
    geo_links = {norm(x) for x in re.findall(r"\[\[([^\]|#]+)", geo_text)}
    for name in sorted(os.listdir(geo_dir)):
        if name.endswith(".md") and not name.startswith("."):
            if norm(os.path.splitext(name)[0]) not in geo_links:
                geopolitics_missing.append(f"locais/geopolitica/{name}")


def section(title, rows, render):
    global problems
    if not rows:
        if not BRIEF:
            print(f"  ok   {title}")
        return
    problems += len(rows)
    print(f"  ERRO {title}: {len(rows)}")
    limite = 3 if BRIEF else 25
    for row in rows[:limite]:
        print(f"         {render(row)}")
    if len(rows) > limite:
        print(f"         ... e mais {len(rows) - limite}")


print(f"validate.sh — vault: {VAULT}")
print(f"notas indexadas: {len(files)}\n")

section(
    "Nomes de nota duplicados (links ambíguos)",
    dup_names,
    lambda r: " | ".join(r),
)
section(
    "Aliases repetidos em mais de uma nota",
    dup_aliases,
    lambda r: f"{r[0]}  ->  " + " | ".join(r[1]),
)
section(
    "Aliases que colidem com nome de nota",
    alias_name_collisions,
    lambda r: f"[[{r[1]}]] em {r[0]}  ->  " + " | ".join(r[2]),
)
section(
    "Tags fora da taxonomia documentada",
    unknown_tags,
    lambda r: f"#{r[0]}  em  {r[1]}",
)
section("Links fantasmas ([[Nota]] sem arquivo)", ghosts, lambda r: f"{r[1]}  em  {r[0]}")
section(
    "Links via alias direto (use [[Real|Alias]])",
    alias_links,
    lambda r: f"[[{r[1]}]] -> [[{r[2]}|{r[1]}]]  em  {r[0]}",
)
section(
    "Marcadores de capítulo proibidos",
    markers,
    lambda r: f"{r[0]}:{r[1]}  {r[2]}",
)
section(
    "H1 divergente do arquivo e ausente em aliases",
    headings,
    lambda r: f"{r[1]}  em  {r[0]}",
)
section(
    "Comentários HTML residuais (<!-- -->)",
    comments,
    lambda r: f"{r[0]}:{r[1]}  {r[2]}",
)
section(
    "Placeholders de template residuais ({{ }})",
    placeholders,
    lambda r: f"{r[0]}:{r[1]}  {r[2]}",
)
warn(
    "Seções H2/H3 vazias",
    empty_sections,
    lambda r: f"{r[1]}  em  {r[0]}",
)
section(
    "Linhas em branco consecutivas (\\n\\n\\n)",
    double_blanks,
    lambda r: r,
)
section(
    "Notas sem `tags` no frontmatter",
    missing_tags,
    lambda r: f"{r[1]}  em  {r[0]}",
)
section(
    "Pastas de personagem sem MOC correspondente (use o slug do título)",
    orphan_char_dirs,
    lambda r: r,
)
section(
    "Subnotas ativas fora de ## Fases da Narrativa",
    moc_orphans,
    lambda r: r,
)
section(
    "Pastas de splitter sem índice meta/moc",
    split_dirs_without_index,
    lambda r: r,
)
section(
    "Subnotas de splitter sem tag meta/subnota",
    split_without_tag,
    lambda r: r,
)
section(
    "Subnotas de splitter fora do índice",
    split_orphans,
    lambda r: r,
)
section(
    "Notas de histórico fora do padrão '(Histórico)'",
    history_bad_name,
    lambda r: r,
)
section(
    "Notas de histórico sem nota principal",
    history_without_main,
    lambda r: r,
)
section(
    "Notas de histórico fora do link da principal",
    history_unlinked,
    lambda r: r,
)
warn(
    "Subnotas arquivadas fora do MOC arquivado",
    archived_orphans,
    lambda r: r,
)
warn(
    "Locais de locais/geopolitica/ fora do MOC geopolítico",
    geopolitics_missing,
    lambda r: r,
)
timeline_path = os.path.join(VAULT, "historia", "linha_do_tempo.md")
timeline = read(timeline_path) if os.path.exists(timeline_path) else ""
hist_fora = []
for path in files:
    r = rel(path)
    partes = r.split(os.sep)
    if len(partes) == 3 and partes[0] == "historia" and partes[1] in ("eras", "eventos"):
        nome = os.path.splitext(partes[2])[0]
        if f"[[{nome}]]" not in timeline and f"[[{nome}|" not in timeline:
            hist_fora.append(r)
section(
    "Eras/eventos fora da linha do tempo",
    hist_fora,
    lambda r: r,
)
section(
    "Subnotas de MOC sem tag #personagem/...",
    subnotes_without_tag,
    lambda r: r,
)
subnotes_over = []
for path in files:
    r = rel(path)
    partes = r.split(os.sep)
    if len(partes) == 3 and partes[0] == "personagens" and "archived" not in partes:
        n = evo_paragraphs(read(path))
        if n > MAX_SUB:
            subnotes_over.append((n, r))
warn(
    f"Subnotas ativas acima de {MAX_SUB} parágrafos (dividir antes de arquivar)",
    sorted(subnotes_over, reverse=True),
    lambda r: f"{r[0]:2} parágrafos  {r[1]}",
)
warn(
    f"Notas de personagem acima de {MAX_UNICA} parágrafos sem H3 (estruturar em fases)",
    sorted(root_over, reverse=True),
    lambda r: f"{r[0]:2} parágrafos  {r[1]}",
)
warn(
    f"Notas acima do teto de palavras ({MAX_PAL} padrão / {MAX_PAL_REF} referência)",
    sorted(long_notes, reverse=True),
    lambda r: f"{r[0]:4} palavras (teto {r[1]})  {r[2]}",
)
section(
    "Nomes de arquivo/pasta com caracteres proibidos (\\ : * ? \" < > | # ^ [ ])",
    bad_names,
    lambda r: r,
)
section(
    "Resumos com nome ou H1 fora do padrão",
    resumo_nome,
    lambda r: f"{r[0]}: {r[1]}",
)
section(
    "Resumos ausentes até o capítulo processado",
    missing_resumos,
    lambda r: f"capítulo {r:04d}",
)
print()
if problems == 0:
    if warnings:
        print(f"RESULTADO: vault limpo ({warnings} aviso(s); não bloqueiam).")
    else:
        print("RESULTADO: vault limpo.")
    sys.exit(0)
print(f"RESULTADO: {problems} problema(s).")
sys.exit(1)
PY

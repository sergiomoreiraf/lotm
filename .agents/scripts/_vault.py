"""Utilitários compartilhados por chapter-entities.sh e read-note.sh.

Módulo de apoio (não é executável). Os demais scripts mantêm suas próprias
cópias; migrá-los para cá é opcional.
"""
import os
import re
import unicodedata

SKIP_DIRS = {".git", ".obsidian", ".agents"}


def norm(text):
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return text.casefold().strip()


def read(path):
    with open(path, encoding="utf-8", errors="ignore") as handle:
        return handle.read()


def front_of(text):
    return text[3:text.find("\n---", 3)] if text.startswith("---") else ""


def parse_list(front, key):
    items, active = [], False
    for line in front.split("\n"):
        if line.startswith(key + ":"):
            inline = line.split(":", 1)[1].strip()
            if inline.startswith("[") and inline.endswith("]"):
                items += [x.strip().strip("\"'") for x in inline.strip("[]").split(",")]
            active = True
        elif active and line.strip().startswith("-"):
            items.append(line.split("-", 1)[1].strip().strip("\"'").split(" #")[0].strip())
        elif active and line.strip() and not line.startswith((" ", "\t")):
            active = False
    return [i for i in items if i]


def teto_palavras(text):
    """Teto de palavras do tipo: 800 padrão; 1.200 para nota de referência."""
    padrao = int(os.environ["LOTM_MAX_PALAVRAS"])
    referencia = int(os.environ["LOTM_MAX_PALAVRAS_REFERENCIA"])
    tipos = set(os.environ["LOTM_TIPOS_REFERENCIA"].split())
    for tag in parse_list(front_of(text), "tags"):
        if tag.split("/")[0] in tipos:
            return referencia
    return padrao


def evo_blocks(text):
    """Retorna (início, fim, blocos) do corpo de `## Evolução narrativa`, ou None."""
    m = re.search(r"^## Evolução narrativa[ \t]*\n", text, re.M)
    if not m:
        return None
    fim = re.search(r"^## ", text[m.end():], re.M)
    end = m.end() + fim.start() if fim else len(text)
    corpo = text[m.end():end]
    blocos = [b.strip("\n") for b in re.split(r"\n\s*\n", corpo) if b.strip()]
    return m.end(), end, blocos


def is_heading(block):
    return block.lstrip().startswith("###")


def count_paragraphs(text):
    r = evo_blocks(text)
    return None if r is None else len([b for b in r[2] if not is_heading(b)])


def evo_words(text):
    """Palavras do corpo de `## Evolução narrativa` (0 se não existir)."""
    r = evo_blocks(text)
    return 0 if r is None else len(" ".join(r[2]).split())


def iter_notes(vault, include_archived=False):
    """Gera (rel, base, text) das notas do cofre (sem ocultas)."""
    for dirpath, dirnames, filenames in os.walk(vault):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS
                       and (include_archived or d != "archived")]
        for name in sorted(filenames):
            if not name.endswith(".md") or name.startswith("."):
                continue
            path = os.path.join(dirpath, name)
            yield os.path.relpath(path, vault), os.path.splitext(name)[0], read(path)


def resolve(vault, term):
    """Resolve nome de arquivo, alias ou caminho relativo. Retorna lista de rel."""
    if term.endswith(".md") and os.path.isfile(os.path.join(vault, term)):
        return [term]
    alvo = norm(term)
    exatos, por_alias = [], []
    for rel, base, text in iter_notes(vault, include_archived=True):
        if norm(base) == alvo:
            exatos.append(rel)
        elif any(norm(a) == alvo for a in parse_list(front_of(text), "aliases")):
            por_alias.append(rel)
    return exatos or por_alias

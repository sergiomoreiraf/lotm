---
name: lotm-splitter
description: Divide uma nota temática (lore, artefato, organização, deus, local, caminho, sequência, ingrediente ou navio) com seções H2 em um índice meta/moc e subnotas atômicas em <tipo>/<slug>/, movendo o conteúdo sem resumir. Use quando o usuário pedir "divida a nota <Nome> em subnotas por seção" ou quando a manutenção indicar uma nota de referência acima do teto com seções temáticas naturais.
---

# lotm-splitter

Divide uma nota temática em **índice + subnotas**. Operação única, manual ou chamada pela manutenção. É **lossless**: move o conteúdo, não resume.

## Quando usar / não usar

- **Usar:** nota de referência (`lore`, `artefato`, `organizacao`, `deus`, `local`, `caminho`, `sequencia`, `ingrediente`, `navio`) acima do teto do tipo, com 2+ H2 temáticas e conteúdo atual.
- **Não usar:** nota com `## Evolução narrativa` (histórico cronológico → `lotm-archiver`/`lotm-promoter`); personagem (→ `lotm-promoter`); nota já `meta/moc`/`meta/subnota`; nota em `archived/`; uma única seção; seções que não são independentes.

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3). A nota precisa estar no Git (HEAD/staged); a reversão é `git restore`, feita pelo humano. Não há backup manual.

## Pré-condições (pare e reporte)

1. A nota existe e o caminho/tipo está claro; sem ambiguidade.
2. Tem tag de tipo (lore, artefato, organização, deus, local, caminho, sequência, ingrediente ou navio), **não** `personagem` e **não** `meta/moc`/`meta/subnota`.
3. Sem `## Evolução narrativa`.
4. 2+ H2 de conteúdo; cada seção cabe no teto do tipo (800/1.200 em `limits.sh`). Se não couber, pare e recomende o `summarizer` ou uma subdivisão.
5. A nota está no Git (HEAD/staged).
6. A pasta `<tipo>/<slug>/` ainda não existe; os títulos das subnotas estão livres (`check-name.sh`).

## Fluxo

1. **Ler** a nota inteira (`read-note.sh "<Nome>" --full`).
2. **Planejar**:
   - Uma subnota por H2. Título = H2; se for genérico (ex.: "Funcionamento"), prefixe com o assunto (ex.: "Funcionamento da <Nota>").
   - Cada linha do índice descreve o **escopo/operação** da subnota (o que muda ali), com a primeira cláusula distinta; não repita o mesmo nome próprio nas linhas vizinhas.
   - Pasta: `slug.sh "<Título da nota>"`; subnotas em `<tipo>/<slug>/`.
   - Verifique colisões de nome; sufixe com o assunto se necessário.
3. **Criar a pasta e as subnotas**:
   - Frontmatter: `tags: - <tipo>` e `- meta/subnota`.
   - H1 = título da subnota; intro de 1 frase com o escopo; conteúdo da H2 (sem o heading H2; H3 internos ficam).
   - Mover o texto **como está**: não resumir, não reordenar, não remover links.
4. **Reescrever a nota pai como índice**:
   - Frontmatter: mantenha a tag de tipo e acrescente `- meta/moc`.
   - Mantenha a introdução.
   - Substitua as seções por `## Seções` e uma linha por subnota: `- [[Título|Exibição]] — <escopo>`.
   - Não deixe conteúdo duplicado no índice.
5. **Validar**:
   - `validate.sh --brief`: as checagens de splitter (pasta com índice, subnota com tag, subnota no índice) e os links.
   - `check-size.sh`: índice e subnotas abaixo do teto do tipo (o audit mostra o teto).
   - `chapter-entities.sh <último capítulo>`: as subnotas não aparecem como entidades; o índice aparece.
   - `read-note.sh "<Nota>"` e uma subnota: índice e conteúdo.
6. **Reportar**: nota pai, pasta, subnotas criadas, linhas do índice e resultado do validate.

## Regras

- **Sem perda:** o splitter não resume; se o conteúdo precisa encurtar, é o `summarizer` (com autorização), depois.
- **Parágrafos:** o splitter não reescreve; se um parágrafo longo já existia, ele fica. A manutenção/`summarizer` pode quebrá-lo depois.
- **Título/escopo:** o primeiro bloco de cada linha do índice é o discriminador; a intro da subnota repete o escopo.
- **Tags:** índice `tipo` + `meta/moc`; subnotas `tipo` + `meta/subnota`. `meta/subnota` é exclusiva.
- **Navegação:** o tracker chega ao índice (`meta/moc`) e segue o link; a subnota não é entidade independente.
- **Validação de pasta:** a pasta é `<tipo>/<slug>/`; o índice fica em `<tipo>/<Título>.md`. O `validate.sh` acusa pasta sem índice, subnota sem tag e subnota fora do índice.

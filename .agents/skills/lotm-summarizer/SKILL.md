---
name: lotm-summarizer
description: Condensa uma nota acima do teto do tipo, removendo rotina, repetição e detalhe dispensável sem perder fatos ou links. É lossy. Use quando o usuário pedir "condense a nota <Nome>" ou quando a manutenção propuser e o usuário autorizar. Nunca no fluxo de capítulo.
---

# lotm-summarizer

Condensa **uma** nota por vez. É a única operação lossy; a manutenção só a chama com autorização explícita. O tracker nunca a usa.

## Quando usar / não usar

- **Usar:** nota acima do teto do tipo, sem corte natural (sem H2 temáticas nem Evolução antiga), que o usuário aceita encurtar.
- **Não usar:** nota com `## Evolução narrativa` → `lotm-archiver` modo `history`; nota temática com H2 → `lotm-splitter`; personagem que ainda vai aparecer → `lotm-promoter`; nota-mestra, MOC, histórico ou `archived`; nota já dentro do teto.
- Na dúvida entre promoter e summarizer: se o personagem ainda recebe capítulos, promoter.

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3). A nota precisa estar no Git; a reversão é `git restore`, feita pelo humano.

## Pré-condições

1. **Autorização explícita:** pedido direto do usuário ou "sim" da manutenção no diálogo. Sem isso, não altere.
2. A nota existe; não é nota-mestra, MOC, histórico ou `archived`; pode ser `meta/subnota`.
3. Acima do teto do tipo (800/1.200; `.agents/scripts/limits.sh`).
4. A nota está no Git (HEAD/staged).
5. Se for personagem recorrente, pare e recomende o promoter.

## Fluxo

1. Leia o protocolo `references/condensacao.md` e a nota inteira (`read-note.sh "<Nome>" --full`).
2. Siga o planejamento do protocolo: liste fatos, decisões, revelações, datas, identidades e `[[links]]` a preservar; os blocos de rotina/repetição a remover; e a meta (600–700 para 800; 900–1.100 para 1.200).
3. Reescreva a nota uma vez conforme as regras de preservação/remoção do protocolo: um momento por parágrafo, sem novos fatos, sem inferência, sem marcadores de capítulo.
4. Pare se um fato não couber: não force; recomende archiver, splitter ou exceção.
5. Rode `validate.sh --brief` e `check-size.sh`; confira os links e o antes/depois.
6. Relate: palavras antes/depois, o que saiu, links preservados e validação; o usuário revisa o `git diff` e commita.

## Regras

- **Lossy:** a perda é esperada; o usuário valida.
- **Uma nota por vez**; sem Git de escrita; o histórico é o Git.
- Se for `meta/subnota`, preserve a tag e o link no índice.

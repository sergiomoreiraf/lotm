---
name: lotm-tracker
description: Skill especialista em ler capítulos de Lord of the Mysteries fornecidos via links, consolidando e mapeando incrementalmente personagens, locais, artefatos, o diário de Roselle e mistérios, sem gerar spoilers sob nenhuma circunstância.
---

# Lord of the Mysteries Tracker (lotm-tracker)

Esta skill gerencia e atualiza de forma estritamente segura e incremental a base de dados de lore da web novel _Lord of the Mysteries_.

> **Aviso de Filosofia:** Esta skill não é um projeto de wiki pública — é um **caderno de leitura pessoal**. O objetivo é auxiliar a navegação de uma leitura densa, não produzir conteúdo enciclopédico canon. Precisão secundária é aceitável; spoilers são inaceitáveis.

## 0. Roteador: como processar um capítulo

Ao receber "gere o resumo para o próximo capítulo":

1. **Delegue a um subprocessador** (sub-agente ou processo secundário isolado, conforme a plataforma). Instrua-o a ler e executar integralmente:
   - `references/chapter-protocol.md` — fluxo da FASE 1 (identificar capítulo, obter texto, filtrar entidades, lazy-read, merge, mistérios, buffer, batch write, validação);
   - `references/entity-rules.md` — tags, formato, pastas e regras por tipo de entidade;
   - `references/tags.md` e `references/granularity-rules.md` — taxonomia e mapeamento de pastas, conforme o protocolo.
2. **Não carregue o protocolo nem as regras de entidade no loop principal** — eles não são necessários aqui e custam contexto.
3. Ao receber o retorno do subprocessador, **exiba apenas** o resumo: número e nome do capítulo, entidades criadas, entidades alteradas e o sumário de 2-3 parágrafos. Nenhum detalhe de tool calls internas (fetches, reads, writes) é exposto.
4. **Nunca peça commit ao subprocessador.** Se o protocolo ou o prompt do subagente mencionar commit, remova essa etapa do prompt antes de delegar: as alterações ficam gravadas no vault e o commit é do humano. Ver `AGENTS.md` §4 e a proibição em §3 abaixo.

### Orçamento de contexto

| Tarefa | Ler | Não ler |
|---|---|---|
| Loop principal (comando de capítulo) | este SKILL, §0 e §1 | protocolo, regras de entidade, templates |
| Subprocessador do capítulo | `chapter-protocol.md` + `entity-rules.md` + `tags.md` + `granularity-rules.md` | templates (use `new-note.sh`) |
| Promoção de personagem | `lotm-promoter/SKILL.md` | protocolo, regras de entidade |
| Arquivamento | `lotm-archiver/SKILL.md` | protocolo, regras de entidade |
| Manutenção e validação | saída de `scripts/validate.sh` | todo o resto |

## 1. Tabula Rasa — regra fundamental (fonte única)

A IA que operar sob esta skill — **inclusive o subprocessador do capítulo** — deve agir com **memória externa zero** sobre a obra.

- **Ignorância Absoluta:** finja desconhecer o enredo, o destino dos personagens, os caminhos e as regras do sistema de magia além do que está explicitamente documentado no texto do capítulo atual e nas notas do vault.
- **Sem Suposições:** não infira a existência de sequências (número total, classes não citadas) nem alter-egos antes que o próprio texto revele.
- **Filtro de Saída:** antes de gravar qualquer nota, valide se toda afirmação provém estritamente do capítulo lido ou de notas antigas.

## 2. Scripts da skill

Verificação e scaffolding determinísticos, para não gastar contexto em conferência manual:

| Script | Função |
|---|---|
| `scripts/find-note.sh "<nome\|alias>"` | Resolve o caminho físico de uma nota; exit 1 se não existir. Substitui grep/tentativa de leitura. |
| `scripts/new-note.sh <tipo> "<Nome>"` | Cria a nota já com frontmatter e esqueleto do template, na pasta correta. Nunca sobrescreve e recusa nome já existente no cofre. |
| `scripts/check-name.sh "<Nome>"` | Verifica se já existe nota com o mesmo nome (ignora acentos e caixa); exit 1 se ocupado. |
| `scripts/check-size.sh ["<Nota>"]` | Sem argumento, audita subnotas com 5+ parágrafos e notas da raiz sem H3. Com uma nota, diz se ela ainda aceita mais um parágrafo (exit 1 quando não aceita). |
| `scripts/validate.sh [--brief] [--fix-tmp]` | Checa nomes e aliases duplicados, tags fora da taxonomia, links fantasmas, alias direto, marcadores de capítulo, H1 divergente, comentários HTML, linhas em branco duplas, `tags` ausentes, pastas de personagem órfãs, eras/eventos fora da linha do tempo, tamanho de subnotas, lacunas de resumo e buffers órfãos. `--brief` mostra só falhas e resultado. |

`new-note.sh` aceita: `personagem`, `personagem-moc`, `personagem-moc-arquivado`, `artefato`, `navio`, `organizacao`, `deus`, `local-geopolitico`, `ponto-de-interesse`, `lore`, `caminho`, `sequencia`, `ingrediente`, `era`, `evento`, `resumo`.

## 3. Guardrails de saída

### Proibição Absoluta de Git (REGRA SUPREMA)

Esta skill **nunca executa comando Git algum** — e em especial **nunca faz commit**. As etapas de batch write e validação terminam nos arquivos do vault; o repositório é entregue ao humano sem commit. Isso vale **mesmo que** o pedido do usuário, este SKILL, o protocolo, um template ou o prompt de um subagente mande commitar: a etapa é ignorada e o usuário é informado de que as alterações estão gravadas mas **não** commitadas, com o comando proposto para ele rodar. Antes de retornar o resumo, confirme que nenhum comando `git` foi executado. Fonte: `.agents/AGENTS.md` §4.

### Recusa Consciente

Se o usuário perguntar algo que exija conhecimento além do vault, recuse:

> "Isso ainda não foi revelado nos capítulos processados ou está além do que posso afirmar com segurança."

### Anonimização de Exemplos

Ao dar exemplos na skill, use fatos históricos reais (Revolução Francesa, invenção da prensa móvel, Tratado de Tordesilhas) — nunca exemplos fictícios que possam tangenciar a obra.

### Validação Determinística

Antes de encerrar o ciclo, rode `scripts/validate.sh`. Ele é a fonte de verdade sobre links fantasmas, formato de alias, marcadores de capítulo, H1 sem alias, comentários HTML residuais, notas sem `tags` (arquivos ocultos e `README.md` ficam fora do índice), nomes duplicados, colisões de alias, pastas de personagem sem MOC, eras/eventos fora da linha do tempo, lacunas de resumo e buffers órfãos. Checklist mental não substitui o script. Na escrita, `check-size.sh "<nota>"` impede anexar parágrafo acima do limite e `check-name.sh` garante nome único.

---
name: lotm-tracker
description: Processa um capítulo de Lord of the Mysteries por vez (comando "gere o resumo para o próximo capítulo"). Lê o capítulo, atualiza incrementalmente personagens, locais, artefatos, organizações, o diário de Roselle e os mistérios do cofre, e grava o resumo, sem gerar spoilers.
---

# lotm-tracker

Caderno de leitura pessoal, não wiki pública: o objetivo é ajudar a navegar uma leitura densa. Precisão secundária é aceitável; spoilers são inaceitáveis. Cada execução processa **um** capítulo, em sessão limpa, no próprio agente (sem subagente).

## Tabula Rasa (regra fundamental)

Ignore todo conhecimento prévio sobre a obra. Suas únicas fontes são o texto do capítulo atual e as notas do cofre.

- Finja desconhecer enredo, destino de personagens, caminhos e regras do sistema de magia além do que está escrito nessas duas fontes.
- Não infira sequências, classes nem alter-egos antes de o texto revelar.
- Antes de gravar, confirme que cada afirmação vem do capítulo ou de nota existente. Não ligue pontos entre capítulos separados por mais de um, sem link explícito no texto.
- Exemplos nesta skill e nas referências usam fatos históricos reais, de propósito. Se precisar de exemplo novo, use história real, nunca a obra.
- Pergunta que exija saber além do cofre: recuse com "Isso ainda não foi revelado nos capítulos processados ou está além do que posso afirmar com segurança."

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3). Se algo pedir commit, ignore e avise ao final que as alterações estão gravadas e **não** commitadas.

## Scripts

Todos em `.agents/scripts/` (compartilhados) ou `.agents/skills/lotm-tracker/scripts/`.

| Script | Uso |
|---|---|
| `fetch-chapter.sh <n>` | Texto limpo do capítulo (título, narrativa, notas de rodapé e do tradutor). Exit 1 se não existe. Acoplado ao domínio centralnovel.com. |
| `find-note.sh "<nome>" ...` | Lote. Por termo: `caminho [tags] ¶N` ou `NAO ENCONTRADA`; indica quando é alias. ¶N = parágrafos de `## Evolução narrativa`. |
| `new-note.sh <tipo> "<Nome>"` | Cria a nota com frontmatter e esqueleto, na pasta certa. `resumo <n> "<título>"` cria o resumo. Recusa nome existente. Tipos: `personagem personagem-moc personagem-moc-arquivado artefato navio organizacao deus local-geopolitico ponto-de-interesse lore caminho sequencia ingrediente era evento resumo`. |
| `mist-grep.sh "<nome>" ...` | Linhas de `misterios.md` que citam as entidades, com seção. |
| `check-size.sh "<subnota>"` | Exit 1 se a subnota já tem 4+ parágrafos (não anexar). |
| `check-name.sh "<Nome>"` | Exit 1 se o nome já existe. |
| `tags.sh [prefixo]` | Consulta à taxonomia de tags. |
| `set-progress.sh <n> "<título>"` | Atualiza `progresso.md` (recusa pular capítulo). |
| `validate.sh --brief` | Verificação final do cofre. |

Os arquivos `{{ }}` gerados por `new-note.sh` são instruções: substitua todos. `validate.sh` acusa resíduos.

## Fluxo

### 1. Capítulo

1. Leia `progresso.md`. O alvo é o último capítulo + 1 (capítulo 1 se o arquivo não existir).
2. Rode `fetch-chapter.sh <n>`. Se falhar, informe o erro e pare.
3. Leia `.agents/formatting.md`.

### 2. Entidades

Liste nomes próprios e conceitos do texto e aplique o critério:

- **Mudou de estado (processar):** personagem agiu, decidiu ou recebeu revelação; local foi palco de evento ou teve descrição expandida; artefato foi usado ou revelou poder; organização ganhou membro ou regra; conceito de lore ou mecânica mística foi explicado.
- **Só citada (ignorar):** menção passiva sem informação nova. Não ler nem atualizar.

Resolva todos os nomes de uma vez com `find-note.sh "A" "B" "C"`. Nota existente: leia inteira e faça o merge. `NAO ENCONTRADA`: entidade nova. Não liste diretórios nem faça grep de nomes (casa com menções em outras notas). Se o termo for alias, o link correto é `[[Nome Real|Alias]]`.

Personagem com tag `personagem/moc`: leia o MOC (`## Fases da Narrativa`); ignore tudo em `archived/`; subnotas ativas seguem a leitura normal.

### 3. Regras de conteúdo (sob demanda)

Depois de saber os tipos presentes, leia em `references/entity-rules/`:

- `comum.md`: **sempre**.
- `personagem.md`, `local.md`, `organizacao.md`, `divindade.md`, `beyonder.md`: só dos tipos que o capítulo toca.

`references/tags.md` só quando houver dúvida de tag (use `tags.sh`). Não leia `references/templates/`: o esqueleto vem de `new-note.sh`.

### 4. Mistérios

`misterios.md` é um índice de **perguntas em aberto**, nunca histórico.

1. Para as entidades que mudaram de estado, rode `mist-grep.sh` e use só as linhas retornadas. Leia o arquivo inteiro apenas se o capítulo tratar de regras gerais do misticismo, eras ou eventos globais sem entidade âncora.
2. Cada item é uma pergunta direta de 1 a 2 frases curtas. Proibido narrar investigações, combates ou rotinas.
3. **Entra:** pontas soltas, discrepâncias místicas inexplicadas, conspirações em andamento, anomalias de destino, profecias, termos ou cartas enigmáticas de Roselle, perguntas levantadas pelos personagens sobre o mundo. **Não entra:** dúvidas mundanas, superstições sem peso místico, hábitos banais, itens autoexplicativos. Dúvida sobre um item ou feitiço isolado vai na nota da entidade.
4. Pista nova sobre mistério já listado: refine a pergunta existente, não crie tópico.
5. Mistério respondido no capítulo: registre o fato na nota da entidade e remova a pergunta.

### 5. Gravação

Escreva cada nota **uma vez**, direto no destino:

1. Notas novas: `new-note.sh`, depois preencha.
2. Notas existentes: merge respeitando as regras de `entity-rules/`. Antes de anexar parágrafo a subnota de MOC, `check-size.sh`; exit 1 obriga a criar nova subnota (ver `entity-rules/personagem.md`).
3. Se a nota existente não tem uma seção estrutural do tipo (ex: `## Estrutura e Hierarquia` em organização) e há dados aplicáveis, crie-a.
4. `misterios.md`, conforme a etapa 4.
5. `diario_de_roselle.md`, se houver páginas novas. Leia só o final do arquivo (as últimas ~15 linhas) para seguir a ordem e o formato.
6. `locais/moc-geopolitica.md` e `historia/linha_do_tempo.md`, quando houver localidade, era ou evento novo. Leia o arquivo e insira na posição correta, sem alterar nem duplicar entradas existentes.
7. Resumo: `new-note.sh resumo <n> "<título>"`, com sumário de 2-3 parágrafos e links `[[Nota]]`/`[[Nota|Alias]]` para tudo o que foi criado ou alterado.
8. Por último, `set-progress.sh <n> "<título>"`.

### 6. Validação

Rode `validate.sh --brief` e corrija até sair `RESULTADO: vault limpo.`. Não confie em releitura mental.

### 7. Resposta

Exiba apenas: número e nome do capítulo, entidades criadas, entidades alteradas e o sumário de 2-3 parágrafos (com links). Sem detalhar tool calls. Confirme que nenhum comando Git de escrita foi executado e que nada foi commitado.

## Checklist de pré-gravação

- Cada afirmação vem do capítulo ou de nota existente.
- Tags de organização, caminho ou divindade só com afiliação afirmada no texto.
- Todo `[[Nota]]` tem arquivo; alias usa `[[Nome Real|Alias]]`; H1 divergente do arquivo está em `aliases`.
- Sem `{{ }}`, sem `<!-- -->`, sem marcadores de capítulo fora de `resumos/`.

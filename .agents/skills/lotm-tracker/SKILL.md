---
name: lotm-tracker
description: Processa um capítulo de Lord of the Mysteries por vez (comando "gere o resumo para o próximo capítulo"). Lê o capítulo, atualiza incrementalmente personagens, locais, artefatos, organizações, o diário de Roselle e os mistérios do cofre, e grava o resumo, sem gerar spoilers.
---

# lotm-tracker

Caderno de leitura pessoal, não wiki pública: o objetivo é ajudar a navegar uma leitura densa. Precisão secundária é aceitável; spoilers são inaceitáveis. Cada execução processa **um** capítulo, em sessão limpa, no próprio agente (sem subagente).

## Tabula Rasa (regra fundamental)

Suas únicas fontes são o texto do capítulo atual e as notas do cofre. Ignore todo conhecimento prévio sobre a obra.

- Não infira sequências, classes, alter-egos, destinos nem regras do sistema de magia antes de o texto revelar.
- Só afirme uma relação (identidade, afiliação, causa) se o capítulo atual ou uma nota existente a declarar.
- Antes de gravar, confirme que cada afirmação vem do capítulo ou de nota existente.

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3).

## Scripts

Em `.agents/scripts/` (compartilhados) e `.agents/skills/lotm-tracker/scripts/`.

| Script | Uso |
|---|---|
| `fetch-chapter.sh <n>` | Texto limpo do capítulo, começando por `# Capítulo N - Título`, com cache em `/tmp/lotm-cache`. Exit 1 se não existe. Acoplado ao domínio centralnovel.com. |
| `chapter-entities.sh <n>` | Cruza o capítulo com o cofre: `EXISTENTES` (caminho, tags, ¶N, alias), `PARCIAIS` (nome citado só em parte) e `CANDIDATAS` (sem nota). Heurístico. |
| `find-note.sh "<nome>" ...` | Lote. Resolve nomes e aliases pontuais que o `chapter-entities.sh` não cobriu. |
| `read-note.sh "<nome>"` | Lê a nota. Corta só `## Evolução narrativa` longa (mostra os últimos parágrafos e avisa o que omitiu); as demais seções saem inteiras. `--full` lê tudo; `--tail N` ajusta. |
| `new-note.sh <tipo> "<Nome>"` | Cria a nota no formato canônico e imprime o esqueleto. `resumo <n>` cria o resumo (o título vem do capítulo). `personagem-subnota "<Título>" "<Personagem>" [handle]` cria a subnota e a linha no MOC. Recusa nome existente. Tipos: `new-note.sh` sem argumentos. |
| `mist-grep.sh "<nome>" ...` | Linhas de `misterios.md` que citam as entidades, com seção. |
| `check-size.sh "<subnota>"` | Exit 1 se a subnota está no teto de parágrafos (não anexar). |
| `check-name.sh "<Nome>"` | Exit 1 se o nome já existe. |
| `tags.sh [prefixo]` | Consulta à taxonomia de tags. |
| `set-progress.sh <n>` | Atualiza `progresso.md` (recusa pular capítulo; título vem do capítulo). |
| `archive-notes.sh due` | Lista MOCs com subnotas ativas demais. |
| `validate.sh --brief` | Verificação final do cofre. |

Os trechos `{{ }}` gerados por `new-note.sh` são instruções: substitua todos. `validate.sh` acusa resíduos.

## Fluxo

### 1. Capítulo

1. Leia `progresso.md`. O alvo é o último capítulo + 1 (capítulo 1 se o arquivo não existir).
2. Rode `fetch-chapter.sh <n>` e leia o texto. Se falhar, informe o erro e pare.
3. Leia `.agents/formatting.md`.

### 2. Entidades

1. Rode `chapter-entities.sh <n>`. Complete com `find-note.sh` só o que faltar. Não liste diretórios nem faça grep de nomes (casa com menções em outras notas).
2. Aplique o critério a cada entidade:
   - **Mudou de estado (processar):** personagem agiu, decidiu ou recebeu revelação; local foi palco de evento ou teve descrição expandida; artefato foi usado ou revelou poder; organização ganhou membro ou regra; conceito de lore ou mecânica mística foi explicado.
   - **Só citada (ignorar):** menção passiva sem informação nova. Não ler nem atualizar.
3. Nota existente: leia com `read-note.sh` e faça o merge. Alias: o link é `[[Nome Real|Alias]]`. `PARCIAIS` e `CANDIDATAS` são pistas, não decisões: sobrenome ou nome solto costuma ser entidade que já existe; confirme no texto.
4. Personagem com tag `personagem/moc`: leia o MOC (`## Fases da Narrativa`) e as subnotas ativas; ignore tudo em `archived/`.

### 3. Regras de conteúdo (sob demanda)

Depois de saber os tipos presentes, leia em `references/entity-rules/`:

- `comum.md`: **sempre**.
- `personagem.md`, `local.md`, `organizacao.md`, `divindade.md`, `beyonder.md`: só dos tipos que o capítulo toca.

`references/tags.md` só com dúvida de tag (use `tags.sh`). Não leia `references/templates/`: o esqueleto vem de `new-note.sh`.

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
2. Notas existentes: merge respeitando `entity-rules/`.
   - Personagem MOC: o conteúdo novo vai para a **última** subnota listada em `## Fases da Narrativa`. Antes de anexar, `check-size.sh "<subnota>"`; exit 1 obriga a criar a próxima com `new-note.sh personagem-subnota` e substituir a mini-descrição `{{ }}` da linha criada no MOC.
3. Se a nota existente não tem uma seção estrutural do tipo (ex: `## Estrutura e Hierarquia` em organização) e há dados aplicáveis, crie-a.
4. `misterios.md`, conforme a etapa 4.
5. `diario_de_roselle.md`, se houver páginas novas. Leia só as últimas ~15 linhas para seguir a ordem e o formato.
6. `locais/moc-geopolitica.md` e `historia/linha_do_tempo.md`, quando houver localidade, era ou evento novo. Leia o arquivo e insira na posição correta, sem alterar nem duplicar entradas existentes.
7. Resumo: `new-note.sh resumo <n>`, com sumário de 2-3 parágrafos e links `[[Nota]]`/`[[Nota|Alias]]` para tudo o que foi criado ou alterado.
8. `set-progress.sh <n>`.

### 6. Arquivamento

Rode `archive-notes.sh due`. Para cada MOC listado, execute o fluxo de `.agents/skills/lotm-archiver/SKILL.md` com o `--keep` impresso, reaproveitando o que já leu nesta sessão. MOC marcado `LOTE GRANDE`: não arquive; avise ao final para o usuário rodar o archiver à parte.

### 7. Validação

Rode `validate.sh --brief` e corrija até sair `RESULTADO: vault limpo.`. Não confie em releitura mental.

### 8. Resposta

Exiba somente: número e título do capítulo, e o resultado do `validate.sh`. O resumo já está no arquivo; não o repita.

## Antes de gravar

Confirme que cada afirmação vem do capítulo ou de nota existente, e que tags de organização, caminho ou divindade só entram com afiliação afirmada no texto. Links, H1, `{{ }}` e marcadores de capítulo ficam por conta do `validate.sh`.

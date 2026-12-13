# Lord of the Mysteries - Caderno de Leitura

Este repositório é um cofre do **Obsidian** estruturado como um caderno de leitura pessoal e assistido por IA para a web novel _Lord of the Mysteries_.

## 📁 Estrutura do Vault

- `personagens/` — Notas e MOCs de personagens.
- `artefatos/` — Itens místico-selados e efeitos.
- `deuses/` — Divindades.
- `beyonders/` — Caminhos, sequências e ingredientes.
- `locais/` — Geopolítica e pontos de interesse (POIs).
- `navios/` — Embarcações nomeadas, comuns, piratas ou místicas.
- `historia/` — Linha do tempo central, eras e conflitos.
- `organizacoes/` — Sociedades secretas e agências oficiais.
- `lore/` — Conceitos gerais (moedas, rituais, idiomas).
- `resumos/` — Sintetização dos capítulos processados.

## 🧭 Notas-Mestras

- [[misterios|Mistérios em Aberto]] — índice de perguntas ainda sem resposta.
- [[diario_de_roselle|Diário de Roselle]] — páginas do diário, na ordem em que são reveladas.
- [[linha_do_tempo|Linha do Tempo Histórica]] — cronologia das eras e eventos.
- [[moc-geopolitica|MOC Geopolítico]] — hierarquia de continentes, países, cidades e bairros.

## ✅ Validação

Toda alteração no cofre termina com a checagem determinística:

```bash
bash .agents/scripts/validate.sh --brief
```

O script é a fonte de verdade sobre links fantasmas, nomes duplicados, aliases repetidos ou que colidem com nome de nota, tags fora da taxonomia, placeholders `{{ }}` residuais, seções vazias, lacunas de resumo e avisos de tamanho (800 palavras padrão; 1.200 para nota de referência). **ERRO bloqueia; AVISO não bloqueia** — tamanho de nota, seção vazia e órfão arquivado aparecem no relatório, mas o resultado continua `vault limpo`. A condensação de nota acima do teto é uma tarefa de manutenção (manual), nunca do processamento de capítulo. Apoios em `.agents/scripts/`: `limits.sh` (limites de tamanho, fonte única), `check-name.sh`, `check-size.sh` (auditoria estrutural), `find-note.sh`, `read-note.sh` (leitura com corte e aviso de nota grande), `chapter-entities.sh` (cruza um capítulo com o cofre), `slug.sh`, `tags.sh`, `mist-grep.sh`, `set-progress.sh`, `new-note.sh` (criação canônica) e `archive-notes.sh`.

O cache do capítulo fica em `.agents/tmp/` (ignorado pelo Git); o tracker o apaga ao final. O histórico de alterações é o Git: para revisar ou reverter uma poda, use `git diff`/`git restore` — o commit é do humano. O protocolo de condensação (uso da manutenção, nunca do capítulo) fica em `.agents/skills/lotm-summarizer/references/condensacao.md`.

## 🤖 Automações Assistidas (`.agents/`)

A interação com o cofre é regida por [AGENTS.md](.agents/AGENTS.md) (filosofia, protocolo e uso de Git) e [formatting.md](.agents/formatting.md) (frontmatter, links, estilo), e executada por seis skills. Como `.agents/` fica fora do índice do Obsidian, esses arquivos são referenciados por caminho relativo, não por link wiki.

A IA nunca escreve no repositório Git (sem commit, stash, reset e afins). Comandos de leitura, como `git status` e `git diff`, são permitidos. O commit é sempre seu.

1. **lotm-tracker:** processa um capítulo por vez, em sessão limpa, e atualiza a lore de forma incremental. A regra anti-spoiler (Tabula Rasa) vive na própria skill. Exemplos nas skills e referências usam fatos históricos reais, de propósito; novos exemplos devem seguir isso, nunca a obra. Ao fim, apaga o cache do capítulo (`.agents/tmp/cache`) e valida o cofre; o arquivamento periódico dos MOCs fica com a manutenção. O texto do capítulo vem de `fetch-chapter.sh`, acoplado ao domínio centralnovel.com; se o site mudar, revise o script.
    - _Comando:_ `"gere o resumo para o próximo capítulo"`
2. **lotm-promoter:** promove uma nota única de personagem (tag `#personagem`) para MOC (tag `#personagem/moc`), segmentando o histórico em subnotas atômicas. Exige a nota no Git (a reversão é `git restore`, feita pelo humano) e aciona o arquivador ao final.
    - _Comando:_ `"promova o personagem <Nome>"`
3. **lotm-archiver:** arquiva subnotas ativas de um MOC de personagem, movendo as mais antigas para `archived/` e condensando os resumos no MOC arquivado. Também tem o modo `history` para qualquer nota com `## Evolução narrativa`: move os parágrafos antigos para `<Nome> (Histórico).md` e mantém os últimos na principal. A parte mecânica roda em `archive-notes.sh`.
    - _Comando:_ `"arquive as subnotas de <Nome>"`; histórico: `archive-notes.sh history "<nota>"`
4. **lotm-splitter:** divide uma nota temática (lore, artefato, organização, deus, local) com seções H2 em um índice (`meta/moc`) + subnotas (`meta/subnota`) na pasta `<tipo>/<slug>/`, movendo o conteúdo sem resumir. A validação cobre o par índice↔subnota.
    - _Comando:_ `"divida a nota <Nome> em subnotas por seção"`
5. **lotm-maintenance:** orquestra a manutenção do cofre: lê os avisos de tamanho do `check-size`/`validate`, classifica as notas e aplica archiver/splitter/promoter/H3; o summarizer só com autorização. Manual ou agendada, nunca no fluxo de capítulo.
    - _Comando:_ `"faça a manutenção do cofre"`
6. **lotm-summarizer:** condensa uma nota acima do teto do tipo (lossy), preservando fatos e links; manual ou chamado pela manutenção com autorização explícita. Protocolo em `.agents/skills/lotm-summarizer/references/condensacao.md`.
    - _Comando:_ `"condense a nota <Nome>"`

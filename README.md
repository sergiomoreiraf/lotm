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
- [[diario_de_roselle|Diário de Roselle]] — páginas do diário, em ordem de data.
- [[linha_do_tempo|Linha do Tempo Histórica]] — cronologia das eras e eventos.
- [[moc-geopolitica|MOC Geopolítico]] — hierarquia de continentes, países, cidades e bairros.

## ✅ Validação

Toda alteração no cofre termina com a checagem determinística:

```bash
bash .agents/scripts/validate.sh --brief
```

O script é a fonte de verdade sobre links fantasmas, nomes duplicados, tags fora da taxonomia, placeholders `{{ }}` residuais, seções vazias e lacunas de resumo. Apoios em `.agents/scripts/`: `check-name.sh` (nome único), `check-size.sh` (limite de parágrafos por nota), `find-note.sh` (resolve notas e aliases em lote), `slug.sh`, `tags.sh`, `mist-grep.sh`, `set-progress.sh` e `archive-notes.sh`.

## 🤖 Automações Assistidas (`.agents/`)

A interação com o cofre é regida por [AGENTS.md](.agents/AGENTS.md) (filosofia, protocolo e uso de Git) e [formatting.md](.agents/formatting.md) (frontmatter, links, estilo), e executada por três skills. Como `.agents/` fica fora do índice do Obsidian, esses arquivos são referenciados por caminho relativo, não por link wiki.

A IA nunca escreve no repositório Git (sem commit, stash, reset e afins). Comandos de leitura, como `git status` e `git diff`, são permitidos. O commit é sempre seu.

1. **lotm-tracker:** processa um capítulo por vez, em sessão limpa, e atualiza a lore de forma incremental. A regra anti-spoiler (Tabula Rasa) vive na própria skill. O texto do capítulo vem de `fetch-chapter.sh`, acoplado ao domínio centralnovel.com; se o site mudar, revise o script.
    - _Comando:_ `"gere o resumo para o próximo capítulo"`
2. **lotm-promoter:** promove uma nota única de personagem (tag `#personagem`) para MOC (tag `#personagem/moc`), segmentando o histórico em subnotas atômicas e acionando o arquivador ao final.
    - _Comando:_ `"promova o personagem <Nome>"`
3. **lotm-archiver:** arquiva subnotas ativas de um MOC de personagem, movendo-as para `archived/` e condensando os resumos no MOC arquivado. A parte mecânica roda em `archive-notes.sh`.
    - _Comando:_ `"arquive as subnotas de <Nome>"`

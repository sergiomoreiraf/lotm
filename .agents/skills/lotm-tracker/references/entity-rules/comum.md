# Regras Comuns de Entidade

Valem para toda nota. Regras de tipos específicos ficam nos demais arquivos desta pasta. Formatação visual: `.agents/formatting.md`.

## Mapa tipo → pasta → tag → template

`new-note.sh <tipo> "<Nome>"` já grava a pasta e o esqueleto; as tags saem do template e da taxonomia (`.agents/scripts/tags.sh <prefixo>` consulta `references/tags.md`).

| Tipo (`new-note.sh`) | Pasta | Tag | Regras extras |
|---|---|---|---|
| `era` | `historia/eras/` | `historia/era` | registrar em `historia/linha_do_tempo.md` |
| `evento` | `historia/eventos/` | `historia/conflito` ou `historia/marco` | registrar em `historia/linha_do_tempo.md` |
| `local-geopolitico` | `locais/geopolitica/` | `local/...` | `local.md` |
| `ponto-de-interesse` | `locais/pontos_interesse/` | `local/estabelecimento/...` | `local.md` |
| `organizacao` | `organizacoes/` | `organizacao/oficial` ou `organizacao/secreta` | `organizacao.md` |
| `personagem`, `personagem-moc`, `personagem-moc-arquivado` | `personagens/` | `personagem`, `personagem/moc`, `personagem/moc/arquivado` | `personagem.md` |
| `deus` | `deuses/` | `deus/ortodoxo`, `deus/herege` ou `deus/antigo` | `divindade.md` |
| `artefato` | `artefatos/` | `artefato` | só com propriedade sobrenatural/mística ou fabricação Beyonder/ritualística; armas e objetos comuns não entram. Item sem propriedade revelada só entra se a nota declarar a ausência de efeito |
| `navio` | `navios/` | `navio` | só embarcações nomeadas e relevantes |
| `caminho`, `sequencia`, `ingrediente` | `beyonders/caminhos/`, `sequencias/`, `ingredientes/` | `caminho`, `caminho/sequencia`, `ingrediente` | `beyonder.md` |
| `lore` | `lore/` | `lore` (+ `lore/moeda`) | coletivos e panteões também |
| `resumo` | `resumos/` | `resumo` | abaixo |

Notas-mestras: `misterios.md` (`misterio`), `diario_de_roselle.md` (`diario`), `progresso.md` (`meta/progresso`, exclusiva), `historia/linha_do_tempo.md` (`historia/linha-tempo`, exclusiva), `locais/moc-geopolitica.md` (`meta/moc`).

## Conteúdo

- **Tradução oficial:** toda entidade, caminho e termo usa o nome em português do texto fornecido. Sem tradução apresentada, use o nome exato do texto.
- **Brevidade:** cada nota é um lembrete rápido, com o número de parágrafos que o conteúdo exigir.
- **Sem meta-narrativa:** descreva o fato, não o ato de menção. Proibido abrir parágrafo com "Mencionado como…" ou "É citado como…"; a fonte entra só quando a atribuição for relevante ("Segundo o relato de X").
- **Sem marcadores de capítulo** em nenhuma nota fora de `resumos/` e `progresso.md`: nada de "No Capítulo X" ou "Capítulo Z:".
- **Datas** só no corpo narrativo, nunca no frontmatter, no formato do texto ("1349", "Era do Caos"). A cronologia central é `historia/linha_do_tempo.md`.
- **Seções:** os templates guiam a consistência. Acrescente seções para detalhes únicos e omita as sem informação; nunca deixe seção vazia nem "N/A".
- **Retenção de lore:** mecânica mística explicada vira nota em `lore/`; era citada vira nota em `historia/eras/` mais registro na linha do tempo. Conceito não fica preso na evolução narrativa de quem o explicou.

## Links e nomes

- **Criação obrigatória:** todo `[[Nota]]` escrito precisa de arquivo ao fim do ciclo. Link fantasma é proibido.
- **Nome único no cofre:** o Obsidian resolve links pelo nome do arquivo. `new-note.sh` recusa duplicata (via `check-name.sh`) e `validate.sh` acusa duplicatas e colisões de alias. Arco vivido por mais de um personagem leva o personagem como sufixo: `A Campanha do Egito (Napoleão)` e `A Campanha do Egito (Nelson)`.
- **Aliases:** registre codinomes, títulos alternativos, idiomas e designações temporárias; omita o campo se não houver termo distinto do nome do arquivo.
- **Nome provisório:** sem nome próprio, crie a nota com uma descrição marcante (`[[Homem de Casaco Vermelho]]`). Revelado o nome real, renomeie o arquivo, mova o nome antigo para `aliases`, busque o nome antigo no cofre e atualize os links para `[[Nome Real|Nome Antigo]]`. Se a nota antiga tiver conteúdo substancial, faça merge em vez de renomear.
- **Entidade-pai implícita:** nome composto (`Universidade de Lyon`, `Diário da Família Medici`) exige a nota da entidade-pai (`Lyon`, `Família Medici`), criada ou atualizada no mesmo ciclo.
- **Seções canônicas:** não crie sinônimos de seção que o template já define.

## Resumo de capítulo

Arquivo `resumos/NNNN - título.md` (4 dígitos), criado por `new-note.sh resumo <n> "<título>"`. Conteúdo: sumário narrativo de 2-3 parágrafos, com `[[Nota]]` ou `[[Nota|Alias]]` para todas as entidades e conceitos criados ou alterados no capítulo.

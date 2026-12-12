# Regras Comuns de Entidade

Valem para toda nota; tipos específicos têm arquivo próprio nesta pasta. Formatação: `.agents/formatting.md`.

## Mapa tipo → tag

`new-note.sh <tipo> "<Nome>"` grava a pasta e o esqueleto (tipos: `new-note.sh` sem argumentos). Tags: `.agents/scripts/tags.sh <prefixo>`.

| Tipo | Tag | Regras extras |
|---|---|---|
| `era` | `historia/era` | registrar em `historia/linha_do_tempo.md` |
| `evento` | `historia/conflito` ou `historia/marco` | registrar em `historia/linha_do_tempo.md` |
| `local-geopolitico`, `ponto-de-interesse` | `local/...` | `local.md` |
| `organizacao` | `organizacao/oficial` ou `organizacao/secreta` | `organizacao.md` |
| `personagem`, `personagem-subnota` | `personagem`, `personagem/<handle>` | `personagem.md` |
| `deus` | `deus/ortodoxo`, `deus/herege` ou `deus/antigo` | `divindade.md` |
| `artefato` | `artefato` | só com propriedade sobrenatural/mística ou fabricação Beyonder/ritualística; armas e objetos comuns não entram. Item sem propriedade revelada só entra se a nota declarar a ausência de efeito |
| `navio` | `navio` | só embarcações nomeadas e relevantes |
| `caminho`, `sequencia`, `ingrediente` | `caminho`, `caminho/sequencia`, `ingrediente` | `beyonder.md` |
| `lore` | `lore` (+ `lore/moeda`) | coletivos e panteões também |
| `resumo` | `resumo` | arquivo `NNNN - Título` e H1 `# Capítulo NNNN - Título`; título como no capítulo |

Notas-mestras: `misterios.md` (`misterio`), `diario_de_roselle.md` (`diario`), `progresso.md` (`meta/progresso`, exclusiva), `historia/linha_do_tempo.md` (`historia/linha-tempo`, exclusiva), `locais/moc-geopolitica.md` (`meta/moc`).

## Conteúdo

- **Tradução oficial:** toda entidade, caminho e termo usa o nome em português do texto fornecido. Sem tradução apresentada, use o nome exato do texto.
- **Sem meta-narrativa:** descreva o fato, não o ato de menção. Proibido abrir parágrafo com "Mencionado como…" ou "É citado como…"; a fonte entra só quando a atribuição for relevante ("Segundo o relato de X").
- **Sem marcadores de capítulo** em nenhuma nota fora de `resumos/` e `progresso.md`: nada de "No Capítulo X" ou "Capítulo Z:".
- **Datas** só no corpo narrativo, nunca no frontmatter, no formato do texto ("1349", "Era do Caos"). A cronologia central é `historia/linha_do_tempo.md`.
- **Seções:** o esqueleto de `new-note.sh` guia a consistência. Acrescente seções para detalhes únicos e omita as sem informação; nunca deixe seção vazia nem "N/A".
- **Retenção de lore:** mecânica mística explicada vira nota em `lore/`; era citada vira nota em `historia/eras/` mais registro na linha do tempo. Conceito não fica preso na evolução narrativa de quem o explicou.

## Links e nomes

- **Criação obrigatória:** todo `[[Nota]]` escrito precisa de arquivo ao fim do ciclo. Link fantasma é proibido.
- **Nome único no cofre:** o Obsidian resolve links pelo nome do arquivo. `new-note.sh` recusa duplicata (via `check-name.sh`) e `validate.sh` acusa duplicatas, aliases repetidos e alias que colide com o nome de outra nota. Arco vivido por mais de um personagem leva o personagem como sufixo: `A Campanha do Egito (Napoleão)` e `A Campanha do Egito (Nelson)`.
- **Nome provisório:** sem nome próprio, crie a nota com uma descrição marcante (`[[Homem de Casaco Vermelho]]`). Revelado o nome real, renomeie o arquivo, mova o nome antigo para `aliases`, busque o nome antigo no cofre e atualize os links para `[[Nome Real|Nome Antigo]]`. Se a nota antiga tiver conteúdo substancial, faça merge em vez de renomear.
- **Entidade-pai implícita:** nome composto (`Universidade de Lyon`, `Diário da Família Medici`) exige a nota da entidade-pai (`Lyon`, `Família Medici`), criada ou atualizada no mesmo ciclo.
- **Seções canônicas:** não crie sinônimos de seção que o template já define.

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
bash .agents/skills/lotm-tracker/scripts/validate.sh
```

O script é a fonte de verdade sobre links fantasmas, nomes duplicados, tags ausentes, seções vazias, lacunas de resumo e buffers órfãos. Dois apoios: `check-name.sh "<Nome>"` (garante nome único antes de criar) e `check-size.sh` (limite de parágrafos por nota).

## 🤖 Automações Assistidas (`.agents/`)

A interação com o cofre é regida por [AGENTS.md](.agents/AGENTS.md) — formatação, frontmatter, links internos, protocolo de alteração e uso de git — e executada pelas três skills. Como `.agents/` fica fora do índice do Obsidian, esses arquivos são referenciados por caminho relativo, não por link wiki.

1. **lotm-tracker:** resume e mapeia incrementalmente a lore a partir de capítulos. A regra de anti-spoiler (Tabula Rasa) vive na própria skill.
    - _Comando:_ `"gere o resumo para o próximo capítulo"`
2. **lotm-promoter:** promove uma nota única de personagem (tag `#personagem`) para MOC (tag `#personagem/moc`), segmentando o histórico em subnotas atômicas.
    - _Comando:_ `"promova o personagem <Nome>"`
3. **lotm-archiver:** arquiva subnotas ativas de um MOC de personagem, movendo-as para `archived/` e condensando os resumos no MOC arquivado.
    - _Comando:_ `"arquive as subnotas de <Nome>"`

# Taxonomia de Tags

Fonte única das tags do cofre. Consulta pontual: `.agents/scripts/tags.sh <prefixo>`. Regra de tag-folha e coexistência de eixos: `.agents/formatting.md` §1. Mapa tipo → tag: `entity-rules/comum.md`.

## Tags

| Tag | Descrição | Exclusiva? |
|-----|-----------|------------|
| `#artefato` | Itens mágicos e artefatos selados | |
| `#caminho` | Caminhos Beyonder | |
| `#caminho/sequencia` | Sequências de um caminho | |
| `#deus` | Divindades | |
| `#deus/antigo` | Divindades de eras passadas, derrotadas ou extintas | |
| `#deus/herege` | Divindades fora do panteão oficial, com culto ativo | |
| `#deus/ortodoxo` | Divindades do panteão oficial | |
| `#diario` | Diário de Roselle | |
| `#historia/conflito` | Guerras, batalhas, atentados, assassinatos, mortes violentas e crises comerciais/geopolíticas | |
| `#historia/era` | Eras históricas | |
| `#historia/linha-tempo` | Nota mestra de cronologia | **Sim**: só `historia/linha_do_tempo.md` |
| `#historia/marco` | Leis, tratados, invenções e descobertas | |
| `#ingrediente` | Ingredientes Beyonder e materiais místicos | |
| `#local/arquipelago` | Conjuntos de ilhas e colônias marítimas | |
| `#local/bairro` | Subdivisões e distritos urbanos | |
| `#local/cidade` | Cidades e municípios | |
| `#local/condado` | Subdivisões administrativas de um reino | |
| `#local/continente` | Massas de terra globais | |
| `#local/estabelecimento/comercial` | Lojas, empresas e escritórios | |
| `#local/estabelecimento/ensino` | Faculdades e escolas | |
| `#local/estabelecimento/industrial` | Oficinas, fábricas e instalações de manufatura ou vapor | |
| `#local/estabelecimento/religioso` | Catedrais, templos e igrejas | |
| `#local/estabelecimento/residencial` | Casas, apartamentos e moradias | |
| `#local/estabelecimento/saude` | Hospitais, asilos e clínicas | |
| `#local/ilha` | Ilhas isoladas | |
| `#local/mar` | Mares, oceanos e regiões marítimas | |
| `#local/montanha` | Cordilheiras e picos | |
| `#local/pais` | Nações governadas | |
| `#local/regiao` | Vales, baías e terras lendárias que não são país nem cidade | |
| `#local/rio` | Rios e vias fluviais | |
| `#lore` | Conceitos gerais (costumes, religiões, idiomas, rituais, panteões) | |
| `#lore/moeda` | Moedas e sistemas monetários | |
| `#meta/moc` | Notas estruturais e mapas de conteúdo | |
| `#meta/subnota` | Subnota temática de um índice (splitter), em `<tipo>/<slug-da-nota-pai>/`; não é entidade própria | **Sim**: só subnotas de índice |
| `#meta/historico` | Histórico frio de uma nota com `## Evolução narrativa`; não é entidade própria | **Sim**: só notas `(Histórico)` |
| `#meta/progresso` | Controle de progresso de leitura | **Sim**: só `progresso.md` |
| `#misterio` | Mistérios ativos e pistas | |
| `#navio` | Embarcações e navios | |
| `#organizacao/oficial` | Governos, agências, igrejas estatais e casas nobres públicas | |
| `#organizacao/secreta` | Cabalas, seitas e ordens clandestinas, linhagens ocultas | |
| `#personagem` | Personagem em nota única | |
| `#personagem/<nome>` | Subnota de personagem MOC (ex: `personagem/napoleao`) | |
| `#personagem/moc` | MOC de personagem | |
| `#personagem/moc/arquivado` | MOC secundário com as subnotas arquivadas | |
| `#regiao/continente-norte` | Região geopolítica do norte | |
| `#regiao/continente-sul` | Região geopolítica do sul | |
| `#resumo` | Resumos de capítulo | |

## Regras

- **Região:** `regiao/...` é opcional e reflete a base de atuação conhecida. Entidade sem base geográfica definida não a recebe.
- **Precedência de divindade:** uma única tag `deus/...`, decidida em ordem: (1) `ortodoxo`, se pertence ao panteão oficial; (2) `herege`, se está fora do panteão e tem culto ativo, mesmo clandestino ou proscrito; (3) `antigo`, se está fora do panteão e é de era passada já derrotada ou extinta, com culto residual ou nenhum. Coletivos não recebem tag `deus/...` e vão para `lore/`.
- **Tags exclusivas:** só as notas indicadas na tabela as usam.
- **Flexibilidade:** a taxonomia é guia. Tags não listadas podem ser criadas, desde que não sejam semanticamente erradas e que tags definidoras da entidade (`personagem`, `artefato`, `deus/...`) não sejam omitidas. Tag nova com uso recorrente deve ser documentada aqui.

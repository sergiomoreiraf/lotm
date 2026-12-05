# Regras de Conteúdo (tags, formato, pastas e tipos)

> Carregado pelo subprocessador do capítulo (FASE 1). O loop principal não precisa deste arquivo.

## Tags, formato e links

- **Tags:** consulte `references/tags.md` para a lista completa, as regras de hierarquia e as tags exclusivas. A regra de tag-folha e a coexistência entre eixos estão em `.agents/AGENTS.md`.
- **Formatação geral:** o cofre é regido por `.agents/AGENTS.md` (negrito/itálico, espaçamento, tabelas, callouts, frontmatter, resolução de links). Não repita essas regras aqui.
- **Nomes em Português:** toda entidade, caminho e termo usa a tradução oficial em português presente no texto fornecido (ex: "Caminho do Vidente", "Centavo de Cobre").
- **Atomicidade e Brevidade:** cada nota é um lembrete rápido, não um resumo completo. Use o número de parágrafos que o conteúdo exigir, sem exageros.
- **Links Internos Integrados:** links Obsidian no formato `[[Nota]]`, diluídos no corpo do texto sempre que citar outro conceito ou entidade.
- **Criação Obrigatória de Notas:** ao criar um link `[[Nota]]`, o arquivo correspondente deve existir fisicamente ao fim do mesmo ciclo. Links fantasmas são proibidos.
- **Aliases:** registre codinomes, títulos alternativos, nomes em outros idiomas e designações temporárias; omita o campo se não houver termo distinto do nome do arquivo.
- **Nome Único:** o nome da nota é único no cofre, porque o Obsidian resolve `[[links]]` pelo nome do arquivo. `new-note.sh` barra nomes repetidos via `check-name.sh`, e `validate.sh` acusa duplicatas e colisões de alias. Para um arco vivido por mais de um personagem, sufixe com o personagem: `A Purificação de Morse (Klein)` / `(Leonard)`.
- **Resolução de Nomes Provisórios:** sem nome próprio, crie a nota com uma descrição marcante (ex: `[[Homem de Cartola e Olhos Cinzas]]`). Revelado o nome real ou o nível, **renomeie o arquivo**, mova o nome antigo para `aliases`, pesquise referências ao nome antigo no vault e atualize os links para `[[Nome Real|Nome Antigo]]`. Exceção: se a nota antiga tiver conteúdo substancial, use merge em vez de rename.
- **Mapeamento de Entidades Implícitas:** ao mapear algo de nome composto (ex: _Universidade de Backlund_, _Caderno da Família Antigonus_), crie/atualize obrigatoriamente a nota da entidade-pai implícita (ex: `Backlund`, `Família Antigonus`).
- **Convenções Cronológicas:** datas vão APENAS no corpo narrativo, nunca no frontmatter. Use o formato textual do capítulo (ex: "1349", "Era do Caos"). A cronologia centraliza-se em `historia/linha_do_tempo.md`.
- **Proibição de Marcadores de Capítulos:** proibido "No Capítulo X", "Durante o Capítulo Y", "Capítulo Z:" em **todas** as notas do cofre — lore, rituais, deuses e locais inclusive.
- **Divindade ≠ Igreja:** distinga a divindade (`[[Senhor das Tempestades]]`, em `deuses/`) da instituição (`[[Igreja do Senhor das Tempestades]]`, em `organizacoes/`, tag `organizacao/oficial`). Escreva `[[Igreja do Senhor das Tempestades]]`, nunca `Igreja do [[Senhor das Tempestades]]`.
- **Dinâmicas e Regras Internas:** organizações com dinâmicas próprias (reuniões periódicas, regras, taxas, rituais de convocação) exigem seção `## Funcionamento e Regras`.
- **Flexibilidade de Seções:** os templates são guias de consistência visual. Adicione seções para detalhes únicos da entidade e omita seções sem informação — nunca deixe seção vazia ou marcador "N/A".
- **Sem Meta-Narrativa:** descreva o fato, não o ato de menção. Proibido abrir parágrafo com "Mencionado como…", "É citado como…"; a fonte entra apenas quando a atribuição for relevante (ex: "Segundo o relato de X").

## Onde cada nota vive

Pastas: `personagens/`, `artefatos/`, `navios/`, `deuses/`, `organizacoes/`, `beyonders/caminhos/`, `beyonders/sequencias/`, `beyonders/ingredientes/`, `historia/eras/`, `historia/eventos/`, `locais/geopolitica/`, `locais/pontos_interesse/`, `lore/` e `resumos/`; as notas-mestras ficam na raiz (`misterios.md`, `diario_de_roselle.md`, `progresso.md`) e em `historia/linha_do_tempo.md` e `locais/moc-geopolitica.md`. O mapeamento tipo → pasta → tag → template está em `references/granularity-rules.md`.

## Regras por tipo de entidade

### Beyonder: caminhos, sequências e ingredientes

- **Seções canônicas:** caminho usa `Sequências Descobertas` + `Observações`; sequência usa `Ingredientes da Poção`, `Poderes Conhecidos`, `Regras de Conduta`, `Beyonders Conhecidos` e `Observações`; ingrediente usa `Origem/Obtenção` e `Usos Conhecidos`.
- **Link do caminho:** toda sequência nomeia o caminho no primeiro parágrafo com `[[Caminho ...]]`, e a sequência aparece na lista do caminho correspondente.
- **Compatibilidade:** a Troca de Caminhos liga caminhos, não sequências — use `[[Caminho X]]` e cite a sequência apenas como referência entre parênteses.
- **Nota de classe provisória:** enquanto o nível não for revelado, a nota leva só o nome da classe (ex: `Árbitro.md`). Revelado o nível, renomeie para `Seq X - Nome.md`, mova o nome antigo para `aliases` e atualize os links para `[[Seq X - Nome|Nome Antigo]]`.
- **Rótulos de ingredientes:** use sempre `**Principais:**` e `**Suplementares:**`, em linha única.

### Personagens

- **Unificação Inicial:** reencarnação ou fusão imediata no início da obra permanece na mesma nota (ex: Zhou Mingrui → `Klein Moretti.md`), com as identidades anteriores em `aliases`, e o parágrafo introdutório esclarece a transição. Identidades secretas ou alter-egos revelados tardiamente ficam em notas separadas até a revelação, para evitar spoilers.
- **Perspectiva Interna:** a nota é escrita estritamente sob a perspectiva do personagem. `## Evolução narrativa` contém só ações diretas dele, informações reveladas sobre ele ou interações em que participou ativamente. Ações de terceiros feitas em segredo não entram na evolução do personagem passivo.
- **Síntese e Concisão:** `## Evolução narrativa` é um resumo executivo de fatos secos e relevantes — mudanças de estado, revelações importantes, decisões cruciais. Proibido detalhar rotinas, microações cotidianas, descrições secundárias e passos procedimentais (horários, refeições, listas de compras, trajetos, tempos de caminhada). No máximo 1 ou 2 frases curtas por capítulo/evento, sem prefixos ou marcadores de capítulo.

  > [!NOTE] Exemplo de Condensação Narrativa
  > - **Evite detalhismo:** _"Acorda pontualmente às 6:00 para preparar o desjejum da família. Ela tem 15 anos e frequenta o departamento de Vapor e Maquinaria da [[Escola Técnica de Tingen]] desde julho do ano anterior, sonhando em se tornar uma mecânica. Demonstrando grande habilidade para reparos, conserta o [[Relógio de Bolso de Prata]] de seu pai e ensina Klein a dar corda corretamente. Prepara o desjejum simples e instrui firmemente o irmão a comprar pão fresco (oito libras), carne de carneiro e ervilhas para a vinda de Benson no domingo, antes de caminhar 50 minutos a pé para economizar a passagem de carruagem a caminho de suas aulas."_
  > - **Prefira o formato ultra-condensado:** _"Ela tem 15 anos. Frequenta o departamento de Vapor e Maquinaria da [[Escola Técnica de Tingen]]. Demonstra grande habilidade para reparos."_

- **Evolução Extensa:** se `## Evolução narrativa` acumular 5 ou mais parágrafos (ou eventos de 5+ blocos de capítulos/fases), reestruture obrigatoriamente em subseções H3 por fases lógicas. As subseções são estágios intermediários antes de uma eventual promoção a MOC, e o conteúdo permanece na mesma nota.
- **Formato MOC:** personagens de volume narrativo muito alto podem receber pasta dedicada `personagens/[pasta]/`, com a nota principal virando MOC.
  - A pasta é o slug do título da MOC em minúsculas com hífens (`Klein Moretti.md` → `personagens/klein-moretti/`), nunca o handle curto da tag (`#personagem/klein` não gera `personagens/klein/`). `validate.sh` acusa pasta de personagem sem MOC correspondente.
  - A nota principal fica em `personagens/[Nome].md` e usa `#personagem/moc`.
  - Subnotas ativas usam `#personagem/[nome]` (ex: `#personagem/klein`).
  - Links do MOC usam `[[Sub-nota]]` sem caminho de pasta, com mini-descrição de 1 linha.
  - Subnotas em `archived/` **devem ser ignoradas** pelo tracker.
  - A seção `## Eventos Arquivados` do MOC existe apenas se houver arquivadas, com o link `[[Nome (Arquivado)|Ver Eventos Arquivados]]`.
  - O MOC secundário fica em `personagens/[pasta]/archived/[Nome] (Arquivado).md`, usa `#personagem/moc/arquivado` e lista links com resumos de 1 a 3 frases.
  - **Divisão de Subnota Ativa por Tamanho:** atingidos 5+ parágrafos em `## Evolução narrativa`, a subnota ativa não é mais atualizada. Crie uma nova subnota ativa com nome de arco descritivo, adicione o link no MOC e deixe a anterior intocada na pasta ativa, para arquivamento manual posterior via `lotm-archiver`. Antes de anexar, `scripts/check-size.sh "<subnota>"` confirma se a nota ainda comporta um parágrafo.

### Resumos de capítulo

Arquivo `resumos/[numero] - [título].md`, com 4 dígitos e zeros à esquerda (ex: `resumos/0008 - uma nova era.md`). O conteúdo é o sumário narrativo de 2-3 parágrafos retornado pelo subprocessador. **Obrigatório:** integrar links `[[Nota]]` ou `[[Nota|Alias]]` para todas as entidades e conceitos criados ou alterados no capítulo.

### Locais

- **MOC obrigatório:** toda localidade criada entra em `locais/moc-geopolitica.md`, na hierarquia Continente > País > Cidade > Bairro > Rua.
- **Cidade como índice:** a seção `## Locais e Pontos de Interesse` lista os pontos de interesse apenas como links, sem repetir a descrição que já está na nota do POI.
- **Cidade ≠ POI:** a descrição do estabelecimento fica na nota do POI; a cidade não a repete.
- **POI:** descrição no parágrafo de abertura, `Estrutura e Funcionamento` (opcional), `Eventos no Local` e `Proprietários e Frequentadores`.
- **Tags de nível:** `local/continente`, `/pais`, `/condado`, `/cidade`, `/bairro` e, para acidentes geográficos, `/mar`, `/rio`, `/montanha`, `/ilha`, `/arquipelago`, `/regiao`.
- **Ruas e bairros:** rua nunca recebe nota — é endereço, fica em texto simples, e `[[Cidade|Rua ...]]` é proibido. Bairro recebe apenas uma nota curta de índice quando concentra 2+ POIs ou um arco relevante, listando os POIs e citando as ruas como rótulo.

### Organizações

- **Seções canônicas:** `## Evolução narrativa`, `## Funcionamento e Regras` e `## Estrutura e Hierarquia`. Não criar sinônimos (`Dinâmicas e Operações`, `Funcionamento e Operações`, `Doutrina e Caminhos`, `Membros Conhecidos`).
- **Matriz × divisão:** fatos da instituição-mãe — hierarquia do clero, política de poções, artefatos, caminhos — pertencem à nota da matriz; a nota da divisão registra apenas o que é próprio dela.
- **Caminhos controlados:** registre como bullet em `Funcionamento e Regras` (ex: "Caminho Beyonder"), não em seção própria.
- **Famílias e dinastias:** usam o eixo de visibilidade (`#organizacao/oficial` para casas públicas, `#organizacao/secreta` para linhagens ocultas); não existe tag própria de família.

### Divindades e panteões

- **Frase canônica da descida:** nas notas das divindades ortodoxas, a menção ao Cataclismo usa sempre a mesma redação — "De acordo com as lendas da [[Terceira Época]], desceu sobre o mundo durante o [[Terceira Época|Cataclismo]] e auxiliou a humanidade a sobreviver junto com ..." — omitindo a própria divindade da lista e mantendo "lendas" e "auxiliou" em todas (evita a deriva de redação entre as seis notas).
- **Coletivo:** o panteão tem nota própria em `lore/Sete Deuses.md`; as menções ao conjunto como coletivo (ex: "a queda da Morte pelos Sete Deuses") linkam `[[Sete Deuses]]` ou `[[Sete Deuses|sete deuses ortodoxos]]`.
- **Tag:** uma única tag `deus/...` por nota, pela precedência de `references/tags.md` (`ortodoxo` > `herege` > `antigo`).
- **Divindade ≠ Igreja:** fatos institucionais (doutrina pregada, hierarquia, artefatos, caminhos controlados) pertencem à nota da igreja em `organizacoes/`; a nota da divindade mantém símbolos, relações, aparência e manifestações.

### Demais tipos

Deuses, organizações, locais, artefatos, lore, eras e eventos seguem exclusivamente o template correspondente e as regras transversais de `references/granularity-rules.md` — em especial o registro obrigatório no MOC geopolítico, na linha do tempo e a criação de entidades-pai implícitas.

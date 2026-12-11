# Regras de Personagens

- **Unificação inicial:** reencarnação ou fusão imediata no início da obra fica na mesma nota, com as identidades anteriores em `aliases` e o parágrafo introdutório esclarecendo a transição. Identidades secretas ou alter-egos revelados tardiamente ficam em notas separadas até a revelação.
- **Perspectiva interna:** a nota é escrita sob a perspectiva do personagem. `## Evolução narrativa` contém só ações diretas dele, informações reveladas sobre ele ou interações em que participou. Ações secretas de terceiros não entram na evolução de quem as desconhece.
- **Síntese:** `## Evolução narrativa` é resumo executivo de fatos secos: mudanças de estado, revelações, decisões cruciais. Proibido detalhar rotinas, microações, horários, refeições, trajetos. No máximo 1 ou 2 frases curtas por evento.

  > [!example] Condensação
  > - **Evite:** _"Acorda às 6h, prepara o desjejum, caminha 50 minutos até a escola para economizar a passagem e conserta o relógio do pai."_
  > - **Prefira:** _"Estuda na [[Escola Técnica de Lyon]]. Demonstra habilidade para reparos."_

- **Nota única longa:** acima do limite de `check-size.sh`, estruture `## Evolução narrativa` em subseções H3 por fases lógicas. O conteúdo fica na mesma nota.

## Formato MOC

Personagem de volume narrativo muito alto ganha pasta própria, com a nota principal como MOC.

- **Pasta:** `personagens/<slug>/`, onde o slug do título vem de `.agents/scripts/slug.sh "<Título>"` (nunca do handle da tag). `validate.sh` acusa pasta sem MOC.
- **Tags:** MOC `personagem/moc`; subnotas ativas `personagem/<nome>` (handle curto do personagem); MOC arquivado `personagem/moc/arquivado`.
- **MOC:** `personagens/<Nome>.md`; seção `## Fases da Narrativa` com `[[Sub-nota]]` sem caminho e mini-descrição de 1 linha. `## Eventos Arquivados` só existe se houver arquivadas, com `[[<Nome> (Arquivado)|Ver Eventos Arquivados]]`.
- **MOC arquivado:** `personagens/<pasta>/archived/<Nome> (Arquivado).md`, com links e resumos de 1 a 3 frases.
- **Subnotas em `archived/`:** ignore por completo (não verificar, não ler, não atualizar).
- **Subnota ativa:** o conteúdo novo vai para a **última** subnota listada em `## Fases da Narrativa`. O teto de parágrafos em `## Evolução narrativa` vem de `.agents/scripts/limits.sh` e é aplicado por `check-size.sh`: `check-size.sh "<subnota>"` com exit 1 significa que a nota está cheia, e o parágrafo seguinte vai para uma subnota nova. Crie-a com `new-note.sh personagem-subnota "<Título do arco>" "<Personagem>"` (nome de arco descritivo; o script adiciona a linha ao MOC, cuja mini-descrição `{{ }}` você substitui), deixe a anterior intocada e escreva na nova. Não use H3 em subnota de MOC.
- **Arquivamento:** o `lotm-tracker` aciona o `lotm-archiver` quando `archive-notes.sh due` aponta o MOC (limites em `limits.sh`).

---
name: lotm-archiver
description: Arquiva em lote as subnotas ativas de um personagem MOC. Move todas, exceto a última, para archived/, condensa cada uma em um resumo de 1 a 3 frases e atualiza o MOC principal e o MOC arquivado. Use quando o usuário pedir "arquive as subnotas de <Nome>".
---

# lotm-archiver

Arquiva as subnotas ativas de um personagem em formato MOC. A **última** subnota listada em `## Fases da Narrativa` permanece ativa; as anteriores vão para `archived/`, com resumo condensado no MOC arquivado. Acionamento manual (também chamado pelo `lotm-promoter` ao fim de uma promoção): o usuário informa o MOC (ex: `personagens/Napoleão Bonaparte.md`).

A parte mecânica é feita por `.agents/scripts/archive-notes.sh`. Seu trabalho é escrever os resumos.

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit, mesmo que o usuário peça (`.agents/AGENTS.md` §3). Mover arquivos é só com `mv` (o script já faz). Avise ao final que as alterações estão gravadas e não commitadas.

## Fluxo

1. **Planejar:**

   ```bash
   .agents/scripts/archive-notes.sh plan "<caminho do MOC>"
   ```

   O script valida as pré-condições e imprime as subnotas a arquivar (em ordem) e a que permanece. Ele interrompe com mensagem própria se: o MOC não existe, não tem a tag `personagem/moc`, há menos de 2 fases listadas, alguma subnota falta na pasta, algum nome colide com nota de outro personagem, ou a subnota ativa já está no limite de tamanho (nesse caso divida a nota antes). Em caso de erro, reporte-o ao usuário e pare.

2. **Resumir.** Leia cada subnota a arquivar (pule a releitura se o conteúdo já está nesta sessão) e escreva um resumo de 1 a 3 frases da sua `## Evolução narrativa`:
   - Só mudanças de estado, revelações e eventos estruturantes; síntese ultra-condensada.
   - Sem marcadores de capítulo (`Capítulo N`, `Cap. N`); o script rejeita resumos com isso.

3. **Aplicar**, com um resumo por linha, no formato `Título<TAB>Resumo`, na ordem do plano:

   ```bash
   printf '%s\t%s\n' "<Título 1>" "<Resumo 1>" "<Título 2>" "<Resumo 2>" | .agents/scripts/archive-notes.sh apply "<caminho do MOC>"
   ```

   O script move os arquivos para `personagens/<slug>/archived/` sem renomear, cria ou atualiza `<Nome> (Arquivado).md` (tag `personagem/moc/arquivado`, seção `## Eventos Arquivados`), deixa só a subnota ativa em `## Fases da Narrativa` no MOC principal e garante o link `[[<Nome> (Arquivado)|Ver Eventos Arquivados]]` ao final.

4. **Verificar:** rode `.agents/scripts/validate.sh --brief` até sair "vault limpo". Links `[[Subnota]]` de outras notas continuam válidos, porque o Obsidian resolve pelo nome do arquivo.

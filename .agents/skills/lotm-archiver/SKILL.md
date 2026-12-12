---
name: lotm-archiver
description: Arquiva em lote as subnotas ativas de um personagem MOC. Move as mais antigas para archived/, mantendo as mais recentes ativas, condensa cada uma em um resumo de 1 a 3 frases e atualiza o MOC principal e o MOC arquivado. Use quando o usuário pedir "arquive as subnotas de <Nome>"; também é chamado pelo lotm-tracker e pelo lotm-promoter.
---

# lotm-archiver

Arquiva as subnotas ativas de um personagem em formato MOC. As **últimas N** listadas em `## Fases da Narrativa` permanecem ativas (`--keep N`, padrão 1; o tracker usa 2); as anteriores vão para `archived/`, com resumo condensado no MOC arquivado. Acionamento: manual (o usuário informa o MOC, ex: `personagens/Napoleão Bonaparte.md`), pelo `lotm-tracker` (quando `archive-notes.sh due` aponta o MOC) ou pelo `lotm-promoter`.

A parte mecânica é feita por `.agents/scripts/archive-notes.sh`. Seu trabalho é escrever os resumos.

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3). Mover arquivos é só com `mv` (o script já faz).

## Fluxo

1. **Planejar:**

   ```bash
   .agents/scripts/archive-notes.sh plan "<caminho do MOC>" [--keep N]
   ```

   O script valida as pré-condições e imprime as subnotas a arquivar (título e caminho, em ordem) e as que permanecem. Ele interrompe com mensagem própria se: o MOC não existe, não tem a tag `personagem/moc`, há fases ativas em número menor ou igual a N, alguma subnota falta na pasta, ou algum nome colide com nota de outro personagem. Em caso de erro, reporte-o e pare.

2. **Resumir.** Leia cada subnota a arquivar com `read-note.sh` (pule a releitura se o conteúdo já está nesta sessão) e escreva um resumo de 1 a 3 frases da sua `## Evolução narrativa`:
   - Só mudanças de estado, revelações e eventos estruturantes; síntese ultra-condensada.
   - Sem marcadores de capítulo (`Capítulo N`, `Cap. N`); o script rejeita resumos com isso.

3. **Aplicar**, com o mesmo `--keep` do plano e um resumo por linha, no formato `Título<TAB>Resumo`, na ordem do plano:

   ```bash
   printf '%s\t%s\n' "<Título 1>" "<Resumo 1>" "<Título 2>" "<Resumo 2>" | .agents/scripts/archive-notes.sh apply "<caminho do MOC>" [--keep N]
   ```

   O script move os arquivos para `personagens/<slug>/archived/` sem renomear, cria ou atualiza `<Nome> (Arquivado).md` (tag `personagem/moc/arquivado`, seção `## Eventos Arquivados`), deixa só as subnotas ativas em `## Fases da Narrativa` e garante o link `[[<Nome> (Arquivado)|Ver Eventos Arquivados]]` ao final.

4. **Verificar:** rode `.agents/scripts/validate.sh --brief` até sair "vault limpo" (quando chamado pelo tracker, a validação dele cobre). Links `[[Subnota]]` de outras notas continuam válidos, porque o Obsidian resolve pelo nome do arquivo.

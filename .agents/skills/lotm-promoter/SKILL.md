---
name: lotm-promoter
description: Promove manualmente um personagem de nota única (tag personagem) para o formato MOC (tag personagem/moc), com pasta dedicada e subnotas atômicas por fase da narrativa. Use quando o usuário pedir "promova o personagem <Nome>".
---

# lotm-promoter

Converte um personagem em **nota única** (`#personagem`, narrativa inteira em `## Evolução narrativa`) para o **formato MOC** (`#personagem/moc`, pasta própria, subnotas atômicas). Acionamento manual: o usuário informa a nota do personagem.

Regras de formatação: `.agents/formatting.md` (leia antes de escrever). Regras de MOC (pasta, tags, limite de tamanho): `.agents/skills/lotm-tracker/references/entity-rules/personagem.md`, seção "Formato MOC".

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3).

## Pré-condições (interrompa e reporte se falhar)

1. **A nota existe?** Senão: "Arquivo não encontrado no caminho informado."
2. **Tem a tag `personagem` exata no frontmatter?**
   - Tag `personagem/moc` ou `personagem/moc/arquivado`: "A nota já está em formato MOC. Esta skill só promove personagens de nota única (tag personagem)."
   - Qualquer outra tag: "A nota informada não é um personagem de nota única (tag personagem)."

## Fluxo

1. **Ler** a nota inteira (`read-note.sh "<Nome>" --full`), incluindo `## Evolução narrativa` e as subseções H3.
2. **Dividir em fases.** Use os H3 existentes como fases. Sem H3, proponha fases lógicas pelos eventos; o usuário ajusta depois. Cada fase deve caber no teto de `limits.sh` (5 parágrafos); `check-size.sh` com exit 1 em 5 parágrafos significa "cheia" (só não anexe mais), não inválida. Divida apenas o que passar de 5.
3. **Git antes da reescrita:** confirme que a nota está no Git (`git status --short -- "personagens/<Nome>.md"` vazio; se houver alteração, peça ao usuário para commitar ou deixar staged). Não há backup manual: o histórico é o Git e a reversão é do humano (`git restore`).
4. **Reescrever a nota principal como MOC** (mesmo nome de arquivo), antes de criar as subnotas:
   - Tag `personagem/moc` no lugar de `personagem`; preserve `aliases` e o parágrafo introdutório.
   - Remova `## Evolução narrativa` (o conteúdo migra para as subnotas; remoção prevista por esta skill), mas guarde o texto desta sessão.
   - Acrescente `## Fases da Narrativa` vazia (só o cabeçalho). Não crie `## Eventos Arquivados` nem o MOC arquivado: o `lotm-archiver` os cria.
5. **Criar uma subnota por fase**, em ordem cronológica:

   ```bash
   .agents/skills/lotm-tracker/scripts/new-note.sh personagem-subnota "<Título do arco>" "<Nome do personagem>" [handle]
   ```

   - O handle (ex: `napoleao`) só é obrigatório na primeira subnota; depois o script o infere. A tag é sempre `personagem/<handle>`.
   - O script cria `personagens/<slug>/<Título>.md`, acrescenta a linha em `## Fases da Narrativa` e imprime o esqueleto. Substitua a mini-descrição `{{ }}` (1 frase) da linha no MOC e preencha a subnota.
   - Em colisão de nome, sufixe com o personagem (`A Fuga de Elba (Napoleão)`).
   - Confirme o tamanho com `check-size.sh "<Título>"`.
6. **Links externos:** o arquivo mantém o nome, então `[[Personagem]]` continua válido. Não religue outras notas para subnotas.
7. **Encadear o archiver:** se foram criadas **2 ou mais** fases, execute o fluxo de `.agents/skills/lotm-archiver/SKILL.md` para o MOC recém-gerado (`--keep 1`). Se o conteúdo das subnotas já está nesta sessão, os resumos podem ser escritos sem reler os arquivos.

## Verificação

Rode `.agents/scripts/validate.sh --brief` até sair "vault limpo" (cobre links fantasmas, pasta sem MOC, tag de subnota, placeholders `{{ }}` e avisos de tamanho). Confira ainda:

- A narrativa original foi distribuída sem perda relevante.
- Os links do MOC não têm caminho de pasta e cada subnota existe fisicamente.
- Aliases e descrição introdutória foram preservados.
- Se algo falhou no meio, peça ao usuário para restaurar do Git (`git restore -- "personagens/<Nome>.md"`) antes de reportar; não execute Git de escrita.

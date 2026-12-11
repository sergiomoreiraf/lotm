---
name: lotm-promoter
description: Promove manualmente um personagem de nota única (tag personagem) para o formato MOC (tag personagem/moc), com pasta dedicada e subnotas atômicas por fase da narrativa. Use quando o usuário pedir "promova o personagem <Nome>".
---

# lotm-promoter

Converte um personagem em **nota única** (`#personagem`, narrativa inteira em `## Evolução narrativa`) para o **formato MOC** (`#personagem/moc`, pasta própria, subnotas atômicas). Acionamento manual: o usuário informa a nota do personagem.

Regras de formatação: `.agents/formatting.md`. Regras de MOC (pasta, tags, limite de tamanho): `.agents/skills/lotm-tracker/references/entity-rules/personagem.md`, seção "Formato MOC".

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit, mesmo que o usuário peça (`.agents/AGENTS.md` §3). Avise ao final que as alterações estão gravadas e não commitadas.

## Pré-condições (interrompa e reporte se falhar)

1. **A nota existe?** Senão: "Arquivo não encontrado no caminho informado."
2. **Tem a tag `personagem` exata no frontmatter?**
   - Tag `personagem/moc` ou `personagem/moc/arquivado`: "A nota já está em formato MOC. Esta skill só promove personagens de nota única (tag personagem)."
   - Qualquer outra tag: "A nota informada não é um personagem de nota única (tag personagem)."

## Fluxo

1. **Ler** a nota inteira, incluindo `## Evolução narrativa` e as subseções H3.
2. **Dividir em fases.** Use os H3 existentes como fases. Sem H3, proponha fases lógicas pelos eventos; o usuário ajusta depois.
3. **Pasta:** `personagens/<slug>/`, com slug de `.agents/scripts/slug.sh "<Título da nota principal>"`.
4. **Subnotas**, uma por fase, em `personagens/<slug>/`:
   - Título descritivo do arco (ex: `A Fuga de Elba`).
   - **Nome único:** rode `.agents/scripts/check-name.sh "<Título>"` antes de criar. Em colisão, sufixe com o personagem (`A Fuga de Elba (Napoleão)`) e use esse título no MOC.
   - Cada subnota respeita o limite de 4 parágrafos em `## Evolução narrativa`; divida fases maiores antes de gravar. Confirme com `.agents/scripts/check-size.sh "<Título>"`.
   - Formato:

     ```markdown
     ---
     tags:
       - personagem/<nome>
     ---

     # <Título da subnota>

     {{Descrição concisa do arco em 1-2 parágrafos: contexto, eventos principais, relevância. Links [[...]] para locais, organizações e personagens.}}

     ## Evolução narrativa

     {{Parágrafos cronológicos: ações diretas, decisões cruciais, revelações. Sem marcadores de capítulo.}}
     ```

     `<nome>` é o handle curto do personagem (ex: `napoleao`), sempre `personagem/<nome>`, nunca `personagem` nem `personagem/moc`.
5. **Reescrever a nota principal como MOC** (mesmo nome de arquivo):
   - Tag `personagem/moc` no lugar de `personagem`; preserve `aliases` e o parágrafo introdutório.
   - Remova `## Evolução narrativa` (o conteúdo migrou para as subnotas; remoção prevista por esta skill).
   - Acrescente `## Fases da Narrativa`, uma linha por subnota: `- [[<Subnota>]] — <mini-descrição de 1 frase>`.
   - Não crie `## Eventos Arquivados` nem o MOC arquivado: o `lotm-archiver` os cria sob demanda.
6. **Links externos:** o arquivo mantém o nome, então `[[Personagem]]` continua válido. Não religue outras notas para subnotas.
7. **Encadear o archiver:** se foram criadas **2 ou mais** fases, execute em seguida o fluxo de `.agents/skills/lotm-archiver/SKILL.md` para a nota MOC recém-gerada. Isso arquiva as fases antigas e deixa só a última ativa. Se o conteúdo das subnotas já está nesta sessão, os resumos podem ser escritos sem reler os arquivos.

## Verificação

Rode `.agents/scripts/validate.sh --brief` até sair "vault limpo" (cobre links fantasmas, pasta sem MOC, tag de subnota, placeholders `{{ }}`, tamanho). Confira ainda:

- A narrativa original foi distribuída sem perda relevante.
- Os links do MOC não têm caminho de pasta e cada subnota existe fisicamente.
- Aliases e descrição introdutória foram preservados.

---
name: lotm-maintenance
description: Orquestra a manutenção do cofre. Lê os avisos de tamanho do check-size/validate, classifica cada nota e aplica a operação que preserva conteúdo (archiver history, splitter, H3, promoter) ou pede autorização para o summarizer. Use quando o usuário pedir "faça a manutenção do cofre" ou "resolva os avisos de tamanho".
---

# lotm-maintenance

Mantém o cofre enxuto sem transformar o processamento de capítulo em manutenção. O `lotm-tracker` só registra os avisos de tamanho; esta skill os resolve.

## Git

Nenhum comando Git que escreva ou altere estado, e nunca commit (`.agents/AGENTS.md` §3). A nota precisa estar no Git; a reversão é `git restore`, feita pelo humano.

## Entrada

1. `check-size.sh`: avisos de palavras (teto por tipo) e violações estruturais.
2. `validate.sh --brief`: erros e avisos. Se houver **ERRO**, não é manutenção: pare e reporte (link/tag/placeholder são do tracker/validação).
3. `archive-notes due`: MOCs com subnotas ativas demais — a manutenção é a dona do arquivamento periódico; o tracker só cria a próxima subnota.

## Pré-condições

- Nenhum capítulo em processamento; a manutenção é manual ou agendada.
- A nota está no Git; a reversão é do humano.
- Uma nota por vez; valide após cada operação.

## Decisão (na ordem)

| Situação | Operação | Perda |
|---|---|---|
| Personagem de nota única acima de 4 parágrafos sem H3 | H3 por fases | nenhuma |
| Personagem de nota única acima de 800, **recorrente** | `lotm-promoter` | nenhuma (move) |
| Personagem de nota única acima de 800, **estático** | `lotm-summarizer` (autorização) | sim |
| Nota com `## Evolução narrativa` acima do teto | `lotm-archiver` modo `history` | nenhuma (move) |
| Nota temática com 2+ H2 acima do teto | `lotm-splitter` | nenhuma (move) |
| Subnota `meta/subnota` acima do teto | `lotm-summarizer` (autorização) ou splitter de novo | sim/não |
| MOC com subnotas ativas demais | `lotm-archiver` (modo MOC) | baixa (texto integral preservado) |
| Nada se encaixa sem perder fato | exceção documentada | — |

- **Recorrente × estático:** personagem que ainda vai receber capítulos → promoter; personagem encerrado → summarizer. Na dúvida, pergunte.
- **Histórico:** `## Evolução narrativa` é tempo → archiver history. **H2 temáticas:** splitter.
- **Sem perda primeiro:** archiver/splitter/H3/promoter. O summarizer é o último recurso, sempre com autorização.
- **Exceção:** se nenhuma operação preserva o conteúdo, não force; registre nota, motivo e decisão no relatório. O aviso continua como pendência aceita; se isso se repetir, proponha a tag `meta/excecao` (ainda não implementada).

## Fluxo

1. Colete `check-size.sh` e `validate.sh --brief`; monte a tabela (nota, tipo, palavras/teto, Evolução/H2, tags).
2. Classifique pela tabela; apresente o plano e o que é lossy.
3. Execute as operações **sem perda** uma a uma, seguindo o `SKILL.md` de cada uma (`lotm-archiver` history, `lotm-splitter`, H3, `lotm-promoter`); rode `validate.sh --brief` e `check-size.sh` após cada.
4. Para o `lotm-summarizer`: pergunte explicitamente ("condensar perde conteúdo; autoriza?"). Sem "sim", não altere; marque como pendência/exceção.
5. Rode `archive-notes due`; se houver, execute o `lotm-archiver` (modo MOC).
6. Relate: avisos antes/depois, operações, exceções e pendências; nenhum commit.

## Regras

- Não resolva ERRO de link/tag/placeholder: reporte; o tracker/validação corrige.
- Não leia `archived/`, `meta/historico` nem `meta/moc` como entidade; são cold storage/índices.
- Não resuma durante o capítulo; o summarizer é manual/autorizado.
- O tracker continua reportando os avisos; a manutenção resolve os de tamanho e o arquivamento periódico.

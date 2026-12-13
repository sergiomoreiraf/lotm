# Protocolo de Condensação (manutenção)

Documento de uso da manutenção de notas. Executor: `lotm-summarizer` (manual ou chamado pela manutenção com autorização). O `lotm-tracker` **não o lê** e **não condensa** nota durante o processamento de capítulo; ele apenas registra o aviso de tamanho.

## Quando

- Somente em uma sessão de manutenção, para nota listada pelo `check-size.sh` acima do teto do tipo (800 padrão; 1.200 para nota de referência).
- Nunca no tracker, nunca "no merge", nunca por iniciativa de uma execução de capítulo.
- Uma nota por vez; o usuário revisa o diff antes de seguir para a próxima.

## Antes

- Garanta que a nota está no Git (HEAD ou staged) para poder comparar e reverter. Não é preciso backup manual: o histórico é o Git.
- Leia a nota inteira (`read-note.sh "<Nome>" --full`). A leitura parcial do tracker não serve para condensar.

## Regras

- **Preserve:** mudanças de estado, revelações, decisões, identidades, afiliações, mortes, sequências/poderes, datas e todos os `[[links]]`.
- **Remova:** rotina, microações, repetições, descrições secundárias e cenas sem consequência.
- **Parágrafos:** um momento narrativo por parágrafo, separado por linha em branco; se o bloco original misturava vários momentos, separe. Evite parágrafos longos (guia: ~4 frases / ~80 palavras).
- **Não crie fatos, não infira, não mude a perspectiva, não use marcadores de capítulo.**
- **Não condense** nota que ainda vai receber capítulos e cujo histórico é o conteúdo principal; nesse caso, use MOC/histórico.
- **Meta:** ficar abaixo do teto com margem (ex.: 600–700 para 800). Se não couber sem perder um fato, pare e use histórico, divisão por H2 ou exceção; não force.

## Depois

- Rode `validate.sh --brief` e `check-size.sh`.
- Revise o `git diff`; o usuário valida a poda. O commit é do humano.
- Se a nota continuar acima do teto, decida entre histórico, divisão por H2 ou exceção documentada.

## Subnotas de índice

- Uma subnota `meta/subnota` também pode ser condensada pelo `summarizer` se passar do teto do tipo; preserve a tag, o link no índice e os demais `[[links]]`.
- Se a condensação não bastar, a manutenção pode dividir a subnota novamente ou criar uma nova subnota no índice. O splitter não é um passo automático da manutenção; ele é usado quando a nota tem seções temáticas naturais.

#!/usr/bin/env bash
# limits.sh — Fonte única dos limites de tamanho. Lido (source) por
# check-size.sh, validate.sh e archive-notes.sh. Não executa nada.

# Subnota ativa de MOC: máximo de parágrafos em `## Evolução narrativa`
# (exceção de até 7 parágrafos sem warn/erro).
# Com este número já atingido, o parágrafo seguinte vai para uma nota nova.
export LOTM_MAX_SUBNOTA=7

# Personagem de nota única: acima deste número de parágrafos, exige H3 por fase.
export LOTM_MAX_NOTA_UNICA=4

# Teto de palavras: 800 para nota padrão; 1.200 para nota de referência
# (organizacao, lore, local, deus, caminho), que deve ter um índice/H2 curto.
# Exceto notas-mestras, MOCs e índices arquivados.
export LOTM_MAX_PALAVRAS=800
export LOTM_MAX_PALAVRAS_REFERENCIA=1200
export LOTM_TIPOS_REFERENCIA="organizacao lore local deus caminho"

# Arquivamento automático: um MOC com mais subnotas ativas que o valor de
# LOTM_ARQUIVAR_ACIMA é arquivado, mantendo as LOTM_MANTER_ATIVAS mais recentes.
export LOTM_ARQUIVAR_ACIMA=3
export LOTM_MANTER_ATIVAS=2

# Lote máximo que o tracker arquiva sozinho num MOC; acima disso `due` marca
# "LOTE GRANDE" e o arquivamento fica para o usuário rodar à parte.
export LOTM_ARQUIVAR_LOTE_MAX=6

# read-note.sh: corta `## Evolução narrativa` quando ela passa de
# LOTM_LEITURA_LIMIAR parágrafos OU de LOTM_LEITURA_PALAVRAS palavras, e então
# mostra os LOTM_LEITURA_TAIL últimos parágrafos.
export LOTM_LEITURA_LIMIAR=6
export LOTM_LEITURA_TAIL=4
export LOTM_LEITURA_PALAVRAS=700

#!/usr/bin/env bash
# limits.sh — Fonte única dos limites de tamanho. Lido (source) por
# check-size.sh, validate.sh e archive-notes.sh. Não executa nada.

# Subnota ativa de MOC: máximo de parágrafos em `## Evolução narrativa`.
# Com este número já atingido, o parágrafo seguinte vai para uma nota nova.
export LOTM_MAX_SUBNOTA=5

# Personagem de nota única: acima deste número de parágrafos, exige H3 por fase.
export LOTM_MAX_NOTA_UNICA=4

# Aviso de nota longa (palavras), exceto notas-mestras e MOCs.
export LOTM_MAX_PALAVRAS=800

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

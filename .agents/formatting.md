# Formatação de Notas do Cofre

Regras visuais e estruturais de toda nota. Filosofia, protocolo e Git: `AGENTS.md`. Tags: `tags.sh`. Limites de tamanho: `scripts/limits.sh`.

## Frontmatter

- Toda nota tem `tags` (exceto `README.md` e arquivos ocultos), com 1 a 3 níveis (`tema` ou `area/subarea/tema`).
- **Tag-folha:** declare só a mais profunda de cada hierarquia (`deus/ortodoxo`, não `deus` + `deus/ortodoxo`). Prefixos de eixos diferentes coexistem (`deus/ortodoxo` + `regiao/continente-norte`).
- **`aliases`:** opcional, exceto quando o H1 difere do nome do arquivo (ex: `# A Campanha do Egito` em `Campanha do Egito.md`): o H1 entra obrigatoriamente. Use também para codinomes, títulos alternativos, designações provisórias e nomes em outros idiomas.

```yaml
---
tags:
  - personagem/moc
  - regiao/continente-norte
aliases:
  - O Imperador
---
```

## Links

- `[[Nome]]` resolve pelo nome do arquivo em qualquer pasta (inclusive `archived/`). Nunca use caminho: `[[pasta/Nota]]` quebra se a nota for movida.
- **Alias:** o link exige o nome real: `[[Napoleão Bonaparte|O Imperador]]`. `[[O Imperador]]` é link fantasma.
- **MOCs:** `[[Sub-nota]]` sem caminho; texto de exibição por alias (`[[Sub-nota|Texto]]`).
- **Nomes de arquivo:** sem `\ / : * ? " < > | # ^ [ ]` e sem ponto inicial.

## Texto

- **Espaçamento:** uma linha em branco entre blocos (parágrafos, listas, tabelas, callouts, code blocks, imagens).
- **Negrito:** só na primeira menção de um conceito-chave ou em rótulos de metadados (`- **Chave:** Valor`). Máximo de 3 por seção H2 (rótulos não contam). Proibido para ênfase em palavras comuns.
- **Itálico:** ênfase metalinguística ou observações da revisão. Máximo de 2 por nota.
- **Negrito+itálico juntos:** proibido.
- **Tabelas:** até 5 colunas e 15 linhas de dados; sem listas aninhadas, quebras de linha, código inline ou células mescladas.
- **Callouts:** `note`, `info`, `tip`, `warning`, `danger`, `abstract`, `question`, `example`, `quote`, `success`, `failure`, `bug`; título opcional (`> [!info] Título`).
- **Imagens:** `![[arquivo.ext]]`, em `images/` ao lado da nota; legenda opcional em itálico na linha seguinte.

## Brevidade

- H2 acima de ~300 palavras: subdividir (H3) ou extrair para notas filhas.
- Nota acima do teto de palavras (`limits.sh`): o `validate.sh` emite AVISO (não bloqueia). Trate no merge: condense `## Evolução narrativa` (fatos de estado, sem rotina) e, se a nota não tiver Evolução, avalie dividir por H2 em notas filhas. O `read-note` avisa e corta a Evolução longa.
- Isentas do teto de palavras: notas-mestras (`misterios.md`, `diario_de_roselle.md`, `historia/linha_do_tempo.md`), MOCs (`personagem/moc`, `moc-geopolitica.md`) e índices arquivados (`personagem/moc/arquivado`).
- Limites de parágrafos de personagem: `entity-rules/personagem.md`. Se der para dizer em menos palavras, use menos.

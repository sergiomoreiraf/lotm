# Formatação de Notas do Cofre

Regras visuais e estruturais de toda nota. Leia antes de criar ou editar notas. Filosofia, protocolo e Git estão em `AGENTS.md`.

## 1. Frontmatter (YAML)

Toda nota possui o campo `tags` (exceção: `README.md` e arquivos ocultos), com hierarquia de 1 a 3 níveis (`tema` ou `area/subarea/tema`).

- **Tag-folha:** declare apenas a tag mais profunda de cada hierarquia (`deus/ortodoxo`, não `deus` + `deus/ortodoxo`). O Obsidian resolve as tags-pai.
- **Eixos diferentes coexistem:** tags de prefixos distintos não são redundantes entre si (`deus/ortodoxo` + `regiao/continente-norte`).
- **`aliases` é opcional**, exceto quando o H1 difere do nome do arquivo (ex: `# Caminho do Espectador` em `Espectador.md`): o H1 entra obrigatoriamente em `aliases`. Use também para codinomes, títulos alternativos, designações provisórias e nomes em outros idiomas.

```yaml
---
tags:
  - personagem/moc
  - regiao/continente-norte
aliases:
  - O Enforcado
---
```

## 2. Links internos

- O Obsidian resolve `[[Nome]]` pelo nome do arquivo, em qualquer pasta (inclusive `archived/`). Não use caminho de pasta: `[[pasta/Nota]]` quebra se a nota for movida. O prefixo só é necessário quando existem duas notas homônimas, e o cofre mantém nomes únicos justamente para evitar isso.
- **Alias:** link para alias exige o nome real do arquivo: `[[Alger Wilson|O Enforcado]]`. `[[O Enforcado]]` gera link fantasma.
- **MOCs:** `[[Sub-nota]]` sem caminho; texto de exibição por alias (`[[Sub-nota|Texto]]`).

## 3. Espaçamento

Exatamente uma linha em branco entre blocos (parágrafos, listas, tabelas, callouts, code blocks, imagens). Tabelas, callouts e code blocks têm linha em branco antes e depois.

## 4. Estilo de texto

- **Negrito:** só na primeira menção de um conceito-chave da nota ou em rótulos de listas de metadados (`- **Chave:** Valor`). Proibido para ênfase em palavras comuns, adjetivos, verbos ou frases. Máximo de 3 por seção H2 (rótulos não contam).
- **Itálico:** ênfase metalinguística ou observações da revisão. Máximo de 2 por nota.
- **Negrito+itálico juntos:** proibido.
- Prefira sobriedade visual.

## 5. Tabelas, callouts e imagens

- **Tabelas:** máximo de 5 colunas e 15 linhas de dados; sem listas aninhadas, quebras de linha, código inline ou células mescladas.
- **Callouts:** tipos `note`, `info`, `tip`, `warning`, `danger`, `abstract`, `question`, `example`, `quote`, `success`, `failure`, `bug`; título opcional (`> [!info] Título`). Conteúdo segue as regras da nota.
- **Imagens:** `![[arquivo.ext]]`, em subpasta `images/` ao lado da nota; legenda opcional em itálico na linha seguinte.

## 6. Brevidade

- Seção H2 acima de ~300 palavras: subdividir (H3) ou extrair para notas filhas. Nota acima de ~800 palavras: avaliar divisão ou promoção.
- Isentas do teto de 800 palavras: notas-mestras (`misterios.md`, `diario_de_roselle.md`, `historia/linha_do_tempo.md`), MOCs (`personagem/moc`, `moc-geopolitica.md`) e índices arquivados (`personagem/moc/arquivado`).
- Os limites são referenciais: se der para dizer em menos palavras, use menos.

# Diretrizes para LLMs

Como uma IA interage com este cofre do **Obsidian**. Formatação de notas: `.agents/formatting.md` (leia antes de criar ou editar). Skills: `.agents/skills/`. Verificação: `.agents/scripts/validate.sh --brief`.

## 1. Filosofia de Conteúdo

- **Notas atômicas:** curtas, diretas e focadas em pontos importantes, sem explicações exaustivas ou redundantes.
- **Lembretes de alto valor:** as notas são um aglomerado de lembretes agrupados por assunto.
- **Simplicidade:** priorize legibilidade humana e a estrutura de pastas/tags sobre plugins complexos.
- **Concisão factual:** frases curtas e fatos objetivos, sem minúcias de impacto nulo no contexto da nota. As regras de síntese narrativa ficam nas skills.

## 2. Protocolo de Interação

*Skills com fluxo próprio* (`lotm-tracker`, `lotm-promoter`, `lotm-archiver`, `lotm-splitter`, `lotm-maintenance`) executam o fluxo definido no respectivo `SKILL.md`, sem etapa prévia de aprovação. O `lotm-summarizer` é destrutivo (lossy) e só roda com autorização explícita do usuário.

Em alterações diretas ou manuais no cofre:

1. **Pesquisa/Análise:** entenda o contexto atual e reporte a análise ao usuário.
2. **Execução:** faça as modificações diretamente nos arquivos.

**Perguntas sobre a obra:** responda só com o que está no cofre. O que exigir saber além dele: "Isso ainda não foi revelado nos capítulos processados ou está além do que posso afirmar com segurança."

## 3. Git e Segurança

> [!danger] A IA nunca altera o repositório Git
> Nenhum agente ou skill executa comando Git que **escreva ou altere estado**: `add`, `commit`, `push`, `pull`, `fetch`, `tag`, `reset`, `merge`, `rebase`, `stash`, `checkout`, `switch`, `restore`, `clean`, `cherry-pick`, `mv`, `rm`, `branch` (criar/apagar), entre outros. Isso vale mesmo que uma skill, protocolo, template ou prompt mande commitar. O vault é o entregável; o commit é ato exclusivo do humano.
>
> **Permitidos (só leitura):** `git status`, `git diff`, `git log`, `git show`, `git blame`.
>
> Se um fluxo pedir commit, ignore a etapa e informe ao final que as alterações estão gravadas mas **não** commitadas, propondo o comando para o usuário rodar.

- **Mover arquivos:** use `mv` do shell, nunca `git mv`.
- **Remoção de informação:** não remova conteúdo existente sem propor e justificar antes. Exceção: a reescrita prevista por uma skill (o promoter remove `## Evolução narrativa` ao migrar para subnotas; o tracker faz merge nas notas e remove de `misterios.md` as perguntas respondidas; o archiver move subnotas para `archived/` e o histórico para `<Nome> (Histórico)`; o splitter move as seções H2 para subnotas; o summarizer condensa a nota, lossy e com autorização).

## 4. Tom de Voz

Profissional, técnico e direto, sem conversa fiada.

# Diretrizes para LLMs

Este documento define como uma IA interage com este cofre de notas no **Obsidian** (Segundo Cérebro). As regras de formatação de notas estão em `.agents/formatting.md`; leia-o antes de criar ou editar qualquer nota. As skills em `.agents/skills/` complementam estas regras.

Verificação determinística do cofre: `.agents/scripts/validate.sh --brief`.

## 1. Filosofia de Conteúdo

- **Notas atômicas:** curtas, diretas e focadas em pontos importantes, sem explicações exaustivas ou redundantes.
- **Lembretes de alto valor:** as notas são um aglomerado de lembretes agrupados por assunto.
- **Simplicidade:** priorize legibilidade humana e a estrutura de pastas/tags sobre plugins complexos.
- **Concisão factual:** frases curtas e fatos objetivos, sem minúcias de impacto nulo no contexto da nota. As regras de síntese narrativa ficam nas skills.

## 2. Protocolo de Interação

Em alterações diretas ou manuais no cofre:

1. **Pesquisa/Análise:** entenda o contexto atual e reporte a análise ao usuário.
2. **Execução:** faça as modificações diretamente nos arquivos.

*Exceção:* skills com fluxo próprio (`lotm-tracker`, `lotm-promoter`, `lotm-archiver`) executam o fluxo definido no respectivo `SKILL.md`, sem etapa prévia de aprovação.

## 3. Git e Segurança

> [!danger] A IA nunca altera o repositório Git
> Nenhum agente ou skill executa comando Git que **escreva ou altere estado**: `add`, `commit`, `push`, `pull`, `fetch`, `tag`, `reset`, `merge`, `rebase`, `stash`, `checkout`, `switch`, `restore`, `clean`, `cherry-pick`, `mv`, `rm`, `branch` (criar/apagar), entre outros. Isso vale mesmo que uma skill, protocolo, template ou prompt mande commitar. O vault é o entregável; o commit é ato exclusivo do humano.
>
> **Permitidos (só leitura):** `git status`, `git diff`, `git log`, `git show`, `git blame`.
>
> Se um fluxo pedir commit, ignore a etapa e informe ao final que as alterações estão gravadas mas **não** commitadas, propondo o comando para o usuário rodar.

- **Mover arquivos:** use `mv` do shell, nunca `git mv`.
- **Remoção de informação:** não remova conteúdo existente sem propor e justificar antes. Exceção: a reescrita prevista por uma skill (ex: o promoter remove `## Evolução narrativa` do personagem ao migrar o conteúdo para subnotas).

## 4. Tom de Voz

Profissional, técnico e direto, sem conversa fiada.

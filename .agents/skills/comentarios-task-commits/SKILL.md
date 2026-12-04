---
name: comentarios-task-commits
description: >-
  Escreve comentarios para ferramentas de gestao (Jira, Monday, ClickUp, Trello,
  Linear, etc.) e mensagens de commit padrao (sem cz) para `flutter_template`.
  Use SEMPRE que pedir um comentario/atualizacao para task ("escreve pro
  jira/monday/clickup", "comentario da tarefa", "atualiza o card") OU uma
  mensagem de commit generica ("escreve o commit", "mensagem de commit").
  Comentario de task = portugues, humano, simples, primeira pessoa do singular,
  titulo em negrito + descricao em blockquote. Commit = ingles, Conventional
  Commits, corpo tecnico detalhado com secao Evidence. Em AMBOS: nunca use
  travessao nem emoji.
---

# Comentários de task e mensagens de commit (`flutter_template`)

Dois registros distintos que **nunca se misturam**:
- **Comentário de task:** português, humano, simples, em primeira pessoa do singular (`**Título**` acima de `> blockquote`).
- **Mensagem de commit:** inglês, **Conventional Commits**, corpo técnico detalhado com seção `Evidence`.

> Vale `.agents/rules/general.md`: nunca execute `git commit` ou `git push` via terminal do agente sem pedido explícito do usuário (use apenas comandos `git` de leitura para inspecionar o stage). Se o usuário mencionar `cz` ou `commitizen`, use a skill `criar-commit-cz`.

## Regras gerais (valem para os dois)

- **Nunca use travessão** (`—` ou `–`). Use vírgula, ponto, ou reescreva a frase.
- **Nunca use emoji.**
- Escreva de forma humana, simples e natural; no comentário da task, use **primeira pessoa do singular** ("Eu fiz", "Ajustei", "Validei", "Corrigi", "Conferi").

---

## Comentários para a task (Jira, Monday, ClickUp, etc.)

```markdown
**Título do comentário**

> Descrição do comentário, em primeira pessoa, explicando o que eu fiz, o que
> validei e se ficou tudo certo.
```

- Evite jargão técnico no comentário de task (prefira linguagem de produto/fluxo).
- Adaptações por plataforma: Jira (`{quote}...{quote}` se `>` não renderizar), Monday/ClickUp/Trello/Linear (markdown padrão), Asana (texto simples com título em negrito).

---

## Mensagens de commit (padrão sem `cz`)

Inglês, **Conventional Commits** (`feat`, `fix`, `refactor`, `test`, `chore`, `docs`, `ci`, `build`), com escopo real do `flutter_template` (`core`, `home`, `login`, `clients`, `ci`, `config`, `docs`).

Inspecione o stage antes com `git status --porcelain` e `git diff --cached --stat`.

```text
type(scope): short description

Detailed description:

Explain the technical changes made.
Explain why the change was necessary.
Mention the affected files, classes or flows.

Evidence:

Manual validation:
Logs checked:
Tests executed:
Result:
```

### Quando o usuário pedir os dois de uma vez
Entregue **primeiro o comentário da task** (português, humano) e **depois a mensagem de commit** (inglês, técnica), sem misturar estilos.

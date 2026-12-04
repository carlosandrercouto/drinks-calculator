---
name: abrir-pr
description: >-
  Monta a mensagem de abertura de PR (Pull Request) para `carlosandrercouto/flutter-template`
  ja preenchida pelo contexto do que foi feito, pronta pra colar no GitHub. Use SEMPRE que
  pedir: "monta a PR", "prepara a PR", "abre a PR", "PR pronta", "gera o texto da PR",
  "descricao da PR". A skill le o contexto (branch atual, git diff main...HEAD, commits),
  e preenche: TITULO em portugues (Conventional Commits) + CORPO em portugues humano,
  sem travessao nem emoji. NUNCA faz push, abre a PR ou apaga branch por conta propria.
---

# Abrir PR (`flutter_template`)

Gera o título + corpo da PR preenchidos a partir do diff contra a base (`main` por padrão no repositório `carlosandrercouto/flutter-template`).

> Vale `trabalho-seguro` e `.agents/rules/general.md`: **somente comandos `git` de leitura**. Nunca faz `push`, não abre PR (`gh pr create`) e não apaga branch sem pedido explícito.

## Padrão (não negociável)

- **Título:** português, Conventional Commits (`<tipo>(<escopo>): <resumo>`).
  Exemplo: `feat(home): adiciona filtro por periodo na listagem de transacoes`
- **Corpo:** português humano, tom simples (seguindo `comentarios-task-commits`).
- **Sem travessão (`—` ou `–`) e sem emoji** em nada.
- **Base da PR:** `main` (o CI `.github/workflows/dart.yml` dispara em PRs para `main`). Se estiver usando outra base, pergunte antes.
- **Segurança:** confirme que `.env`, `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, `*.jks` e `key.properties` não entraram no diff.

## Procedimento

1. **Reancorar (somente leitura):**
   ```bash
   git branch --show-current
   git status -sb
   ```
   Confirme a base (`main`, ou outra se indicada pelo usuário).

2. **Levantar o contexto:**
   ```bash
   git log main..HEAD --oneline
   git diff main..HEAD --stat
   git diff main..HEAD
   ```
   Extraia do nome da branch e dos commits o `tipo` (`feat`, `fix`, `refactor`, `chore`, `test`, `docs`) e o `escopo` (`core`, `home`, `login`, `clients`, `ci`, `config`, etc.). Preserve ID da task se houver.

3. **Verificar se existe template de PR:**
   - Atualmente o projeto não possui `.github/PULL_REQUEST_TEMPLATE.md` (cheque antes caso tenha sido criado; se não existir, use o modelo padrão abaixo).

4. **Checar status do CI local (opcional ou citar o que já foi rodado na sessão):**
   - `fvm dart format --output=none --set-exit-if-changed .`
   - `fvm flutter analyze --fatal-infos --fatal-warnings`
   - `fvm flutter test --coverage`

5. **Entregar** título + corpo prontos pra colar. Só forneça o comando `gh pr create` se o dev pedir (e nunca rode sem permissão explícita):
   ```bash
   gh pr create -B main -H <branch> -t "<titulo>" -F <arquivo-corpo.md>
   ```

## Modelo padrão de corpo

```markdown
## Task
[<ID-DA-TASK>](<link-para-task>) • Base: `main`

## Resumo
<Descrição curta do objetivo da mudança.>

## Alterações
- <bullet 1: o que mudou e onde>
- <bullet 2>

## Testes Realizados
<Resultado de `flutter analyze --fatal-infos --fatal-warnings`, `dart format` e `flutter test`.>

### Como testar
1. <passo 1>
2. <passo 2>
3. Verificar que <resultado esperado>

## Evidências
### Sucesso
<prints, vídeos ou logs do fluxo de sucesso.>

### Falha e reload
<prints, vídeos ou logs dos fluxos de falha e reload.>
```

## Referências

- `.github/workflows/dart.yml` (pipeline de CI em PRs para `main`).
- Skill `comentarios-task-commits` e `trabalho-seguro`.

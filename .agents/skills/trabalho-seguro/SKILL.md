---
name: trabalho-seguro
description: >-
  Protocolo de trabalho seguro para atuar em `flutter_template` sem quebrar nada.
  Consulte e siga SEMPRE no INICIO de qualquer tarefa de implementacao, mudanca,
  correcao, refatoracao ou setup, ANTES de escrever/editar codigo ou rodar comandos
  que alterem algo ("vamos fazer X", "implementa Y", "corrige Z", "cria/altera ...").
  Estabelece os gates de partida (confirmar branch, levantar requisitos, montar
  checklist), regras durante a execucao e o fecho (nunca commitar/pushar sem
  permissao explicita). Nao se aplica a perguntas puramente informativas.
---

# Protocolo de trabalho seguro (`flutter_template`)

Harness comportamental para trabalhar no repositório `flutter_template` com segurança: entregar o que foi pedido sem quebrar arquitetura, testes ou CI.

## Regra zero

**Na dúvida, PARE e PERGUNTE.** Nunca atue sobre suposição não confirmada. Refazer ou reverter custa mais caro do que uma pergunta.

## 1. Antes de começar (gates de partida, obrigatório)

Não escreva nem rode nada que altere o projeto antes de passar por aqui:

1. **Branch certa (somente leitura git).** Rode `git branch --show-current` e `git status -sb`. Confirme com o usuário se é a branch correta para este trabalho. Se estiver em `main`, **não comece** mudanças sem avisar ou propor criar/trocar de branch (lembrando que criar/trocar branch exige autorização explícita).
2. **Estado limpo.** Se há mudanças não commitadas e não relacionadas ao pedido, sinalize antes de misturar seu trabalho com elas.
3. **Levantar requisitos.** Elimine ambiguidade com perguntas objetivas antes de executar. (Ver `references/kickoff-checklist.md`.)
4. **Plano de ação (checklist).** Apresente um checklist do que será feito. Em trabalho não-trivial, obtenha o **OK do usuário** antes de sair executando.
5. **Contexto do projeto.** Respeite `.agents/rules/general.md`, `.agents/rules/architecture-flutter.md`, `.agents/rules/design-system.md`, `.agents/rules/documentation.md`, `.agents/rules/unittests.md` e os workflows em `.agents/workflows/`. Use `lib/features/home/` como referência de feature.

## 2. Durante a execução

- **Fique no escopo.** Só mexa no plano aprovado. Encontrou algo fora do contexto que valeria arrumar? Anote e pergunte antes.
- **Passos pequenos e reversíveis.** Prefira mudanças incrementais e faça a menor alteração necessária preservando os contratos existentes.
- **Demonstre o que fica pronto.** Ao concluir cada item, informe resumo curto + evidência (`arquivo:linha`, saída de comando).
- **Cobertura completa.** Ao alterar uma feature em `lib/features/<feature>/`, verifique as camadas `domain`, `data` e `presentation` (e `lib/core/routes/` se houver nova rota) e mantenha os testes espelhados em `test/features/<feature>/` seguindo `.agents/rules/unittests.md` (`mocktail`, `bloc_test`, `test/mock_utils/`).
- **Verifique antes de dizer "pronto" (padrão do CI em `.github/workflows/dart.yml`):**
  - `fvm dart format --output=none --set-exit-if-changed .` (largura `120`, `trailing_commas: preserve`)
  - `fvm flutter analyze --fatal-infos --fatal-warnings`
  - `fvm flutter test --coverage` (meta `>= 90%` no escopo alterado)
  - `fvm flutter build apk --debug` (quando alterações envolverem código nativo ou build)
  Se algo falhar, informe a saída real. Nunca afirme concluído sem verificar.
- **Respeite a arquitetura existente:**
  - `flutter_bloc` (`Bloc` + `Equatable` + `part` files + `identityHashCode(this)` na base do `State`)
  - `dartz` (`Either<Failure?, T>`) com `TimeoutFailure`, `SessionExpiredFailure`, `ServerFailure`
  - `DataSource` estendendo diretamente o `Repository` abstrato e registrando erros no `FirebaseCrashlytics` + `dart:developer` `log()` (nunca `print()`)
  - `Navigator` + `RoutesList` enum + `getRoute` em `lib/core/routes/routes.dart`
  - `AppColors`, `AppStyles`, `TextColors`, `BackgroundExtensionColors` e `context.translate(...)` (`AppLocalizations`)
- **Migração de contrato:** quando uma API mudar chaves ou estrutura, atualize `Model.fromMap`, `MockHelper` (se aplicável), fixtures nos testes de `Model`/`DataSource` e valide sucesso e falha de parser.

## 3. Ações que exigem permissão explícita (nunca faça sozinho)

Ver a lista completa em `references/stop-and-ask.md`. Os principais:

- **Git de escrita:** `git commit`, `git push`, `git checkout` de troca de branch, `git reset`, `git rebase`, `git stash`, `--no-verify`, `--force`. Comandos `git` de **leitura** (`status`, `diff`, `log`, `branch`, `rev-parse`, `merge-base`) são permitidos.
- **Destrutivo / difícil de reverter:** deletar ou sobrescrever arquivo que você não criou nesta sessão, mexer em `.env`, `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, keystores ou `.github/workflows/`.
- **Ampliar escopo** além do plano combinado.
- **Alterar dependências** no `pubspec.yaml` sem discutir impacto e compatibilidade.

## 4. Ao concluir

- Resumo objetivo: **o que mudou**, **onde** (`arquivo:linha`), **como foi validado** (saída real de `dart format`, `flutter analyze`, `flutter test`) e **o que ficou de fora / próximos passos**.
- **Não commite por conta própria.** Aguarde pedido explícito do usuário.

## Boas práticas `flutter_template` (checklist rápido)

- [ ] `fvm dart format --output=none --set-exit-if-changed .` passou
- [ ] `fvm flutter analyze --fatal-infos --fatal-warnings` retornou `No issues found!`
- [ ] `fvm flutter test` passou 100%
- [ ] Sem `print()` / `debugPrint()` em produção (usar `dart:developer` `log()` nomeado)
- [ ] Sem credenciais/tokens em código, logs ou fixtures (`.env`, arquivos Firebase fora do git)
- [ ] Strings da UI via `context.translate(...)` (`assets/lang/`)
- [ ] Cores e textos via `AppColors`, `AppStyles` e `ThemeExtension` (`TextColors`, `BackgroundExtensionColors`)
- [ ] Documentação pública (`///`) em Português (Brasil) seguindo `.agents/rules/documentation.md`

## Referências

- `references/kickoff-checklist.md` — template do plano de ação e levantamento de requisitos.
- `references/stop-and-ask.md` — gatilhos que exigem parar e pedir confirmação.

# Checklist: Definition of Done (DoD) de Testes por PR / Escopo (`flutter_template`)

Antes de dar a tarefa por pronta (e para passar na validação da skill `valide-testes-unitarios`):

- [ ] **Estrutura espelhada:** Testes unitários e de widget/screen estão em `test/features/<feature>/**/*_test.dart` (ou `test/core/`), espelhando `lib/`.
- [ ] **Padrão de escrita:** Testes seguem **AAA (Arrange / Act / Assert)**, títulos em Português (Brasil), `mocktail`, `blocTest`, `reset(mock)` no `tearDown()`, conforme `.agents/rules/unittests.md`.
- [ ] **UseCase:** Cobre `Right` (sucesso) e `Left` (erro), validando repasse de parâmetros e `verify(...).called(1)`.
- [ ] **DataSource:** Cobre os **5 cenários obrigatórios** usando `ApiServiceMock` e `FirebaseCrashlyticsMock` (ou `FirebaseAuthHelperMock`): sucesso, erro de parser (`Left(null)` + Crashlytics), `TimeoutFailure`, `SessionExpiredFailure` e erro genérico (`Left(null)`).
- [ ] **Model (`fromMap`) e Entity:** Cobrem `Check type and if not null`, `Check returned data` com fixtures `Map<String, dynamic>` (nunca JSON String) e igualdade com `HelpersTestUtils.testObjectEquality`.
- [ ] **BLoC (`Bloc` / `Event` / `State`):** BLoC instanciado dentro de `build:`, `expect:` com `isA<State>()`, `verify:` com `verify(...).called(n)`, `verifyNoMoreInteractions(mock)` e inspeção do último estado (`bloc.state as ...`).
- [ ] **Screens e Widgets:** Validam renderização por estado (Loading, Empty, Error com retry, Success), interação real (`tap`) e navegação (`RoutesList`).
- [ ] **Suíte verde:** `fvm flutter test test/features/<feature>` passa 100% sem chamadas reais de rede/Firebase.
- [ ] **Cobertura LCOV >= 90%:** Cobertura agregada de linha nos arquivos de produção do escopo alvo é **>= 90%**, e arquivos abaixo de 90% foram analisados.
- [ ] **CI local verde:** `fvm dart format --output=none --set-exit-if-changed .`, `fvm flutter analyze --fatal-infos --fatal-warnings` e `git diff --check` passam sem erros.
- [ ] **Higiene:** Sem `print()` / `debugPrint()` (usar `dart:developer` `log()`), sem dados reais/sensíveis em mocks ou fixtures.

## Comandos de auditoria e validação

```bash
# 1. Suíte do escopo
fvm flutter test test/features/<feature>

# 2. Cobertura LCOV do escopo
fvm flutter test --coverage test/features/<feature>
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature> --min 90

# 3. Formatação, lint estrito do CI e diff check
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze --fatal-infos --fatal-warnings
git diff --check
```

## O que NÃO fazer para atingir os 90%

- **Não altere código de produção** apenas para inflar cobertura sem alinhamento prévio.
- **Não crie testes artificiais** ou tautológicos apenas para subir percentual; valide regras de negócio, fluxos de erro e comportamentos reais.
- **Não misture outros módulos, `*_export.dart` ou arquivos gerados** (`*.g.dart`, `*.freezed.dart`, `*.config.dart`) na conta do escopo alvo.

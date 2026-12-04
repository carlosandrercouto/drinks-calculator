---
name: escrever-testes
description: >-
  Escreve e mantem os testes unitarios e de widget/screen de `flutter_template`
  no padrao Clean Architecture + BLoC + dartz + mocktail + blocTest + AAA,
  alinhado a `.agents/rules/unittests.md` e garantindo no minimo 90% de cobertura
  LCOV no escopo alvo. Use SEMPRE que a tarefa envolver criar ou atualizar
  testes: "escreve/cria os testes da feature X", "testa o usecase/datasource/bloc/screen Y",
  "cobre com testes", "monta a suite", "aumenta a cobertura para 90%",
  "faz um teste de widget". Segue os requisitos da skill `valide-testes-unitarios`.
---

# Escrever testes (`flutter_template`)

Cobre o código novo ou alterado com testes completos por camada, mantém a suíte verde no CI e garante **no mínimo 90% de cobertura agregada de linha (LCOV)** no escopo alvo.

> Vale o `trabalho-seguro` e `.agents/rules/unittests.md` (AAA, títulos em Português, código em Inglês, `reset(mock)` no `tearDown()`, sem commit sem permissão). Ao concluir, valide seguindo `valide-testes-unitarios`.

## Contexto fixo do projeto (`flutter_template`)

1. **Package e SDK:** `package:flutter_template/...`, Flutter `3.41.6` via FVM (`fvm flutter` / `fvm dart`).
2. **Arquitetura Feature-First:**
   - Features em `lib/features/<feature>/{data,domain,presentation}` e infraestrutura em `lib/core/`.
   - Estado: `flutter_bloc` (`Bloc` com `Equatable` + `part`, `identityHashCode(this)` na classe base do State) e `Provider` global (`LocaleProvider`, `ThemeProvider`).
   - Retorno funcional: `dartz` (`Either<Failure?, T>` com `Right(...)` e `Left(...)`).
   - Mocks centralizados do projeto: `test/mock_utils/` (`ApiServiceMock`, `FirebaseAuthHelperMock`, `FirebaseCrashlyticsMock`) e utilitários em `test/core/helpers/helpers_test_utils.dart` (`HelpersTestUtils.setupFirebaseMocks()`, `HelpersTestUtils.testObjectEquality()`).
3. **Espelhamento obrigatório em `test/`:**
   - `test/features/<feature>/data/datasources/*_datasource_test.dart`
   - `test/features/<feature>/data/models/*_model_test.dart`
   - `test/features/<feature>/domain/entities/*_test.dart`
   - `test/features/<feature>/domain/usecases/*_usecase_test.dart`
   - `test/features/<feature>/presentation/bloc/*_{bloc,event,state}_test.dart`
   - `test/features/<feature>/presentation/ui/.../*_test.dart`
   - `test/core/.../*_test.dart` para infraestrutura em `lib/core/`

## Requisitos por camada (alinhados com `.agents/rules/unittests.md` e `valide-testes-unitarios`)

Organize cada teste em **AAA (Arrange / Act / Assert)** com títulos descritivos em Português (Brasil) e matchers específicos (`isTrue`, `isNull`, `isEmpty`, `isA<T>()`).

1. **Data (`DataSource` e `Model`):**
   - **DataSource (`ApiServiceMock` + `FirebaseCrashlyticsMock`):** valide a chamada ao `apiServiceMock.call(endpoint: ...)` (ou `FirebaseAuthHelperMock`) e cubra os **5 cenários obrigatórios**:
     1. Sucesso com mapeamento válido (`Right(Model/Entity)`)
     2. Erro de parser / mapa inválido (`Left(null)` + registro no `FirebaseCrashlyticsMock`)
     3. Timeout (`ApiResponseStatus.errorTimeout` -> `Left(TimeoutFailure)`)
     4. Sessão expirada (`ApiResponseStatus.errorSessionExpired` -> `Left(SessionExpiredFailure)`)
     5. Erro genérico (`ApiResponseStatus.errorGeneric` -> `Left(null)`)
   - **Model (`fromMap`):** use fixture `Map<String, dynamic>` no arquivo de teste (nunca JSON String) e cubra **Check type and if not null** (herda da `Entity`, tipos e `props`) e **Check returned data** (valores exatos mapeados). Use `HelpersTestUtils.testObjectEquality` quando validar `Equatable`.
2. **Domain (`Entity` e `UseCase`):**
   - **Entity:** cenário `Check type` no `setUpAll` validando tipo da entidade, tipo de cada propriedade e `props` (`isA<List>()`), além de `HelpersTestUtils.testObjectEquality` quando aplicável.
   - **UseCase:** mocke a interface do `Repository` com `mocktail` e cubra **Sucesso (`Right`)** e **Falha (`Left`)**, verificando o repasse de parâmetros e `verify(...).called(1)`.
3. **Presentation — BLoC (`Bloc`, `Event`, `State`):**
   - Use `blocTest<SeuBloc, SeuState>` sempre instanciando **nova instância** do BLoC dentro do `build: () { ... }` (nunca no `setUp`), configurando stubs no `build` e chamando `reset(mock)` no `tearDown()`.
   - No `expect:`, valide apenas sequência e tipos com `isA<SeuState>()`.
   - No `verify:`, valide `verify(...).called(n)`, `verifyNoMoreInteractions(mock)` e inspecione propriedades via `final lastState = bloc.state as SeuState;`.
   - Teste igualdade/`props` de Events e States com `HelpersTestUtils.testObjectEquality`.
4. **Presentation — UI (`Screen`, `Widget`):**
   - Valide renderização por estado (Loading, Empty, Error com retry, Success), interação real (`tap`, formulários) e navegação (`RoutesList`) usando `MockBloc` (`bloc_test`) e `NavigatorObserver`.
5. **Integração (`test/integration_tests/` ou `integration_test/`):**
   - Se o projeto possuir suíte integrada, mantenha sua execução separada da suíte unitária.

## Procedimento

1. **Mapear os alvos** da feature:
   ```bash
   python3 .agents/skills/escrever-testes/scripts/scaffold_tests.py --module <feature> --dry-run
   ```
2. **Gerar os esqueletos espelhados faltantes** (sem sobrescrever testes existentes):
   ```bash
   python3 .agents/skills/escrever-testes/scripts/scaffold_tests.py --module <feature>
   ```
3. **Implementar os testes pelos moldes** (`references/moldes.md`):
   - M1 UseCase · M2 DataSource · M3 Model (`fromMap`) + Entity · M4 BLoC (`blocTest`) + Event/State · M5 Screen / Widget · M6 Integração · M7 Clock injetável · M8 DI (`GetIt`).
   - Guia de Mocktail: `references/mocktail.md`.
4. **Regras duras ao escrever:**
   - Em `test/`, use sempre imports `package:flutter_template/...` (exceto mocks relativos em `test/mock_utils/` ou `test/core/helpers/`).
   - **Não altere código de produção** apenas para aumentar cobertura. Se algo impedir teste, aponte a refatoração mínima e peça confirmação antes.
   - **Nunca** execute chamadas reais de rede ou Firebase nos testes; use `test/mock_utils/` e `HelpersTestUtils.setupFirebaseMocks()`.
5. **Executar testes, formatação e análise estática (padrão do CI em `.github/workflows/dart.yml`):**
   ```bash
   fvm flutter test test/features/<feature>
   fvm dart format --output=none --set-exit-if-changed .
   fvm flutter analyze --fatal-infos --fatal-warnings
   ```
6. **Medir e garantir cobertura LCOV >= 90% (`references/cobertura.md`):**
   ```bash
   fvm flutter test test/features/<feature> --coverage
   python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature> --min 90 --html
   ```
   - Filtre `coverage/lcov.info` para `lib/features/<feature>/`, excluindo arquivos `*_export.dart` e arquivos gerados (`*.g.dart`, `*.freezed.dart`, `*.config.dart`).
7. **Conferir o DoD (`references/checklist-dod.md`) e fechar com `valide-testes-unitarios`.**

## Referências

- `references/moldes.md`: moldes M1 a M8 completos adaptados ao `flutter_template`.
- `references/mocktail.md`: API essencial, fallbacks e mocks em `test/mock_utils/`.
- `references/checklist-dod.md`: Definition of Done por escopo/PR (meta `>= 90%` + CI).
- `references/cobertura.md`: cálculo e filtragem LCOV em `lib/features/<feature>/`.
- `scripts/scaffold_tests.py`: gerador de esqueletos de teste espelhando `lib/features/<feature>/`.
- `scripts/coverage_report.py`: relatório de cobertura por feature (terminal + `coverage/report.html`).

# Regras de Arquitetura — Flutter & Dart (`flutter_template`)

Estas regras aplicam-se ao repositório `flutter_template` (Flutter `3.41.6` via FVM em `.fvmrc`, Dart SDK `>=3.8.0 <4.0.0`).

## 1. Descoberta e Consistência
- Antes de criar novos arquivos, respeite a arquitetura **Clean Architecture Feature-First** já adotada em `lib/features/<feature>/{data,domain,presentation}` e infraestrutura compartilhada em `lib/core/`.
- Gerência de estado oficial: **`flutter_bloc` (`Bloc` com `Equatable` + `part` files)** nas features e **`Provider` (`ChangeNotifier`)** apenas para estado global em `lib/main.dart` (`LocaleProvider`, `ThemeProvider`). Nunca introduza outra biblioteca de estado (Riverpod, GetX, MobX) sem aprovação explícita.
- Injeção de dependência: **`get_it`** (`GetIt.instance`) para serviços globais em `lib/main.dart` e injeção opcional via construtor nos `Bloc`s e `DataSource`s (facilitando mocks em testes).
- Navegação: **`Navigator` + `RoutesList` enum + `getRoute`** em `lib/core/routes/routes.dart`, envolvendo cada tela com seu `BlocProvider` na entrada da rota.
- Use `lib/features/home/` como módulo de referência para novos fluxos.

## 2. Organização e Código Limpo
- Separe rigorosamente:
  - **Domain (`domain/`):** `Entities` (`Equatable`), `Repositories` (classes abstratas retornando `Future<Either<Failure?, T>>` com `dartz`) e `UseCases` (estendendo `UseCase<Type, Params>` de `lib/core/usecases/usecase.dart`). Proibido importar Flutter UI (`material.dart`, `widgets.dart`) ou `Data`.
  - **Data (`data/`):** `DataSources` que estendem diretamente a classe abstrata do `Repository` (recebendo `ApiService`, `FirebaseAuthHelper` ou `FirebaseCrashlytics` injetáveis no construtor) e `Models` que estendem a `Entity` com factory `fromMap({required Map<String, dynamic> map})`.
  - **Presentation (`presentation/`):** `Bloc`/`Event`/`State` (base `State` com `identityHashCode(this)` em `props` para garantir unicidade) e `ui/{screens,widgets}` declarativas ("UI burra").
- Quebre widgets grandes em classes privadas ou widgets reutilizáveis (`StatelessWidget` preferencialmente) em vez de métodos auxiliares `_build...` retornando `Widget`.
- Use `const` sempre que possível para otimizar rebuilds.
- Null-safety estrito: evite o operador `!` (bang) em dados externos ou assíncronos. Nos `Models` (`fromMap`), **confie no response do contrato**: faça casts diretos para campos obrigatórios (ex.: `map['campo'] as String`, `(map['valor'] as num).toInt()`), usando fallback (`(map['opcional'] as bool?) ?? false`) apenas em campos explicitamente opcionais, e **nunca adicione `throw` manual** dentro de `fromMap` — qualquer erro de tipo/contrato deve subir naturalmente para o `try-catch` do `DataSource`.
- Trate explicitamente erros de API via `ApiResponseStatus` (`success`, `errorTimeout`, `errorSessionExpired`, `errorGeneric`) mapeados para `TimeoutFailure`, `SessionExpiredFailure`, `ServerFailure` ou `Left(null)` com registro no `FirebaseCrashlytics` e `dart:developer` `log()`.
- Quando existir contrato verificado em `docs/tasks/<TASK-ID>/01b-api-contract.md`, implemente `Models`/`fromMap` respeitando estritamente as chaves reais e a anulabilidade do contrato, sem inventar campos ou fallbacks defensivos desnecessários, e use as fixtures sanitizadas nos testes unitários.
- Mantenha arquivos de export barrel (`entities_export.dart`, `models_export.dart`, `usecases_export.dart`, `widgets_export.dart`) apenas nas pastas padronizadas.

## 3. UI e Design System
- Nunca use cores, fontes ou espaçamentos arbitrários hardcoded (`Color(0xFF...)`) nas telas. Consuma `Theme.of(context)`, `AppColors`, `AppStyles` (fonte `OpenSans`), `TextColors`, `BackgroundExtensionColors` e `context.translate(...)` (`AppLocalizations`), conforme `.agents/rules/design-system.md`.
- Toda tela assíncrona deve tratar os 4 estados obrigatórios: **Loading**, **Empty**, **Error** (com ação de retry) e **Success**.

## 4. Testes e Qualidade Obrigatórios
- **Padrão do projeto:** siga `.agents/rules/unittests.md` e as skills `escrever-testes` / `valide-testes-unitarios` (`mocktail`, `bloc_test`, mocks centralizados em `test/mock_utils/` e `HelpersTestUtils` em `test/core/helpers/helpers_test_utils.dart`).
- **Espelhamento:** espelhe `lib/` em `test/` (`data/datasources`, `data/models`, `domain/entities`, `domain/usecases`, `presentation/bloc`, `presentation/ui`).
- **Correção de Bugs:** toda correção exige um teste de regressão que reproduz o bug, falha antes da correção e passa depois.
- **Critério de pronto (alinhado ao CI em `.github/workflows/dart.yml`):**
  - `fvm dart format --output=none --set-exit-if-changed .` (largura `120`, `trailing_commas: preserve` em `analysis_options.yaml`)
  - `fvm flutter analyze --fatal-infos --fatal-warnings` sem erros/avisos
  - `fvm flutter test --coverage` passando 100% (meta `>= 90%` no escopo alterado)

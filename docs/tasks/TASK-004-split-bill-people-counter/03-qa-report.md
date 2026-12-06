# QA & Code Review Report — TASK-004-split-bill-people-counter

- **Tipo da Task:** FEATURE
- **Ciclo:** 1
- **Veredito:** **APPROVED**

## Gate 1 — Análise Estática e Code Review
- [x] `fvm dart format --output=none --set-exit-if-changed .` retornou 0 (`Formatted 137 files (0 changed) in 0.20 seconds.`).
- [x] `fvm flutter analyze --fatal-infos --fatal-warnings` retornou `No issues found! (ran in 1.6s)`.
- [x] `git diff --check` retornou 0 (sem erros de formatação/whitespace).
- [x] Aderência às `.agents/rules/` (`general.md`, `architecture-flutter.md`, `design-system.md`, `documentation.md`, `unittests.md`).
- [x] Fidelidade ao `01b-api-contract.md` — **N/A** (feature 100% local via `SharedPreferencesService`, sem API).
- [x] Cobertura LCOV no escopo alterado `>= 90%`:
  - `features/table_counter`: **98.0%** (`399/407` linhas, `12/13` arquivos)
  - `features/shell`: **100.0%** (`35/35` linhas, `1/1` arquivo)
  - Global (`TOTAL`): **94.2%** (`2205/2341` linhas)

### Auditoria de Código e Regras
- **Clean Architecture:** `TableCounterEntity` pura no domínio com `Equatable` e getters derivados (`subtotal`, `serviceFeeAmount`, `totalAmount`, `amountPerPerson`); `TableCounterModel` estende a entidade e implementa `fromMap`, `fromEntity` e `toMap` com clamp (`peopleCount` em `1..99`, `billTotal >= 0`, `serviceFeePercent >= 0`); `TableCounterBloc` e eventos seguem `flutter_bloc` + `UseCase` (`Either<Failure?, T>`).
- **Design System & UI:** Widgets declarativos com classes privadas pequenas (`_BillInputsSection`, `_LabeledInputColumn`, `_QuickFeeChipsRow`, `_AnimatedPersonBadge`, `_OverflowPeopleBadge`, `_SummaryBreakdownRow`, `_ZeroBillHintSection`, `_ZeroBillHintBanner`, `_AnimatedShellTab`), sem métodos `_build...`, sem cores ou textos hardcoded (`AppColors`, `AppStyles`, `TextColors`, `BackgroundExtensionColors`, `DrinksThemeColors`, `context.translate`). `TextField` configurado com `keyboardType`, `textCapitalization` e `textInputAction`.
- **Documentação & Testes:** Doc comments em Português (Brasil) com referências entre `[]`; testes estruturados em AAA com `Mocktail`, `blocTest`, `HelpersTestUtils.testObjectEquality` e `reset()` em `tearDown()`.

## Gate 2 — Validação Funcional (Critérios de Aceite)
Execução completa: `fvm flutter test --coverage` — **103 testes passaram (`All tests passed!`)**.

| Critério | Status | Evidência (Teste / Execução) |
| :--- | :--- | :--- |
| CA-01 | ✅ | `assets/lang/pt.json` (`"Rachar Conta"`), `assets/lang/en.json` (`"Split Bill"`), `main_shell_screen.dart` (`Icons.groups_outlined` / `Icons.groups_rounded`); validado em `main_shell_screen_test.dart` e `table_counter_screen_test.dart`. |
| CA-02 | ✅ | `people_counter_card_widget_test.dart` e `table_counter_screen_test.dart` validam início com `1` pessoa (`-1` desabilitado), incremento até `4` (`4` ícones `Icons.person_rounded`, `-1` habilitado) e decremento. |
| CA-03 | ✅ | `people_counter_card_widget.dart` limita em `10` ícones individuais e exibe pill `+N`; validado para `12`, `14` (`+4`) e `99` (`+89`) sem overflow. |
| CA-04 | ✅ | `table_counter_screen_test.dart` valida `R$ 450,00` / `4` pessoas / `10%`: Taxa `R$ 45,00`, Total Geral `R$ 495,00` e Valor por Pessoa `R$ 123,75`. |
| CA-05 | ✅ | `table_counter_screen_test.dart` valida chips `0%` (`112,50`), `12%` (`504,00` / `126,00`), `15%` (`517,50`) e taxa customizada `8%` (`486,00` / `121,50`). |
| CA-06 | ✅ | `table_counter_screen_test.dart` valida estado inicial com `billTotal == 0` exibindo `_ZeroBillHintBanner` (`split_bill_zero_hint`). |
| CA-07 | ✅ | `table_counter_model_test.dart` valida `fromMap` com JSON legado sem `billTotal` (`0.0`); `table_counter_screen_test.dart` valida restauração via repositório. |
| CA-08 | ✅ | `table_counter_screen_test.dart` e `table_counter_bloc_test.dart` validam reset para `0,00` / `1` pessoa / `10%` e exibição da `SnackBar` `"Conta limpa com sucesso."`. |
| CA-09 | ✅ | `MediaQuery.disableAnimationsOf(context)` respeitado em `PeopleCounterCardWidget`, `TableSummaryCardWidget` e `MainShellScreen`; validado em tela estreita `320x640` sem overflow em `people_counter_card_widget_test.dart` e `table_counter_screen_test.dart`. |

### Estados de Tela (UX Spec)
- [x] Loading (`TableCounterLoadingState` / `TableCounterInitialState` -> `CircularProgressIndicator(color: AppColors.primary)`)
- [x] Empty / Zero (`billTotal <= 0` -> `R$ 0,00` + `_ZeroBillHintBanner` com `split_bill_zero_hint`)
- [x] Error (`TableCounterErrorState` mantendo fallback seguro da entidade)
- [x] Success (`TableCounterLoadedState` / `TableCounterResetSuccessState` com `SnackBarUtils.showSnackBarBlack`)

## Verificações Específicas — FEATURE
- [x] Segue o padrão Clean Architecture + BLoC do projeto (`Entity`, `Model`, `DataSource`, `Repository`, `UseCases`, `Bloc`, `widgets_export.dart`), com remoção do obsoleto `circular_drink_counter_widget.dart`.
- [x] Sem alterações fora do escopo da `TASK-004`.
- [x] Suíte pré-existente 100% verde (103 testes passando sem regressão).

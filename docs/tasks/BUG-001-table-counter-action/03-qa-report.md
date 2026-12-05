# QA & Code Review Report — BUG-001-table-counter-action

- **Tipo da Task:** BUGFIX
- **Ciclo:** 1
- **Veredito:** **APPROVED**

## Gate 1 — Análise Estática e Code Review
- [x] `fvm dart format --output=none --set-exit-if-changed .` retornou 0 (`Formatted 135 files (0 changed) in 0.14 seconds.`).
- [x] `fvm flutter analyze --fatal-infos --fatal-warnings` retornou `No issues found! (ran in 1.8s)`.
- [x] `git diff --check` retornou 0 (sem problemas de formatação ou marcadores de conflito).
- [x] Aderência às `.agents/rules/` (`general.md`, `architecture-flutter.md`, `design-system.md`, `documentation.md`, `unittests.md`):
  - `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`: widget privado `const _ZeroCountHintBanner` (`StatelessWidget`), sem métodos `_build...`, utilizando `BackgroundExtensionColors`, `DrinksThemeColors`, `TextColors`, `AppColors.primary`, `AppStyles.medium12()`, `BorderRadius.circular(12)`, grid 4pt/8pt, `Expanded` contra overflow e `context.translate('table_counter_zero_hint')`, fiel ao `02-ux-spec.md`.
  - `assets/lang/pt.json` e `assets/lang/en.json`: chave `"table_counter_zero_hint"` adicionada em ambos os idiomas conforme especificado.
  - `test/features/table_counter/presentation/ui/table_counter_screen_test.dart`: segue padrão AAA, títulos em Português (Brasil), matchers específicos e verificação real dos critérios de aceite.
- [x] Fidelidade ao `01b-api-contract.md`: N/A (`Envolve API: NÃO`).
- [x] Cobertura LCOV no escopo alterado `>= 90%` (`96.7%`, `357/369` linhas no módulo `features/table_counter` via `python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module table_counter --min 90`).

## Gate 2 — Validação Funcional (Critérios de Aceite)
Execução completa da suíte: `fvm flutter test --coverage` — `90` testes executados, `All tests passed!` (exit code `0`).

| Critério | Status | Evidência (Teste / Execução) |
| :--- | :--- | :--- |
| CA-01 | ✅ | `test/features/table_counter/presentation/ui/table_counter_screen_test.dart:79-115` (`CA-01 e CA-02`) — preenche `45000` e `4` com `count == 0`, confirma `0,00` nos dois valores de `TableSummaryCardWidget`, `Icons.info_outline_rounded` e `'Adicione ao menos 1 item no +1 para calcular.'`. |
| CA-02 | ✅ | `test/features/table_counter/presentation/ui/table_counter_screen_test.dart:116-126` (`CA-01 e CA-02`) — toca `+1`, `count` passa para `1`, exibe `495,00` e `123,75` em tempo real e oculta ícone e texto de orientação. |
| CA-03 | ✅ | `test/features/table_counter/presentation/ui/table_counter_screen_test.dart:129-178` (`CA-03`) — valida retorno a `0` via `-1` e via `Resetar Mesa`, confirmando `0,00` e reexibição imediata da orientação. |
| CA-04 | ✅ | `test/features/table_counter/presentation/ui/table_counter_screen_test.dart:18-77` e testes de `TableCounterEntity` / `TableCounterBloc` — incremento/decremento, inputs, chip `0%` e reset seguem passando na suíte de 90 testes. |
| CA-05 | ✅ | `test/features/table_counter/presentation/ui/table_counter_screen_test.dart:180-205` (`CA-05`) — altera `LocaleProvider` para `Locale('en', 'US')` e valida `'Add at least 1 item using +1 to calculate.'` e `Icons.info_outline_rounded`. |

### Estados de Tela (UX Spec)
- [x] Loading `N/A`
- [x] Empty (`table.count == 0`) — `_ZeroCountHintBanner` exibido dentro de `TableSummaryCardWidget` com valores em `R$ 0,00`
- [x] Error `N/A`
- [x] Success (`table.count >= 1`) — `_ZeroCountHintBanner` removido da árvore e valores recalculados em tempo real

## Verificações Específicas — BUGFIX
- [x] Causa raiz registrada: `lib/features/table_counter/domain/entities/table_counter_entity.dart:25-34` (`subtotal => count * unitPrice` retorna `0.0` quando `count == 0`, zerando `totalAmount` e `amountPerPerson`), sem orientação visual em `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart` indicando a dependência do `+1`.
- [x] Correção mínima, atuando na causa raiz e restrita ao escopo (`table_summary_card_widget.dart`, `assets/lang/pt.json`, `assets/lang/en.json` e `table_counter_screen_test.dart`), preservando cálculo reativo, `TableCounterEntity` e `TableCounterBloc`.
- [x] Teste de regressão `test/features/table_counter/presentation/ui/table_counter_screen_test.dart:79-178` (`CA-01 e CA-02` e `CA-03`) exige a exibição e ocultação dinâmica da orientação quando `count == 0`, falhando antes da correção e passando com ela.
- [x] Fluxos de Risco de Regressão validados (`+1`/`-1`, `Preço Unitário`, `Pessoas`, chip `0%`, `Resetar Mesa` e idioma `en`).

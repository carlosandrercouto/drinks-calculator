# UX/UI Spec — TASK-003: Animações Modernas e Micro-interações de UI

- **Tipo da Task:** FEATURE

## 1. Fluxo de Navegação (`RoutesList`)
- **Rotas / Entradas afetadas (`lib/core/routes/routes.dart`):**
  - `RoutesList.MainShellScreen` (já em `animatedRoutes`)
  - `RoutesList.ComparisonResultScreen` (adicionar em `animatedRoutes`)
  - `RoutesList.SettingsScreen` (adicionar em `animatedRoutes`)
- **Saídas / Ações:**
  - `MainShellScreen` alterna entre `CalculatorScreen` (aba 0) e `TableCounterScreen` (aba 1) via `BottomNavigationBar`.
  - `CalculatorScreen` navega para `ComparisonResultScreen` (ao calcular) e `SettingsScreen` (ao tocar no menu da `AppBar`), retornando via `Navigator.of(context).pop()` com animação reversa automática do `PageRouteBuilder`.

---

## 2. Arquitetura, Hierarquia de Componentes e Especificação de Motion

### Regra Transversal de Acessibilidade (`Reduce Motion`)
Toda animação especificada abaixo deve consultar `MediaQuery.disableAnimationsOf(context)` no método `build` (ou antes de disparar/configurar o `AnimationController`):
- Quando `disableAnimations == true`:
  - **Duração:** `Duration.zero`
  - **Transições de rota:** `PageRouteBuilder` retorna `child` diretamente sem `SlideTransition` ou `FadeTransition` (ou `transitionDuration: Duration.zero`, `reverseTransitionDuration: Duration.zero`).
  - **Animações implícitas (`AnimatedContainer`, `AnimatedScale`, `AnimatedSize`, `AnimatedOpacity`, `AnimatedSlide`, `AnimatedSwitcher`, `TweenAnimationBuilder`):** recebem `duration: Duration.zero` (e `reverseDuration: Duration.zero` quando aplicável).
  - **Entrada escalonada (`AnimationController`):** inicia/define `value = 1.0` imediatamente, sem deslocamento visual.

---

### Área 1 — Transição entre Abas Principais (`MainShellScreen`)
- **Arquivo:** `lib/features/shell/presentation/ui/screens/main_shell_screen.dart`
- **Objetivo:** Substituir o corte seco do `IndexedStack` por transição suave mantendo **100% do estado** dos BLoCs (`CalculatorBloc`, `TableCounterBloc`), `TextEditingController`s e posição de scroll das listas.
- **Estratégia de Preservação de Estado:**
  - Substituir `IndexedStack` por um `Stack` contendo todas as abas montadas permanentemente, encapsuladas no widget privado `_AnimatedShellTab`.
  - Cada `_AnimatedShellTab` envolve seu `child` com:
    - `IgnorePointer(ignoring: !isSelected)` — impede interação na aba oculta.
    - `ExcludeSemantics(excluding: !isSelected)` — impede leitura por acessibilidade na aba oculta.
    - `AnimatedOpacity` (`opacity: isSelected ? 1.0 : 0.0`)
    - `AnimatedSlide` (`offset: isSelected ? Offset.zero : const Offset(0, 0.015)`)
- **Parâmetros de Animação:**
  - **Duração:** `200ms` (`Duration.zero` se `disableAnimations`)
  - **Curva:** `Curves.easeOutCubic`
  - **Offset inativo:** `Offset(0, 0.015)` (deslocamento vertical sutil de ~1.5% da altura)

---

### Área 2 — Transição de Categorias SDUI e Cards (`CalculatorScreen` e Cards)
- **Arquivos:**
  - `lib/features/calculator/presentation/ui/screens/calculator_screen.dart`
  - `lib/features/calculator/presentation/ui/widgets/category_tab_bar_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/beverage_package_card_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/custom_package_card_widget.dart`
- **2.1 Troca de Categoria SDUI (`CalculatorScreen`):**
  - Envolver `_CategoryBodyContent` com `AnimatedSwitcher` keyed por `ValueKey<String>(viewData.selectedCategoryId)` (ou aplicar `AnimatedSwitcher` internamente ao conteúdo da lista quando `!isSelectedCategoryLoading && selectedCategoryError == null`).
  - **Duração:** `220ms` (`reverseDuration: 160ms`; `Duration.zero` se `disableAnimations`)
  - **Curvas:** `switchInCurve: Curves.easeOutCubic`, `switchOutCurve: Curves.easeIn`
  - **`transitionBuilder`:** combinação de `FadeTransition` + `SlideTransition` sutil (`Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero)`).
  - **Refatoração estrutural:** substituir o método `_buildCustomCards` em `_CategoryBodyContent` por widget privado dedicado `_CustomPackageSlotsSection` (aderência à regra de evitar métodos `_build...`).
- **2.2 Indicador da Barra de Categorias (`CategoryTabBarWidget`):**
  - Manter `AnimatedContainer` na barra indicadora inferior (`height: 3`, `width: isSelected ? 40 : 0`), adicionando `curve: Curves.easeOutCubic`, `duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 200)`.
- **2.3 Destaque ao Preencher Cards (`BeveragePackageCardWidget` e `CustomPackageCardWidget`):**
  - `BeveragePackageCardWidget`: manter `AnimatedContainer` com `duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 180)` e `curve: Curves.easeOutCubic`.
  - `CustomPackageCardWidget`: migrar o `Container` raiz para `AnimatedContainer` com os mesmos parâmetros (`180ms`, `Curves.easeOutCubic`, `Duration.zero` se `disableAnimations`), animando suavemente `color` (`activeCardTint`) e `border` (`AppColors.primary`, `width: 1.5`) quando `isValidForCalculation` muda.
- **2.4 Adição/Remoção de Slots Customizados (`_CustomPackageSlotsSection`):**
  - Envolver cada `CustomPackageCardWidget` em um widget privado `_AnimatedSlotEntry` utilizando `AnimatedSize` (`duration: 200ms`, `curve: Curves.easeOutCubic`, `alignment: Alignment.topCenter`) ou `TweenAnimationBuilder<double>` de entrada (`0.0 -> 1.0`, `200ms`, `Curves.easeOutCubic`) com `FadeTransition`/`Opacity` + leve `Transform.translate` (`8px -> 0px`), garantindo que a inserção de novos slots pelo botão `+ Adicionar embalagem` seja fluida e determinística para `pumpAndSettle()`.

---

### Área 3 — Transição de Rotas (`lib/core/routes/routes.dart`)
- **Arquivo:** `lib/core/routes/routes.dart`
- **Rotas em `animatedRoutes`:**
  - `RoutesList.MainShellScreen.routeName`
  - `RoutesList.ComparisonResultScreen.routeName`
  - `RoutesList.SettingsScreen.routeName`
- **Especificação de `_buildAnimatedPageRoute`:**
  - Usar `PageRouteBuilder` com `transitionDuration` e `reverseTransitionDuration` definidos dinamicamente no `transitionsBuilder` / `transitionDuration` respeitando `MediaQuery.disableAnimationsOf(context)`:
  - **Duração entrada:** `280ms` (`Duration.zero` se `disableAnimations`)
  - **Duração saída (pop):** `220ms` (`Duration.zero` se `disableAnimations`)
  - **Curva entrada:** `Curves.easeOutCubic`
  - **Curva saída:** `Curves.easeInCubic` (via `CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)`)
  - **Composição (`Slide + Fade`):**
    - `FadeTransition`: `Tween<double>(begin: 0.0, end: 1.0)`
    - `SlideTransition`: `Tween<Offset>(begin: const Offset(0.06, 0.0), end: Offset.zero)` (deslizamento horizontal sutil de 6% da largura da tela, evitando sensação pesada).
  - Quando `MediaQuery.disableAnimationsOf(context)` for `true`: retornar `child` diretamente sem `FadeTransition`/`SlideTransition`.

---

### Área 4 — Entrada Escalonada e Captura PNG (`ComparisonResultScreen`)
- **Arquivo:** `lib/features/calculator/presentation/ui/screens/comparison_result_screen.dart`
- **Objetivo:** Entrada escalonada (`staggered`) do `BestOptionHighlightCardWidget` e dos `RankedOptionTileWidget` mantendo a integridade do `RepaintBoundary` (`_repaintBoundaryKey`) para captura PNG.
- **Hierarquia e Widgets Privados:**
  - Extrair o item animado para um widget privado `_StaggeredRankingItem` (recebendo `animation`, `index`, `totalItems` e `child`), evitando métodos `_build...`.
  - `_ComparisonResultScreenState` usa `SingleTickerProviderStateMixin` com um único `AnimationController` (`_entranceController`) disparado em `initState` via `forward()`.
- **Parâmetros de Animação:**
  - **Duração total máxima:** `380ms` (`Duration.zero` se `disableAnimations` — verificado em `didChangeDependencies` antes do primeiro frame; se `disableAnimations`, `_entranceController.value = 1.0`).
  - **Intervalo do Vencedor (`BestOptionHighlightCardWidget`, index 0):** `Interval(0.0, 0.60, curve: Curves.easeOutCubic)`.
  - **Intervalo dos Itens do Ranking (`RankedOptionTileWidget`, index >= 1):** passo incremental de `0.08` por item com teto máximo de início em `0.45` (ex.: `begin = (index * 0.08).clamp(0.0, 0.45)`, `end = (begin + 0.55).clamp(0.0, 1.0)`), curva `Curves.easeOutCubic`. Isso garante que mesmo listas grandes finalizem dentro de `380ms`.
  - **Transformação por item:**
    - `FadeTransition`: `0.0 -> 1.0`
    - `SlideTransition`: `Offset(0.0, 0.05) -> Offset.zero`
- **Preservação do `RepaintBoundary` (`_repaintBoundaryKey`):**
  - Todos os `_StaggeredRankingItem` permanecem filhos internos do `RepaintBoundary`.
  - Ao final dos `380ms` (e após `tester.pumpAndSettle()`), todos os itens estão com `opacity == 1.0` e `Offset.zero`.
  - **Garantia em `_shareAsImage()`:** antes de invocar `captureFn(_repaintBoundaryKey)`, se `_entranceController.isAnimating`, forçar `_entranceController.value = 1.0` e aguardar `WidgetsBinding.instance.endOfFrame` para garantir que nenhuma captura ocorra com transparência residual caso o usuário toque no botão imediatamente ao abrir a tela.

---

### Área 5 — Micro-interações no Contador de Mesa (`TableCounterScreen`)
- **5.1 Anel de Progresso e Número Central (`CircularDrinkCounterWidget`):**
  - **Arquivo:** `lib/features/table_counter/presentation/ui/widgets/circular_drink_counter_widget.dart`
  - **Anel (`CircularProgressIndicator`):**
    - Envolver com `TweenAnimationBuilder<double>(tween: Tween<double>(end: progress), ...)`.
    - **Duração:** `260ms` (`Duration.zero` se `disableAnimations`)
    - **Curva:** `Curves.easeOutCubic`
  - **Número Central (`count`):**
    - Envolver o `Text(count.toString(), ...)` com `AnimatedSwitcher` keyed por `ValueKey<int>(count)`.
    - **Duração:** `160ms` (`Duration.zero` se `disableAnimations`)
    - **Curvas:** `switchInCurve: Curves.easeOutCubic`, `switchOutCurve: Curves.easeIn`
    - **`transitionBuilder`:** `FadeTransition` + `ScaleTransition` sutil (`Tween<double>(begin: 0.86, end: 1.0)`).
- **5.2 Banner de Dica Zero (`TableSummaryCardWidget`):**
  - **Arquivo:** `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`
  - Envolver a seção condicional (`if (table.count == 0)`) com `AnimatedSize` (`duration: 220ms`, `curve: Curves.easeInOut`, `alignment: Alignment.topCenter`) contendo `AnimatedSwitcher` (`duration: 180ms`, `switchInCurve: Curves.easeOutCubic`, `switchOutCurve: Curves.easeIn`) alternando entre `const SizedBox.shrink(key: ValueKey('empty_hint'))` e um widget privado `_ZeroCountHintSection(key: ValueKey('zero_hint'))` (que inclui `SizedBox(height: 12)` + `_ZeroCountHintBanner`).
  - Quando `disableAnimations == true`: ambas as durações recebem `Duration.zero`.
- **5.3 Feedback Tátil de Escala (`AppCircularCounterButton`):**
  - **Arquivo:** `lib/core/ui/widgets/app_circular_counter_button.dart`
  - Converter `AppCircularCounterButton` para `StatefulWidget` mantendo a API pública idêntica (`label`, `variant`, `onPressed`, `size`).
  - Controlar estado `_isPressed` via `Listener` (`onPointerDown` / `onPointerUp` / `onPointerCancel`) ou callbacks de `GestureDetector`/`InkWell` sem interceptar o `onPressed` do `ElevatedButton`. (Uso de `Listener` com `onPointerDown` -> `_setPressed(true)` e `onPointerUp`/`onPointerCancel` -> `_setPressed(false)` quando `widget.onPressed != null` preserva 100% do comportamento de acessibilidade e `tester.tap()` do `ElevatedButton`).
  - Envolver o `SizedBox(width: size, height: size, ...)` com `AnimatedScale`:
    - **Escala:** `1.0` (repouso) -> `0.92` (pressionado)
    - **Duração:** `120ms` (`Duration.zero` se `disableAnimations`)
    - **Curva:** `Curves.easeOutCubic`
  - Preservar `HapticFeedback.lightImpact()`, área de toque (`size = 72 >= 64px`) e estado desabilitado (`onPressed == null` não altera escala).

---

### Reuso vs. Novos Componentes
- **Reutilizar do projeto:**
  - `AppColors`, `AppStyles`, `TextColors`, `BackgroundExtensionColors`, `DrinksThemeColors`
  - `BeveragePackageCardWidget`, `CustomPackageCardWidget`, `CategoryTabBarWidget`
  - `BestOptionHighlightCardWidget`, `RankedOptionTileWidget`
  - `CircularDrinkCounterWidget`, `TableSummaryCardWidget`, `AppCircularCounterButton`
- **Criar novos widgets privados (nas respectivas telas/widgets, sem métodos `_build...`):**
  - `_AnimatedShellTab` em `main_shell_screen.dart`
  - `_CustomPackageSlotsSection` e `_AnimatedSlotEntry` em `calculator_screen.dart`
  - `_StaggeredRankingItem` em `comparison_result_screen.dart`
  - `_ZeroCountHintSection` em `table_summary_card_widget.dart`

---

## 3. Estados da Tela (Obrigatórios)
- **Loading:** Mantidos inalterados (`CircularProgressIndicator(color: AppColors.primary)` em `CalculatorScreen` e `_CategoryBodyContent`, e `isLoading` no `AppPrimaryButton` em `ComparisonResultScreen`).
- **Empty:** Mantidos inalterados (`empty_category_packages` em `CalculatorScreen`, `fill_at_least_one_item` em `ComparisonResultScreen`, `_ZeroCountHintBanner` animado em `TableSummaryCardWidget`).
- **Error:** Mantidos inalterados (`AppAsyncErrorWidget` com retry em `CalculatorScreen` e `SnackBarUtils` para avisos/erros).
- **Success:** Layouts principais preservados com as transições e micro-interações descritas na Seção 2.

---

## 4. Tokens Visuais e i18n
- **Cores / Extensões:** Mantidos `Theme.of(context).extension<TextColors>()`, `BackgroundExtensionColors`, `DrinksThemeColors` e `AppColors` com suporte completo a `MonLight` e `MonDark`.
- **Tipografia:** Mantido `AppStyles` (`OpenSans`) sem alterações de escala ou peso.
- **Espaçamento e Bordas:** Mantidos grid 4pt/8pt (`8`, `10`, `12`, `16`, `22`, `28`) e `BorderRadius.circular(12)` / `14` / `16`.
- **Chaves de Tradução (`assets/lang/`):** Nenhuma chave nova necessária (fora de escopo conforme PRD).

---

## 5. Micro-interações e Responsividade
- **Feedbacks:** `HapticFeedback.lightImpact()` preservado no `AppCircularCounterButton`; feedback visual imediato de escala (`0.92` em `120ms`) e destaque de cards preenchidos (`180ms`).
- **Alvos de toque e adaptação:** Mantidos todos os alvos `>= 48x48px` (`AppCircularCounterButton` com `72x72px`, `CategoryTabBarWidget` com `minHeight: 48`), `SafeArea` preservado e todas as animações finitas (`120ms–380ms`) compatíveis com `tester.pumpAndSettle()` e `MediaQuery.disableAnimationsOf(context)`.

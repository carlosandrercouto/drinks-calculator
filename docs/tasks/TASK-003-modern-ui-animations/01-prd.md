# PRD — TASK-003: Animações Modernas e Micro-interações de UI

- **Tipo da Task:** FEATURE
- **Impacto Visual (BUGFIX):** N/A
- **Envolve API:** NÃO

## 1. Contexto Técnico do Repositório
- **Stack:** Flutter `3.41.6` (FVM), Clean Architecture (`lib/features/<feature>/{data,domain,presentation}`), `flutter_bloc` (`^9.1.1`), `dartz`, `get_it`, `Navigator` + `RoutesList`.
- **Módulos / Arquivos Relacionados:**
  - `lib/core/routes/routes.dart` (`animatedRoutes`, `_buildAnimatedPageRoute`, `getRoute`)
  - `lib/core/ui/widgets/app_circular_counter_button.dart` e `lib/core/ui/widgets/app_primary_button.dart`
  - `lib/features/shell/presentation/ui/screens/main_shell_screen.dart`
  - `lib/features/calculator/presentation/ui/screens/calculator_screen.dart`
  - `lib/features/calculator/presentation/ui/screens/comparison_result_screen.dart`
  - `lib/features/calculator/presentation/ui/widgets/category_tab_bar_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/beverage_package_card_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/custom_package_card_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/best_option_highlight_card_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/ranked_option_tile_widget.dart`
  - `lib/features/table_counter/presentation/ui/screens/table_counter_screen.dart`
  - `lib/features/table_counter/presentation/ui/widgets/circular_drink_counter_widget.dart`
  - `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`
  - Testes relacionados:
    - `test/features/shell/presentation/ui/main_shell_screen_test.dart`
    - `test/features/calculator/presentation/ui/calculator_ui_test.dart`
    - `test/features/table_counter/presentation/ui/table_counter_screen_test.dart`
    - `test/features/settings/presentation/ui/settings_and_style_guide_screen_test.dart`
    - `test/core/utils/core_ui_and_utils_test.dart`
- **Dependências / Integrações:** Nenhuma dependência externa nova. Uso exclusivo de APIs nativas do SDK Flutter (`AnimatedSwitcher`, `AnimatedSize`, `AnimatedContainer`, `AnimatedScale`, `TweenAnimationBuilder`, `FadeTransition`, `SlideTransition`, `PageRouteBuilder`).

## 2. Objetivo e Descrição
Elevar a qualidade percebida e a fluidez visual do `drinks_calculator`, eliminando transições secas e estáticas identificadas pelo stakeholder. O objetivo é aplicar padrões modernos de motion design nativos do Flutter em pontos de alto impacto na jornada do usuário:
1. Transição suave entre as abas principais (`BottomNavigationBar`) preservando o estado dos formulários.
2. Transição entre abas de categoria SDUI e entrada/destaque dos cards de embalagem na Calculadora.
3. Transição de navegação (`Slide + Fade`) para `ComparisonResultScreen` e `SettingsScreen`, somada à entrada escalonada (`staggered`) do card vencedor e dos itens do ranking.
4. Micro-interações no Contador de Mesa: anel de progresso animado, transição numérica ao incrementar/decrementar, recolhimento/expansão suave do banner de dica (`count == 0`) e feedback de escala tátil nos botões circulares de contagem.

## 3. Regras de Negócio
1. **Animações Nativas e Finitas:** Todas as animações devem utilizar exclusivamente widgets e classes nativas do Flutter, com durações finitas (faixa recomendada de `120ms` a `400ms`) e curvas suaves (ex.: `Curves.easeOutCubic`, `Curves.easeInOut`). É proibido o uso de animações infinitas (`repeat()`).
2. **Acessibilidade (`Reduce Motion`):** Toda animação implementada ou ajustada deve consultar `MediaQuery.disableAnimationsOf(context)`. Quando `true`, a duração deve ser `Duration.zero` (ou a transição deve ir diretamente ao estado final sem deslocamento).
3. **Compatibilidade com Testes (`pumpAndSettle`):** Todas as animações devem assentar completamente em tempo determinístico para que `tester.pumpAndSettle()` nos testes de widget conclua sem timeouts.
4. **Preservação de Estado na `BottomNavigationBar` (`MainShellScreen`):** A troca entre as abas `Calculadora` e `Contador de Mesa` deve exibir transição visual suave (ex.: fade/cross-fade ou slide sutil) mantendo o estado dos BLoCs, textos digitados e posição de scroll intactos.
5. **Transição de Categorias e Cards (`CalculatorScreen`):**
   - Ao selecionar uma categoria no `CategoryTabBarWidget`, o corpo da lista (`_CategoryBodyContent`) deve transicionar suavemente entre categorias (ex.: `AnimatedSwitcher` com fade + leve deslocamento, keyed por `selectedCategoryId`).
   - Os cards `BeveragePackageCardWidget` e `CustomPackageCardWidget` devem manter destaque visual animado ao serem preenchidos (`AnimatedContainer`) e transição suave na adição/remoção de slots customizados.
6. **Transição de Rotas (`lib/core/routes/routes.dart`):** As rotas `ComparisonResultScreen` e `SettingsScreen` (além de `MainShellScreen` já presente em `animatedRoutes`) devem utilizar transição moderna de `Slide + Fade` configurada no roteador central, respeitando `MediaQuery.disableAnimationsOf(context)`.
7. **Entrada Escalonada e Captura PNG (`ComparisonResultScreen`):**
   - O card vencedor (`BestOptionHighlightCardWidget`) e os itens subsequentes (`RankedOptionTileWidget`) devem entrar de forma escalonada (`staggered`) com fade + slide/scale sutil ao abrir a tela.
   - Ao final da animação, todos os elementos dentro de `_repaintBoundaryKey` (`RepaintBoundary`) devem estar em opacidade `1.0` e posição final, garantindo que o compartilhamento em imagem PNG (`_shareAsImage`) funcione sem cortes ou transparências residuais.
8. **Micro-interações no Contador de Mesa (`TableCounterScreen`):**
   - `CircularDrinkCounterWidget`: o anel `CircularProgressIndicator` deve animar suavemente a variação de `progress` via `TweenAnimationBuilder<double>`, e o número central (`count`) deve transicionar via `AnimatedSwitcher` (fade + scale/slide sutil) a cada incremento/decremento.
   - `TableSummaryCardWidget`: a exibição e ocultação do `_ZeroCountHintBanner` (`count == 0` vs `count > 0`) deve usar `AnimatedSize` + `AnimatedSwitcher`.
   - `AppCircularCounterButton`: aplicar feedback visual tátil de escala (`AnimatedScale`) durante o pressionamento, preservando `HapticFeedback.lightImpact()`, a área de toque (`>= 64px`) e o estado desabilitado (`count == 0` no `-1`).

## 4. Fora de Escopo (Não fazer nesta task)
- Adição de dependências externas de animação ao `pubspec.yaml` (ex.: `lottie`, `rive`, `animations`, `flutter_animate`).
- Animações infinitas/contínuas (shimmer infinito, pulso contínuo, rotação em loop) que possam drenar bateria ou travar `pumpAndSettle()`.
- Alterações em regras de cálculo, contratos SDUI, camada `data/` ou `domain/`, persistência local ou chaves de tradução (`assets/lang/`).
- Criação de novas telas ou redesign estrutural dos componentes do Style Guide.

## 5. Critérios de Aceite (Testáveis)
- [ ] **CA-01 (Transição entre Abas Principais):** Dado o `MainShellScreen` na aba Calculadora com dados preenchidos, quando o usuário toca na aba Contador de Mesa e depois retorna para a Calculadora, então ocorre transição visual suave e os dados digitados na Calculadora permanecem preservados.
- [ ] **CA-02 (Transição entre Categorias SDUI):** Dado o `CalculatorScreen` carregado, quando o usuário seleciona outra categoria no `CategoryTabBarWidget`, então o conteúdo transiciona suavemente para a nova categoria e renderiza seus cards de embalagem sem erros.
- [ ] **CA-03 (Transição de Rotas):** Dado o usuário na `CalculatorScreen`, quando navega para `ComparisonResultScreen` ou `SettingsScreen`, então a rota utiliza `PageRouteBuilder` com animação `Slide + Fade` e retorna corretamente via `Navigator.pop()`.
- [ ] **CA-04 (Ranking Escalonado e Share PNG):** Dado um ranking com vencedor e múltiplos itens na `ComparisonResultScreen`, quando a tela é aberta e `pumpAndSettle()` conclui, então o `BestOptionHighlightCardWidget` e os `RankedOptionTileWidget` estão visíveis com opacidade `1.0` e o botão "Compartilhar resultado" captura os bytes PNG via `RepaintBoundary` normalmente.
- [ ] **CA-05 (Contador Circular e Banner Zero):** Dado o `TableCounterScreen` com `count == 0`, quando o usuário toca em `+1`, então o anel de progresso anima até o novo valor, o número `1` substitui `0` com transição e o `_ZeroCountHintBanner` desaparece suavemente; ao tocar em `-1`, o banner reaparece suavemente.
- [ ] **CA-06 (Feedback Tátil no Botão Circular):** Dado o `AppCircularCounterButton` habilitado, quando pressionado e solto, então executa micro-interação de escala sem impedir o disparo de `onPressed`.
- [ ] **CA-07 (Acessibilidade — Reduce Motion):** Dado `MediaQueryData(disableAnimations: true)`, quando as transições de rota, abas, ranking e contador são acionadas, então todas completam instantaneamente (`Duration.zero`) sem falhas ou exceções.
- [ ] **CA-08 (Suíte de Testes e Análise Estática):** Dado o código final implementado, quando executados `fvm flutter analyze` e `fvm flutter test`, então a análise estática passa sem novos alertas e todos os testes existentes e novos passam com `pumpAndSettle()`.

## 6. Histórico de Revisões
| Data | Origem | Alteração |
| :--- | :--- | :--- |
| 2026-12-05 | Inicial | Criação do PRD após inspeção técnica do fluxo visual atual |

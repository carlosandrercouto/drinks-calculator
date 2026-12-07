# UX/UI Spec — Style Guide Completo no Figma (`TASK-005-figma-style-guide`)

## 1. Referência Figma (Modo CRIAÇÃO via `figma-bridge`)

- **Arquivo Figma:** `Untitled` (`fileKey: unsaved-mxcgdw99-ahmu0wee`)
- **Página Criada:** `🎨 Style Guide` (`pageId: 3:2`) — página dedicada preservando integralmente a `Page 1` (`0:1`).
- **Organização:** 5 frames principais de `1440px` de largura com **Auto Layout** vertical, espaçados a `64px`, construídos sobre grid 4pt/8pt com tipografia `Open Sans`.

### Mapa de Seções e `node-id`s

| # | Seção / Frame | `node-id` | Conteúdo Coberto |
|---|---|---|---|
| 01 | `01 — Cover & Overview` | `3:3` | Capa Navy (`#0A192F`), badge `v1.0.0+1 • Flutter Material 3 • Design System`, resumo comparativo `Light Theme (MonLight)` (`3:9`) vs `Dark Theme (MonDark)` (`3:10`). |
| 02 | `02 — Color Palette` | `3:15` | Swatches com nome de token e HEX real para **Brand & Identity** (`3:19`), **Semantic & Status** (`3:21`), **Light Theme — MonLight** (`3:23`), **Dark Theme — MonDark** (`3:25`) e **Gradients (`AppGradients`)** (`3:27`). |
| 03 | `03 — Typography (AppStyles)` | `3:112` | Escala tipográfica real de `AppStyles` (`OpenSans`, pesos `400` a `800`, tamanhos `10px` a `32px`), com 12 amostras (`extraBold32` a `regular10`), especificações de peso/line-height e previews contextuais do app. |
| 04 | `04 — Spacing, Radii & Elevation` | `3:164` | Escala de espaçamento 4pt/8pt (`4`, `8`, `12`, `16`, `24`, `32`, `48px` em `3:168`), raios de borda reais (`10px`, `12px`, `14px`, `16px`, `24px`, `999px` em `3:169`) e diretrizes de elevação (`0` em Cards/AppBar, `2` em botões circulares, `8` na `BottomNavigationBar`). |
| 05 | `05 — Core Components (Light & Dark)` | `3:208` | Painéis lado a lado **Light Theme (`MonLight`, `3:212`)** e **Dark Theme (`MonDark`, `3:213`)** com `AppPrimaryButton` (Default, Loading, Disabled), `AppSecondaryButton`, `AppGhostButton`, `AppCircularCounterButton` (`-1` / `+1`), `AppCurrencyTextField`, `AppQuantityStepper`, `ChoiceChip` (`0%`, `10%`, `12%`, `15%`), `AppStatusBadge` (`Mais barato`, `+13,33%`, `+38,09%`), `TableSummaryCardWidget`, `BestOptionHighlightCardWidget`, `SnackBarUtils` e `_ZeroBillHintBanner`. |

---

## 2. Fonte de Verdade Auditada no Código Flutter

Todos os valores aplicados no Figma foram extraídos diretamente do repositório (nenhuma cor ou fonte inventada):

- **Cores & Extensões:**
  - `lib/core/ui/constants/app_colors.dart` (`AppColors`)
  - `lib/core/ui/constants/app_themes.dart` (`MonLight` e `MonDark`)
  - `lib/core/ui/constants/app_gradients.dart` (`AppGradients`)
  - `lib/core/ui/constants/extension_colors_text.dart` (`TextColors`)
  - `lib/core/ui/constants/extension_colors_background.dart` (`BackgroundExtensionColors`)
  - `lib/core/ui/constants/extension_colors_drinks.dart` (`DrinksThemeColors`)
- **Tipografia:**
  - `lib/core/ui/constants/app_styles.dart` (`AppStyles` — família `OpenSans`, `pubspec.yaml` `v1.0.0+1`)
- **Componentes & Telas de Referência:**
  - `lib/core/ui/widgets/app_primary_button.dart`
  - `lib/core/ui/widgets/app_secondary_button.dart`
  - `lib/core/ui/widgets/app_ghost_button.dart`
  - `lib/core/ui/widgets/app_circular_counter_button.dart`
  - `lib/core/ui/widgets/app_currency_text_field.dart`
  - `lib/core/ui/widgets/app_quantity_stepper.dart`
  - `lib/core/ui/widgets/app_status_badge.dart`
  - `lib/core/utils/snackbar_utils.dart`
  - `lib/features/settings/presentation/ui/screens/style_guide_screen.dart`
  - `lib/features/table_counter/presentation/ui/screens/table_counter_screen.dart`
  - `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`
  - `lib/features/table_counter/presentation/ui/widgets/people_counter_card_widget.dart`
  - `lib/features/calculator/presentation/ui/widgets/best_option_highlight_card_widget.dart`

---

## 3. Resultado da Auto-Validação Visual

Foram capturados screenshots via `get_screenshot` de todas as 5 seções (`3:3`, `3:15`, `3:112`, `3:164`, `3:208`) e inspecionados visualmente:

- **Achados identificados na 1ª passada e corrigidos:**
  1. Em `04 — Spacing, Radii & Elevation` (`3:164`), o texto da linha `24px` (`3:190`) encostava na borda direita e o caractere `↔` em `4px` (`3:182`) renderizava como emoji; ambos foram ajustados para texto limpo com margem confortável.
  2. Em `05 — Core Components` (`3:208`), os valores monetários dentro de `TableSummaryCard Light` (`3:225`) e `TableSummaryCard Dark` (`3:283`) foram separados em camada de texto dedicada alinhada à direita (`3:330` e `3:331`), garantindo alinhamento preciso de ponta a ponta.
  3. Em `03 — Typography` (`3:112`), como o estilo `Open Sans Medium` não está instalado no ambiente Figma Desktop, o preview de `AppStyles.medium12()` (`3:163`) utiliza `Open Sans SemiBold` com especificação explícita `500 Medium` na coluna de specs.
- **Revalidação final (2ª passada):**
  - Screenshots revalidados para `3:164` e `3:208`.
  - **Status:** APROVADO — alinhamento, contraste Light/Dark, legibilidade tipográfica e ausência de texto cortado ou sobreposto confirmados em todas as 5 seções.

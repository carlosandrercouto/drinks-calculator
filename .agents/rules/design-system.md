# Diretrizes de Design System (`flutter_template`)

Este documento complementa o Design System já configurado no projeto. **Os tokens e extensões existentes em `lib/core/ui/` têm prioridade absoluta** sobre valores genéricos.

## 1. Tokens e Arquivos do Projeto (Fonte de Verdade)
- **Cores (`lib/core/ui/constants/app_colors.dart`):**
  - Primárias/Secundárias: `AppColors.primary` (`#7C3AED`), `primaryLight` (`#9F67FF`), `primaryDark` (`#5B21B6`), `secondary` (`#6366F1`), `accent` (`#22D3EE`).
  - Neutras Claro/Escuro: `backgroundLight` (`#F8FAFC`), `backgroundDark` (`#0F172A`), `surfaceLight` (`#FFFFFF`), `surfaceDark` (`#1E293B`), `cardLight` (`#FFFFFF`), `cardDark` (`#1E293B`).
  - Semânticas: `AppColors.success` (`#22C55E`), `warning` (`#F59E0B`), `error` (`#EF4444`), `info` (`#3B82F6`).
- **Temas e Extensões (`lib/core/ui/constants/app_themes.dart`):**
  - `appThemeData[AppThemeType.MonLight]` e `appThemeData[AppThemeType.MonDark]` (Material 3 `useMaterial3: true`), gerenciados via `ThemeProvider`.
  - Use `Theme.of(context).extension<TextColors>()` (`withLink`, `general`, `secondary`, `blackedOut`) e `Theme.of(context).extension<BackgroundExtensionColors>()` (`background`, `onBackground`, `surface`, `onSurface`) em vez de cores hardcoded.
- **Tipografia (`lib/core/ui/constants/app_styles.dart`):**
  - Família **`OpenSans`** (pesos `300` Light a `800` ExtraBold), consumida via métodos estáticos de `AppStyles` (ex.: `AppStyles.bold17()`, `AppStyles.semiBold14()`, `AppStyles.regular14()`).
- **Gradientes (`lib/core/ui/constants/app_gradients.dart`):** consuma `AppGradients` quando houver superfícies com gradiente.
- **Internacionalização (`lib/core/localization/`):** toda string visível ao usuário deve usar `context.translate('chave')` com chaves em `assets/lang/`.

## 2. Filosofia Visual e Coesão
- **Linguagem visual:** Material Design 3 limpo com clareza e hierarquia financeira (referências: Nubank, Mobills, Uber), suportando temas Light, Dark e System.
- **Regra de coesão:** mantenha superfícies sólidas limpas (`CardThemeData`, `surfaceLight`/`surfaceDark`) para leitura densa e reserve translucidez/blur sutil apenas para overlays, modais e elementos flutuantes quando aplicável.

## 3. Tokens de Espaçamento e Bordas
- **Grid de Espaçamento:** Base 4pt/8pt (`4`, `8`, `12`, `16`, `24`, `32`, `48`).
- **Raios de Borda (Border Radius):**
  - Inputs, Cards e Botões padrão (já configurados em `app_themes.dart`): **`12px`** (`BorderRadius.circular(12)`).
  - Bottom Sheets / Modais: `24px` (topo).
  - Pills / Chips / Botões de destaque: `999px` (full rounded).
- **Tipografia:** Hierarquia em 4 níveis (`AppStyles` Display/Title, Section Header, Body, Caption/Label), evitando mais de 2 pesos distintos no mesmo bloco visual.

## 4. Padrões de Experiência (UX)
- **Feedback imediato:** toda ação do usuário precisa de resposta visual (loading no botão, `LoadUtils`, `SnackbarUtils` em `lib/core/utils/`).
- **Estados obrigatórios:** toda tela assíncrona deve cobrir **Loading**, **Empty**, **Error** (usando widget de erro com retry como `HomeErrorWidget`) e **Success**.
- **Alvos de toque:** mínimo de `48x48px` em mobile para qualquer elemento interativo.

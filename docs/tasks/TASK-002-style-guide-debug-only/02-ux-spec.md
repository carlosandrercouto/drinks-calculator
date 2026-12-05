# UX/UI Spec — TASK-002: Exibir botão "Visualizar Style Guide" apenas em modo debug

- **Tipo da Task:** FEATURE

## 1. Fluxo de Navegação (`RoutesList`)
- **Rota / Entrada:** `RoutesList.SettingsScreen` (`lib/core/routes/routes.dart`), acessada pelo menu `≡` no topo da Calculadora.
- **Saídas / Ações:**
  - **Modo debug (`true`):** toque no card **"Visualizar Style Guide"** navega via `Navigator.of(context).pushNamed(RoutesList.StyleGuideScreen.routeName)` para `RoutesList.StyleGuideScreen`.
  - **Modo produção/release (`false`):** o card **"Visualizar Style Guide"** não é renderizado; permanecem ativas apenas as ações existentes de Tema (`ThemeSelectorWidget`), Idioma (`LocaleSelector`) e cópia do e-mail do desenvolvedor (`_copyDeveloperEmail`).

## 2. Arquitetura da Tela e Hierarquia de Componentes
- **Header / AppBar:** `AppBar` com título `Text(context.translate('settings'), style: AppStyles.bold20().copyWith(color: textColors?.general))` (inalterado).
- **Corpo Principal:** `SafeArea` contendo `ListView(padding: const EdgeInsets.all(16))` com a seguinte ordem de blocos:
  1. `_SettingsSectionCard` — `ThemeSelectorWidget`
  2. `SizedBox(height: 16)`
  3. `_SettingsSectionCard` — Seção de Idioma (`context.translate('language_label')` + `LocaleSelector`)
  4. `SizedBox(height: 16)`
  5. **Bloco condicional (exibido apenas quando `isDebugMode` / `kDebugMode` for `true`):**
     - `_SettingsSectionCard` com `ListTile`:
       - `leading`: `Icon(Icons.palette_outlined, color: AppColors.primary)`
       - `title`: `Text(context.translate('view_style_guide'), style: AppStyles.semiBold16().copyWith(color: textColors?.general))`
       - `trailing`: `Icon(Icons.chevron_right_rounded, color: textColors?.secondary)`
       - `onTap`: navegação para `RoutesList.StyleGuideScreen.routeName`
     - `SizedBox(height: 16)` (vinculado ao mesmo `if` do card para evitar espaçamento duplicado entre Idioma e Sobre quando oculto)
  6. `_SettingsSectionCard` — Seção Sobre (`about_section`, `app_version_label`, `developer_contact_label`, `developer_email_label` com `InkWell` para cópia)
- **Rodapé / CTA Principal:** N/A.

### Reuso vs. Novos Componentes
- **Reutilizar do projeto:** `SettingsScreen`, `_SettingsSectionCard`, `_InfoRow` (`lib/features/settings/presentation/ui/screens/settings_screen.dart`), `ThemeSelectorWidget`, `LocaleSelector` (`lib/core/ui/widgets/`), `SnackBarUtils` (`lib/core/utils/snackbar_utils.dart`).
- **Criar novos:** Nenhum novo widget necessário. Apenas inclusão de parâmetro opcional booleano em `SettingsScreen` (com fallback para `kDebugMode`) e uso de collection `if (...) ...[...]` envolvendo o card do Style Guide e seu `SizedBox(height: 16)` adjacente.

## 3. Estados da Tela (Obrigatórios)
- **Loading:** N/A (o carregamento de versão via `PackageInfo.fromPlatform()` ou `versionLoader` é silencioso e parte do valor padrão `'1.0.0+1'`).
- **Empty:** N/A (a tela exibe seções fixas de configurações).
- **Error:** N/A (falhas no carregamento de versão mantêm o fallback `'1.0.0+1'` sem bloquear a tela).
- **Success:**
  - **Em debug (`true`):** exibe os 4 cards (Tema, Idioma, Visualizar Style Guide e Sobre) separados uniformemente por `SizedBox(height: 16)`.
  - **Em produção/release (`false`):** exibe os 3 cards (Tema, Idioma e Sobre) separados uniformemente por um único `SizedBox(height: 16)` entre cada seção, sem espaço em branco extra entre Idioma e Sobre.

## 4. Tokens Visuais e i18n (`flutter_template`)
- **Cores / Extensões (mantidos intactos):**
  - `Theme.of(context).extension<TextColors>()` (`general`, `secondary`)
  - `Theme.of(context).extension<BackgroundExtensionColors>()` (`onSurface`)
  - `Theme.of(context).cardTheme.color`, `Theme.of(context).dividerColor`, `AppColors.primary` (suporte integral a `MonLight` e `MonDark`).
- **Tipografia (mantida intacta):** `AppStyles.bold20()`, `AppStyles.bold18()`, `AppStyles.semiBold16()`, `AppStyles.semiBold14()`, `AppStyles.regular12()`.
- **Espaçamento e Bordas (mantidos intactos):** `padding: const EdgeInsets.all(16)`, `SizedBox(height: 16)` entre seções (sem duplicação em release), `BorderRadius.circular(14)` em `_SettingsSectionCard`, `BorderRadius.circular(8)` no `InkWell` de e-mail.
- **Chaves de Tradução (`assets/lang/`):** nenhuma chave nova necessária; manter intactas `settings`, `language_label`, `view_style_guide`, `about_section`, `app_version_label`, `developer_contact_label`, `developer_email_label` e `email_copied`.

## 5. Micro-interações e Responsividade
- **Feedbacks:** `SnackBarUtils.showSnackBarBlack` ao copiar o e-mail do desenvolvedor (inalterado).
- **Alvos de toque e adaptação:** `ListTile` do Style Guide (quando visível em debug) preserva altura mínima acessível (`>= 48px`); `SafeArea` + `ListView` garantem rolagem e espaçamento consistente em ambos os modos.

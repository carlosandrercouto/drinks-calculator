# PRD — TASK-002: Exibir botão "Visualizar Style Guide" apenas em modo debug

- **Tipo da Task:** FEATURE
- **Impacto Visual (BUGFIX):** N/A
- **Envolve API:** NÃO

## 1. Contexto Técnico do Repositório
- **Stack:** Flutter `3.41.6` (FVM), Clean Architecture (`lib/features/<feature>/{data,domain,presentation}`), `flutter_bloc`, `dartz` (`Either<Failure?, T>`), `get_it`, `Navigator` + `RoutesList`
- **Módulos / Arquivos Relacionados:**
  - `lib/features/settings/presentation/ui/screens/settings_screen.dart`
  - `lib/features/settings/presentation/ui/screens/style_guide_screen.dart`
  - `lib/core/routes/routes.dart`
  - `lib/core/routes/routes_list.dart`
  - `test/features/settings/presentation/ui/settings_and_style_guide_screen_test.dart`
- **Dependências / Integrações:** `package:flutter/foundation.dart` (`kDebugMode`), `AppLocalizations` (`view_style_guide` em `assets/lang/`)

## 2. Objetivo e Descrição
Restringir a exibição do card/botão **"Visualizar Style Guide"** na tela de Ajustes (`SettingsScreen`) para que ele seja renderizado apenas quando o aplicativo estiver rodando em modo debug (`kDebugMode == true`). Em builds de produção/release (`kDebugMode == false`), o botão e seu espaçamento adjacente não devem ser exibidos ao usuário final.

## 3. Regras de Negócio
1. **Exibição em modo debug:** Quando `kDebugMode` for `true`, o `_SettingsSectionCard` contendo o `ListTile` de navegação para `RoutesList.StyleGuideScreen` (`view_style_guide`) deve ser exibido normalmente na `SettingsScreen`, mantendo seu comportamento atual de navegação.
2. **Ocultação em produção/release:** Quando `kDebugMode` for `false` (build de release/produção), o card/botão **"Visualizar Style Guide"** e o `SizedBox(height: 16)` associado a ele não devem ser renderizados na árvore de widgets da `SettingsScreen` (sem deixar espaço em branco extra entre a seção de Idioma e a seção Sobre).
3. **Testabilidade:** `SettingsScreen` deve aceitar um parâmetro opcional booleano (ex: `isDebugMode` ou `showStyleGuide`, com fallback para `kDebugMode`) para permitir que testes de widget validem tanto o cenário de debug (`true`) quanto o cenário de produção/release (`false`).
4. **Integridade dos demais itens:** As seções de Tema (`ThemeSelectorWidget`), Idioma (`LocaleSelector`) e Sobre (versão do app, contato do desenvolvedor e cópia de e-mail) devem continuar funcionando sem alterações em ambos os modos.

## 4. Fora de Escopo (Não fazer nesta task)
- Remover a rota `RoutesList.StyleGuideScreen` ou a tela `StyleGuideScreen` do código.
- Alterar variáveis de `.env` ou `EnvironmentHelper` para controlar a exibição do Style Guide.
- Criar novos testes de integração ou alterar outras telas fora da feature `settings`.

## 5. Critérios de Aceite (Testáveis)
- [ ] **CA-01 (Exibição em modo debug):** Dado que `SettingsScreen` está sendo executada em modo debug (`kDebugMode == true` ou override `true`), quando a tela é renderizada, então o botão/card **"Visualizar Style Guide"** (`view_style_guide`) é exibido e, ao ser tocado, navega para `StyleGuideScreen`.
- [ ] **CA-02 (Ocultação em modo release/produção):** Dado que `SettingsScreen` está sendo executada em modo produção/release (override `false`, simulando `kDebugMode == false`), quando a tela é renderizada, então o botão/card **"Visualizar Style Guide"** (`view_style_guide`) e o ícone `Icons.palette_outlined` não estão presentes na árvore de widgets, sem deixar espaçamento duplicado entre Idioma e Sobre.
- [ ] **CA-03 (Não regressão em `SettingsScreen`):** Dado que o botão do Style Guide está oculto ou visível, quando o usuário interage com `SettingsScreen`, então as seções de Tema, Idioma, versão do app e cópia do e-mail do desenvolvedor continuam visíveis e funcionais conforme comportamento atual.

## 6. Histórico de Revisões
| Data | Origem | Alteração |
| :--- | :--- | :--- |
| 2026-12-05 | Inicial | Criação do PRD a partir da demanda do stakeholder e inspeção da feature `settings` |

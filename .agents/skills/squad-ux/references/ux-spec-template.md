# UX/UI Spec — <TASK-ID>: <Título>

- **Tipo da Task:** <FEATURE | BUGFIX>
- **Modo Figma:** <LEITURA | CRIAÇÃO | N/A>

<!-- Seção condicional: manter quando Modo Figma for LEITURA ou CRIAÇÃO -->
## Referência Figma
- **Link / File Key:** `<URL do Figma ou fileKey>`
- **Página / Seção:** `<nome da página/seção inspecionada ou criada para a TASK-ID>`
- **Node IDs por Tela / Estado:**
  - `<Tela Principal (Success)>`: `<node-id>`
  - `<Modal / Fluxo Secundário>`: `<node-id>`
- **Assets / Ícones:** <listar o que reutilizar do projeto vs. o que exportar via `download_figma_images`>
- **Estados Ausentes no Figma (cobertos nesta spec):** <ex: Loading, Empty e Error especificados abaixo conforme design-system.md>

<!-- Seção condicional: manter somente em BUGFIX com Impacto Visual SIM -->
## 0. Antes / Depois (BUGFIX)
- **Antes (com bug):** <descrição do comportamento visual atual>
- **Depois (esperado):** <descrição do comportamento visual correto>
- **Limite do ajuste:** <o que NÃO deve ser alterado na tela>

## 1. Fluxo de Navegação (`RoutesList`)
- **Rota / Entrada:** `<RoutesList.MinhaScreen>` (`lib/core/routes/routes.dart`)
- **Saídas / Ações:** <para onde navega ao concluir ou cancelar>

## 2. Arquitetura da Tela e Hierarquia de Componentes
- **Header / AppBar:** <título com `context.translate(...)`, ações>
- **Corpo Principal:** <estrutura de seções, cards, listas, formulários com `textCapitalization`, `keyboardType`, `textInputAction`>
- **Rodapé / CTA Principal:** <botão e ação>

### Reuso vs. Novos Componentes
- **Reutilizar do projeto:** `<Nome>` (`lib/core/ui/...` ou `lib/features/...`)
- **Criar novos:** `<NomeWidget>` — <responsabilidade>

## 3. Estados da Tela (Obrigatórios)
- **Loading:** <ex: `CircularProgressIndicator` / skeleton | N/A>
- **Empty:** <mensagem com `context.translate(...)` + ação | N/A>
- **Error:** <widget como `HomeErrorWidget` cobrindo `timeout`, `sessionExpired` e `genericError` com botão retry | N/A>
- **Success:** <layout principal preenchido e interativo | N/A>

## 4. Tokens Visuais e i18n (`flutter_template`)
- **Cores / Extensões:** `Theme.of(context).extension<TextColors>()`, `BackgroundExtensionColors`, `AppColors` (suportar `MonLight` e `MonDark`)
- **Tipografia:** `AppStyles.<peso><tamanho>()` (`OpenSans`)
- **Espaçamento e Bordas:** grid 4pt/8pt (`8`, `12`, `16`, `24`), `BorderRadius.circular(12)` para cards/inputs/botões
- **Chaves de Tradução (`assets/lang/`):** listar chaves novas para `pt_BR` e `en_US`

## 5. Micro-interações e Responsividade
- **Feedbacks:** `LoadUtils`, `SnackbarUtils`, estados de erro de `ErrorStateType`
- **Alvos de toque e adaptação:** mínimo `48x48px` e comportamento com `SafeArea` / teclado aberto

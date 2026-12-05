# UX/UI Spec — TASK-001-drinks-calculator-mvp: Calculadora de Bebidas (MVP)

- **Tipo da Task:** `NEW_PROJECT`

---

## 1. Fluxo de Navegação (`RoutesList` — `lib/core/routes/`)

- **Rota Inicial (`RoutesList.MainShellScreen`):**
  - Contém `Scaffold` principal com `IndexedStack` e `BottomNavigationBar` de **apenas 2 itens**:
    1. **Aba 0 — Calculadora (`CalculatorScreen`):** comparação de custo-benefício por categorias SDUI. Possui no topo direito o botão **`≡`** (`Icons.menu_rounded`), que navega para `RoutesList.SettingsScreen`.
    2. **Aba 1 — Contador de Mesa (`TableCounterScreen`):** contador consumido + racha conta com taxa de garçom.
- **Rotas Secundárias:**
  - **`RoutesList.ComparisonResultScreen`:** aberta via `Navigator.pushNamed` a partir do botão **Calcular** na `CalculatorScreen` (recebendo `ComparisonResultArgs`). Botão `←` na AppBar ou botão **Refazer Cálculo** executa `Navigator.pop(context)` mantendo todos os valores preenchidos na calculadora.
  - **`RoutesList.SettingsScreen`:** aberta pelo ícone **`≡`** no cabeçalho da `CalculatorScreen`. Permite alternar Tema (`System` / `MonLight` / `MonDark`), Idioma (`pt_BR` / `en_US`), consultar Versão do App, ver dados de contato do desenvolvedor (`Carlos André Couto` — `carlosandrecouto@live.com`) e acessar a vitrine do Design System (`RoutesList.StyleGuideScreen`).
  - **`RoutesList.StyleGuideScreen`:** tela de catálogo vivo exibindo todos os componentes reutilizáveis criados em `lib/core/ui/widgets/` nos temas Claro e Escuro.

```mermaid
flowchart LR
  Main["MainShellScreen (BottomNav: 2 abas)"] --> Calc["Aba 0: CalculatorScreen"]
  Main --> Counter["Aba 1: TableCounterScreen"]
  Calc -- "Calcular (>= 1 item válido)" --> Result["ComparisonResultScreen"]
  Result -- "Compartilhar Resultado" --> Share["PNG via RepaintBoundary + Share Nativo"]
  Result -- "Refazer Cálculo / Voltar" --> Calc
  Calc -- "Ícone ≡" --> Settings["SettingsScreen"]
  Settings -- "Ver Style Guide" --> StyleGuide["StyleGuideScreen"]
```

---

## 2. Arquitetura das Telas e Hierarquia de Componentes

### 2.1 `CalculatorScreen` (Aba 0)
- **Header:** título `context.translate('app_title')` (`AppStyles.bold20()`) + `IconButton` **`≡`** (`48x48px`, `tooltip: context.translate('settings')`) abrindo `RoutesList.SettingsScreen`.
- **Barra de Categorias SDUI (`CategoryTabBarWidget`):**
  - `SingleChildScrollView` horizontal (ou `TabBar` `isScrollable: true`) renderizando as categorias retornadas (`Cerveja`, `Refrigerante`, `Energético`, `Suco`).
  - Aba selecionada com texto em `AppColors.accentGreen` (`#10B981`) e indicador inferior de `3px` arredondado.
- **Corpo Principal (Lista Rolável por Categoria):**
  - `ListView` com `padding: EdgeInsets.fromLTRB(16, 12, 16, 16)`:
    1. **Cards Pré-definidos (`BeveragePackageCardWidget`):**
       - Borda destacada em `#10B981` quando o card possui preço `> 0`; borda neutra padrão quando vazio.
       - Esquerda: `BeverageIconWidget(iconKey: pkg.iconKey, height: 52)` (carrega automaticamente o PNG recortado `dark` ou `light`).
       - Centro/Topo: título traduzido `${context.translate(pkg.nameKey)} ${pkg.volumeMl} ml` (`AppStyles.semiBold15()` / `semiBold16()`).
       - Linha de Entrada:
         - `Expanded`: `AppCurrencyTextField` (`R$`, `keyboardType: TextInputType.number`, `textCapitalization: TextCapitalization.none`, `textInputAction: TextInputAction.next`).
         - Direita: `AppQuantityStepper` (botão `-`, input numérico editável, botão `+`, valor inicial `1`, mínimo `1`, **sem dropdown**).
    2. **Seção de Embalagens Customizadas (`CustomPackageCardWidget`):**
       - Sempre exibe **1 slot customizável fixo** ao final dos itens pré-definidos (`BeverageIconWidget(iconKey: 'custom_livre')`), contendo:
         - Campo de volume em `ml` (`keyboardType: TextInputType.number`, sufixo `ml`, placeholder `? ml`).
         - `AppCurrencyTextField` (`R$`).
         - `AppQuantityStepper` (`-` / valor / `+`, padrão `1`).
       - Abaixo do(s) slot(s) customizado(s), botão **`+ Adicionar embalagem`** (`AppGhostButton` compacto com ícone `+`) que acrescenta novos slots customizados ilimitados na categoria atual; slots extras exibem ícone `×` (`IconButton`) no canto superior direito para remoção individual.
- **Rodapé Fixo de Ações (`SafeArea` acima da `BottomNavigationBar`):**
  - `Row` com espaçamento `12px`:
    - `Expanded(flex: 2)`: `AppSecondaryButton` (`context.translate('clear')`) — limpa apenas os inputs da categoria selecionada.
    - `Expanded(flex: 3)`: `AppPrimaryButton` (`context.translate('calculate')`) — valida se há ao menos 1 embalagem com `price > 0` e `volumeMl > 0` (caso contrário dispara `SnackbarUtils` orientando preencher ao menos uma bebida) e navega para `ComparisonResultScreen`.

### 2.2 `ComparisonResultScreen`
- **AppBar:** seta voltar + título `context.translate('best_value_title')`.
- **Área Capturável (`RepaintBoundary` com `GlobalKey`):**
  - Fundo sólido do tema atual + cabeçalho discreto da categoria comparada (para que a imagem compartilhada no WhatsApp seja autoexplicativa).
  - **Card Destaque 1º Colocado (`BestOptionHighlightCardWidget`):**
    - Faixa superior com `AppStatusBadge.cheapest` (`context.translate('cheapest_badge')`).
    - Ícone escudo de economia (`Icons.verified_user_rounded` em `#10B981`) + nome da embalagem + multiplicador (se `> 1`, ex.: `12x 350 ml = 4200 ml`).
    - Valor principal em destaque: **`R$ 0,008 por ml`** (`AppStyles.extraBold20()`) e subtítulo **`R$ 8,00 por Litro`** (`AppStyles.regular14()`).
  - **Lista de Demais Colocados (`RankedOptionTileWidget`):**
    - Posição circular (`2ª`, `3ª`, `4ª`...), nome + volume, subtítulo com `R$ X,XX / L` e `R$ X,XXX / ml`, e à direita `AppStatusBadge.percentageDiff` (`+13,33%`).
- **Rodapé de Ações:**
  - `AppPrimaryButton` com ícone `Icons.share_rounded`: `context.translate('share_result')` — renderiza o `RepaintBoundary` em PNG (`pixelRatio: 3.0`), grava em diretório temporário (`path_provider`) e invoca `SharePlus.instance.share(...)` (`share_plus`).
  - `AppGhostButton`: `context.translate('recalculate')` (`Navigator.pop`).

### 2.3 `TableCounterScreen` (Aba 1)
- **Header:** `context.translate('table_counter_title')` centralizado (`AppStyles.bold20()`).
- **Contador Anelar Central (`CircularDrinkCounterWidget`):**
  - Anel de progresso circular (`SizedBox(width: 168, height: 168)`) com traço verde `#10B981` proporcional ao ciclo de `12` unidades e número central em `AppStyles.extraBold32().copyWith(fontSize: 44)`.
  - Abaixo, `Row` centralizada com `AppCircularCounterButton.decrement` (`-1`, vermelho `#F44336`, desabilitado em `0`) e `AppCircularCounterButton.increment` (`+1`, verde `#10B981`), ambos com `HapticFeedback.lightImpact()`.
- **Grade de Parâmetros da Conta (`Row` com 3 colunas e espaçamento `8px`):**
  1. `Preço Unitário (R$)` — `AppCurrencyTextField` (`keyboardType: TextInputType.number`, `textCapitalization: TextCapitalization.none`, `textInputAction: TextInputAction.next`).
  2. `Pessoas (qtd)` — `TextField` numérico inteiro (`>= 1`, `keyboardType: TextInputType.number`, `textCapitalization: TextCapitalization.none`, `textInputAction: TextInputAction.next`).
  3. `Serviço / Garçom (%)` — `TextField` numérico (`keyboardType: const TextInputType.numberWithOptions(decimal: true)`, `textCapitalization: TextCapitalization.none`, `textInputAction: TextInputAction.done`, padrão `10`), acompanhado de atalho rápido `0%` / `10%`.
- **Card Resumo em Tempo Real (`TableSummaryCardWidget`):**
  - Container com borda `#10B981` e fundo translúcido sutil (`#10B981` com `alpha: 0.10`), exibindo:
    - `Total Geral: R$ 99,00` (`AppStyles.bold18()`)
    - `Valor por Pessoa: R$ 24,75` (`AppStyles.bold18()`)
- **Rodapé:** `AppGhostButton` (`context.translate('reset_table')`) com confirmação/feedback via `SnackbarUtils`.

### 2.4 `SettingsScreen` & `StyleGuideScreen`
- **`SettingsScreen`:**
  - Seção **Aparência:** reutiliza `ThemeSelectorWidget` ajustado aos tokens do tema.
  - Seção **Idioma:** reutiliza `LocaleSelector` refatorado sem cores hardcoded.
  - Seção **Design System:** item de lista navegando para `StyleGuideScreen` (`context.translate('view_style_guide')`).
  - Seção **Sobre & Contato:** card exibindo nome do app, **Versão** (`package_info_plus`), **Desenvolvedor:** `Carlos André Couto` e **E-mail:** `carlosandrecouto@live.com` (toque copia o e-mail para a área de transferência com `SnackbarUtils`).

---

## 3. Reuso vs. Novos Componentes (`lib/core/ui/widgets/`)

### Reutilizar e Refatorar do Projeto
- `ThemeSelectorWidget` (`lib/core/ui/widgets/theme_selector_widget.dart`) — manter lógica com `ThemeProvider`, ajustando cores de texto/subtítulo para `TextColors`.
- `LocaleSelector` (`lib/core/ui/widgets/locale_selector.dart`) — remover `Color(0xFF1E2130)` hardcoded e consumir `BackgroundExtensionColors` + `TextColors`.
- `SnackbarUtils` e `LoadUtils` (`lib/core/utils/`).

### Criar Novos em `lib/core/ui/widgets/` (Style Guide Reutilizável)
1. `AppPrimaryButton` — CTA primário pill (`#10B981`), suporte a `icon`, `isLoading` e `onPressed`.
2. `AppSecondaryButton` — CTA secundário pill (`#5B3A29` no tema Dark e `#F2A900` no tema Light, fiel aos 2 Style Guides enviados).
3. `AppGhostButton` — botão vazado com borda do tema (`Refazer Cálculo`, `Resetar Mesa`, `+ Adicionar embalagem`).
4. `AppCircularCounterButton` — botões circulares `-1` (`#F44336`) e `+1` (`#10B981`) com `HapticFeedback`.
5. `AppStatusBadge` — badges `Mais barato` e pills de diferença percentual (`+13,33%`).
6. `AppCurrencyTextField` — input monetário BRL com `BrlCurrencyInputFormatter`.
7. `AppQuantityStepper` — controle `-` + input numérico livre + `+` (padrão `1`, mínimo `1`).
8. `BeverageIconWidget` — resolve `assets/icons/beverages/{dark,light}/<iconKey>.png` conforme `Brightness` ativo, com `errorBuilder` para `custom_livre.png`.
9. `AppAsyncErrorWidget` — estado de erro padronizado com ícone, mensagem traduzida e botão `Tentar novamente`.

---

## 4. Estados Obrigatórios das Telas

| Tela / Escopo | Loading | Empty | Error | Success |
| :--- | :--- | :--- | :--- | :--- |
| **`CalculatorScreen` (por aba)** | `CircularProgressIndicator` centralizado apenas na aba em carregamento | Mensagem `empty_category_packages` mantendo disponível o slot de Embalagem Livre | `AppAsyncErrorWidget` isolado na aba falha (somente quando sem rede e sem cache local), com botão Retry | Lista SDUI + Embalagem Livre + botões `Limpar`/`Calcular` |
| **`ComparisonResultScreen`** | Spinner no botão `Compartilhar Resultado` durante geração do PNG | Bloqueado antes da navegação (validação na calculadora) | `SnackbarUtils` caso falhe ao gerar/compartilhar arquivo temporário | Card 1º colocado + lista ordenada de demais itens |
| **`TableCounterScreen`** | Hidratação instantânea via `SharedPreferencesService` | Contador em `0` (`Total: R$ 0,00`) | Coerção segura para valores inválidos (`pessoas >= 1`) | Cálculo reativo imediato a cada toque/digitação |
| **`SettingsScreen`** | Versão carregada de forma assíncrona com placeholder discreto | N/A | Fallback de versão `'0.1.0+1'` | Preferências interativas + dados do desenvolvedor |

---

## 5. Tokens Visuais, Assets PNG e Chaves i18n

### 5.1 Paleta `AppColors` & Extensões de Tema (`MonDark` padrão / `MonLight`)
- `AppColors.primary` (Destaque/CTA): `#10B981`
- `AppColors.navyDark` (Principal / Background Dark): `#0A192F`
- `AppColors.surfaceDark`: `#112240` | `AppColors.cardDark`: `#152A4A` | `AppColors.borderDark`: `#233B5C`
- `AppColors.secondary`: `#F2A900` (Secundário Âmbar)
- `AppColors.supportBrown`: `#5B3A29` (Suporte Marrom)
- `AppColors.error` / `alertRed`: `#F44336`
- `AppColors.neutralOffWhite`: `#FFFFF1`
- `AppColors.backgroundLight`: `#F4F7FB` | `AppColors.surfaceLight`: `#FFFFFF` | `AppColors.borderLight`: `#CBD5E1`
- Grid de espaçamento: `4`, `8`, `12`, `16`, `24`, `32`. Raios: cards/inputs `12px`, botões pill `999px`.

### 5.2 Assets PNG Recortados (`pubspec.yaml`)
Diretórios gerados e prontos para registro em `flutter.assets`:
- `assets/icons/beverages/light/` (20 arquivos `.png`)
- `assets/icons/beverages/dark/` (20 arquivos `.png`)
Chaves `iconKey`: `beer_litrao`, `beer_garrafa`, `beer_latao`, `beer_lata`, `beer_long_neck`, `beer_latinha`, `custom_livre`, `soda_pet_3000`, `soda_pet_2000`, `soda_pet_1500`, `soda_pet_600`, `soda_lata_350`, `soda_ks_290`, `soda_caculinha_200`, `energy_garrafa_2000`, `energy_latao_473`, `energy_lata_slim`, `juice_caixa_1000`, `juice_garrafa_1500`, `juice_caixinha_200`.

### 5.3 Chaves de Tradução (`assets/lang/pt.json` & `assets/lang/en.json`)
- **Geral / Navegação:** `app_title`, `nav_calculator`, `nav_table_counter`, `settings`, `retry`, `clear`, `calculate`, `currency_symbol`
- **Categorias SDUI:** `category_beer`, `category_soda`, `category_energy_drink`, `category_juice`
- **Embalagens SDUI:** `pkg_beer_litrao`, `pkg_beer_garrafa`, `pkg_beer_latao`, `pkg_beer_long_neck`, `pkg_beer_lata`, `pkg_beer_garrafinha`, `pkg_beer_latinha`, `pkg_beer_shot`, `pkg_soda_pet`, `pkg_soda_garrafa_pet`, `pkg_soda_lata`, `pkg_soda_ks`, `pkg_soda_latinha`, `pkg_soda_caculinha`, `pkg_energy_garrafa`, `pkg_energy_latao`, `pkg_energy_lata`, `pkg_energy_lata_padrao`, `pkg_energy_lata_slim`, `pkg_juice_caixa_garrafa`, `pkg_juice_lata_garrafinha`, `pkg_juice_caixinha`
- **Calculadora & Ranking:** `custom_package_title`, `add_custom_package`, `volume_ml_hint`, `multiplier_label`, `fill_at_least_one_item`, `empty_category_packages`, `best_value_title`, `cheapest_badge`, `per_ml`, `per_liter`, `share_result`, `recalculate`, `share_error`, `using_offline_cache`
- **Contador de Mesa:** `table_counter_title`, `unit_price_label`, `people_to_split_label`, `service_fee_label`, `grand_total_label`, `amount_per_person_label`, `reset_table`, `table_reset_success`
- **Ajustes & Sobre:** `language_label`, `about_section`, `app_version_label`, `developer_contact_label`, `email_copied`, `view_style_guide`, `style_guide_title`

---

## 6. Micro-interações, Acessibilidade e Responsividade
- Todos os botões interativos (`≡`, `-`/`+` do stepper, `-1`/`+1` do contador, abas) respeitam área mínima de toque de **`48x48px`**.
- `GestureDetector` / `FocusScope.of(context).unfocus()` ao tocar fora dos campos para fechar o teclado numérico sem obstruir os botões `Limpar` e `Calcular`.
- Layouts protegidos por `SafeArea` e `SingleChildScrollView`/`ListView` evitando `RenderFlex overflow` em telas compactas ou com teclado aberto.

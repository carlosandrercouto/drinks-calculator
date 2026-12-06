# UX/UI Spec — TASK-004-split-bill-people-counter: Rachar Conta com Contador Visual de Pessoas

- **Tipo da Task:** FEATURE
- **Envolve API:** NÃO
- **Decisões de Produto Aplicadas (Checkpoint 1):**
  1. Nome da tela e aba: **Rachar Conta** (`pt`) / **Split Bill** (`en`), ícone `Icons.groups` (`Icons.groups_outlined` / `Icons.groups_rounded`) na `BottomNavigationBar`.
  2. Substituição completa do contador circular de bebidas e campo `Preço Unitário (R$)` pelo **Contador Visual de Pessoas** + campo **Total da Conta (R$)**.
  3. Limite visual de ícones individuais de pessoa: até `10` ícones; acima de `10`, exibir `10` ícones + badge `+N`.
  4. Chips rápidos de taxa do garçom: `[0%, 10%, 12%, 15%]` além do campo customizado.
  5. Controle de quantidade de pessoas apenas pelos botões `-1` / `+1` no widget visual principal (sem campo numérico duplicado).

---

## 1. Fluxo de Navegação (`RoutesList`)
- **Rota / Entrada:** `RoutesList.MainShellScreen` (`lib/core/routes/routes.dart` -> `MainShellScreen` em `lib/features/shell/presentation/ui/screens/main_shell_screen.dart`), **Aba 2** (`_selectedIndex == 1`) da `BottomNavigationBar`.
  - Item da `BottomNavigationBar`:
    - `icon`: `Icon(Icons.groups_outlined)`
    - `activeIcon`: `Icon(Icons.groups_rounded)`
    - `label`: `context.translate('nav_table_counter')` -> `"Rachar Conta"` (`pt`) / `"Split Bill"` (`en`)
- **Saídas / Ações:**
  - Não há navegação para telas secundárias; toda a interação (ajuste de pessoas, valor total, taxa de serviço, chips rápidos e reset) ocorre de forma reativa na própria `TableCounterScreen`.
  - Ao trocar de aba na `BottomNavigationBar` ou tocar fora dos inputs, `FocusScope.of(context).unfocus()` fecha o teclado virtual.

---

## 2. Arquitetura da Tela e Hierarquia de Componentes

### 2.1. Header / AppBar
- `AppBar` com `centerTitle: true` (seguindo `appBarTheme` de `app_themes.dart`):
  - `title`: `Text(context.translate('table_counter_title'), style: AppStyles.bold20().copyWith(color: textColors?.general))`
  - Texto: `"Rachar Conta"` (`pt`) / `"Split Bill"` (`en`).

### 2.2. Corpo Principal
Envolto em `GestureDetector(onTap: () => FocusScope.of(context).unfocus())` -> `Scaffold` -> `SafeArea` -> `BlocConsumer<TableCounterBloc, TableCounterState>` -> `SingleChildScrollView(padding: EdgeInsets.fromLTRB(16, 12, 16, 20))` -> `Column`:

1. **Seção 1 — Contador Visual de Pessoas (`PeopleCounterCardWidget`)**
   - **Container do Card:**
     - `width: double.infinity`, `padding: EdgeInsets.all(16)`
     - `decoration`: `color: bgColors?.surface ?? Theme.of(context).cardTheme.color`, `borderRadius: BorderRadius.circular(12)`, `border: Border.all(color: bgColors?.onSurface ?? Theme.of(context).dividerColor)`
   - **Linha Superior (Título + Contagem Numérica):**
     - Esquerda: `Text(context.translate('people_at_table_label'), style: AppStyles.semiBold14().copyWith(color: textColors?.secondary))` (`"Pessoas na mesa"` / `"People at table"`).
     - Direita: `AnimatedSwitcher` (duração `160ms` ou `Duration.zero` se `disableAnimations`) exibindo o número em destaque:
       - Ex.: `Text('${peopleCount}', key: ValueKey<int>(peopleCount), style: AppStyles.extraBold28().copyWith(color: AppColors.primary))` acompanhado do rótulo singular/plural (`"pessoa"` / `"pessoas"` em `pt`, `"person"` / `"people"` em `en`) em `AppStyles.medium12().copyWith(color: textColors?.secondary)`.
   - **Área Visual de Ícones de Pessoa (`SizedBox(height: 16)` abaixo do header):**
     - `Wrap` centralizado (`alignment: WrapAlignment.center`, `crossAxisAlignment: WrapCrossAlignment.center`, `spacing: 8`, `runSpacing: 8`):
       - Quantidade de ícones renderizados: `final visibleIcons = peopleCount.clamp(1, 10);`
       - Cada ícone individual (`_AnimatedPersonBadge` com `ValueKey<int>(index)`):
         - Container circular/arredondado sutil (`34x34px`, `BoxShape.circle`, `color: drinksColors?.activeCardTint ?? AppColors.primary.withValues(alpha: 0.14)`, borda `AppColors.primary.withValues(alpha: 0.35)`) contendo `Icon(Icons.person_rounded, size: 20, color: AppColors.primary)`.
         - Animação de entrada/saída: `AnimatedSize` + `TweenAnimationBuilder<double>` / `AnimatedScale` + `AnimatedOpacity` (`180ms`, `Curves.easeOutCubic`), **desativada (`Duration.zero`)** quando `MediaQuery.disableAnimationsOf(context)` for `true`.
       - **Compactação (`peopleCount > 10`):**
         - Logo após o 10º ícone no mesmo `Wrap`, exibir badge pill `+${peopleCount - 10}`:
           - `padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6)`
           - `decoration`: `color: AppColors.primary`, `borderRadius: BorderRadius.circular(999)`
           - `Text('+${peopleCount - 10}', style: AppStyles.bold12().copyWith(color: AppColors.white))`
           - Garante zero overflow mesmo até `peopleCount == 99`.
   - **Controles `-1` e `+1` (`SizedBox(height: 20)` abaixo dos ícones):**
     - `Row(mainAxisAlignment: MainAxisAlignment.center)`:
       - `AppCircularCounterButton(label: '-1', variant: CounterButtonVariant.decrement, size: 64, onPressed: peopleCount > 1 ? onDecrement : null)`
       - `SizedBox(width: 28)`
       - `AppCircularCounterButton(label: '+1', variant: CounterButtonVariant.increment, size: 64, onPressed: peopleCount < 99 ? onIncrement : null)`
     - Envolver cada botão com `Semantics` descritivo (`remove_person_semantics` / `add_person_semantics`).

2. **Seção 2 — Inputs Financeiros (`_BillInputsSection`, `SizedBox(height: 16)` abaixo do card de pessoas)**
   - `Row(crossAxisAlignment: CrossAxisAlignment.end)`:
     - **Total da Conta (R$)** (`Expanded(flex: 3)`):
       - `_LabeledInputColumn(label: context.translate('bill_total_label'))` (`"Total da Conta (R$)"` / `"Bill Total (R$)"`)
       - `AppCurrencyTextField`:
         - `value: table.billTotal`
         - `currencyPrefix: context.translate('currency_symbol')`
         - `hintText: context.translate('price_hint')`
         - `textInputAction: TextInputAction.next`
         - `keyboardType: TextInputType.number` (já configurado no widget)
         - `textCapitalization: TextCapitalization.none` (já configurado no widget)
     - `SizedBox(width: 12)`
     - **Serviço / Garçom (%)** (`Expanded(flex: 2)`):
       - `_LabeledInputColumn(label: context.translate('service_fee_label'))` (`"Serviço / Garçom (%)"` / `"Service / Tip (%)"`)
       - `TextField`:
         - `controller: _feeController`
         - `keyboardType: TextInputType.numberWithOptions(decimal: true)`
         - `textCapitalization: TextCapitalization.none`
         - `textInputAction: TextInputAction.done`
         - `inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')), LengthLimitingTextInputFormatter(5)]`
         - `decoration: InputDecoration(suffixText: '%', suffixStyle: AppStyles.regular12().copyWith(color: textColors?.secondary))`
   - **Chips Rápidos de Taxa (`_QuickFeeChipsRow`, `SizedBox(height: 10)` abaixo dos inputs):**
     - `Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8)` com as opções `[0.0, 10.0, 12.0, 15.0]`:
       - `ChoiceChip` para cada opção (`'0%'`, `'10%'`, `'12%'`, `'15%'`).
       - `selected: (currentFee - fee).abs() < 0.01`
       - `selectedColor: AppColors.primary.withValues(alpha: 0.22)`
       - `backgroundColor: bgColors?.surface`
       - `labelStyle: AppStyles.semiBold12().copyWith(color: selected ? AppColors.primary : textColors?.secondary)`
       - `side: BorderSide(color: selected ? AppColors.primary : (bgColors?.onSurface ?? Theme.of(context).dividerColor))`

3. **Seção 3 — Card de Resumo (`TableSummaryCardWidget`, `SizedBox(height: 16)` abaixo dos chips)**
   - **Container:**
     - `width: double.infinity`, `padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16)`
     - `decoration`: `color: drinksColors?.activeCardTint ?? AppColors.primary.withValues(alpha: 0.12)`, `borderRadius: BorderRadius.circular(14)`, `border: Border.all(color: drinksColors?.activeCardBorder ?? AppColors.primary, width: 1.5)`
   - **Destaque Principal — Valor por Pessoa:**
     - `Text(context.translate('amount_per_person_label'), style: AppStyles.semiBold14().copyWith(color: textColors?.secondary))`
     - `SizedBox(height: 4)`
     - `Text(CurrencyFormatUtils.formatBrl(table.amountPerPerson), style: AppStyles.extraBold28().copyWith(color: AppColors.primary))`
   - **Divisor (`Divider(height: 24)`)**
   - **Detalhamento de Valores (`Column` com `SizedBox(height: 6)` entre linhas):**
     - `_SummaryBreakdownRow` para **Subtotal**: `context.translate('subtotal_label')` -> `CurrencyFormatUtils.formatBrl(table.subtotal)` (`AppStyles.regular14()` / `AppStyles.semiBold14()`)
     - `_SummaryBreakdownRow` para **Taxa do Garçom**: `'${context.translate('service_fee_summary_label')} (${formattedPercent}%)'` -> `CurrencyFormatUtils.formatBrl(table.serviceFeeAmount)` (`AppStyles.regular14()` / `AppStyles.semiBold14()`)
     - `_SummaryBreakdownRow` para **Total Geral**: `context.translate('grand_total_label')` -> `CurrencyFormatUtils.formatBrl(table.totalAmount)` (`AppStyles.bold16()` / `AppStyles.bold16().copyWith(color: textColors?.general)`)
   - **Banner Orientativo (`billTotal <= 0`):**
     - Controlado por `AnimatedSize` + `AnimatedSwitcher` (duração `220ms`/`180ms`, ou imediato sem animação quando `MediaQuery.disableAnimationsOf(context)` for `true`).
     - Quando `table.billTotal <= 0`, exibe `_ZeroBillHintBanner` com `Icons.info_outline_rounded` (`size: 16`, `color: textColors?.withLink ?? AppColors.primary`) e `context.translate('split_bill_zero_hint')`.

4. **Rodapé / Ação Terciária (`SizedBox(height: 16)` abaixo do resumo)**
   - `AppGhostButton`:
     - `label: context.translate('reset_table')` (`"Limpar Conta"` / `"Reset Bill"`)
     - `icon: Icons.restart_alt_rounded`
     - `onPressed`: desfoca teclado e dispara `ResetTableCounterEvent()`.

### 2.3. Reuso vs. Novos Componentes
- **Reutilizar do projeto:**
  - `AppCircularCounterButton` (`lib/core/ui/widgets/app_circular_counter_button.dart`) — botões `-1` / `+1` com feedback háptico e estado desabilitado.
  - `AppCurrencyTextField` (`lib/core/ui/widgets/app_currency_text_field.dart`) — campo `Total da Conta (R$)` com máscara BRL.
  - `AppGhostButton` (`lib/core/ui/widgets/app_ghost_button.dart`) — botão `"Limpar Conta"`.
  - `AppAsyncErrorWidget` (`lib/core/ui/widgets/app_async_error_widget.dart`) — fallback visual com botão de retry caso ocorra erro sem entidade carregada.
  - `SnackBarUtils.showSnackBarBlack` (`lib/core/utils/snackbar_utils.dart`) — feedback após reset.
  - `CurrencyFormatUtils` (`lib/core/utils/brl_currency_formatter.dart`) — formatação monetária BRL.
  - `TableSummaryCardWidget` (`lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`) — evoluir para exibir Valor por Pessoa em destaque, Subtotal, Taxa do Garçom e Total Geral.
- **Criar novos:**
  - `PeopleCounterCardWidget` (`lib/features/table_counter/presentation/ui/widgets/people_counter_card_widget.dart`) — card visual com contador numérico de pessoas, `Wrap` de até `10` ícones de pessoa + badge `+N` e botões `-1` / `+1`.
- **Remover / Substituir:**
  - `CircularDrinkCounterWidget` (`lib/features/table_counter/presentation/ui/widgets/circular_drink_counter_widget.dart`) — substituído por `PeopleCounterCardWidget` (atualizar `widgets_export.dart`).

---

## 3. Estados da Tela (Obrigatórios)
- **Loading (`TableCounterLoadingState` / `TableCounterInitialState`):**
  - Exibe `Center(child: CircularProgressIndicator(color: AppColors.primary))` ocupando o `SafeArea`.
- **Empty / Zero (`TableCounterLoadedState` com `billTotal == 0.0`):**
  - O `PeopleCounterCardWidget` inicia com `peopleCount = 1` (1 ícone de pessoa visível, `-1` desabilitado).
  - O `TableSummaryCardWidget` exibe `R$ 0,00` nos campos financeiros e apresenta o banner discreto `_ZeroBillHintBanner` com a mensagem `split_bill_zero_hint` orientando o usuário a informar o valor total da conta.
- **Error (`TableCounterErrorState`):**
  - Se `state.table` estiver presente (fallback seguro de persistência local), mantém a tela interativa com os valores padrão e exibe feedback discreto via `SnackBarUtils.showSnackBarError` (ou `AppAsyncErrorWidget` caso não haja estado utilizável, com `onRetry: () => _bloc.add(const InitializeTableCounterEvent())`).
- **Success (`TableCounterLoadedState` / `TableCounterResetSuccessState`):**
  - Layout completo preenchido e reativo em tempo real (Subtotal, Taxa do Garçom, Total Geral e Valor por Pessoa recalculados a cada toque ou digitação).
  - Ao emitir `TableCounterResetSuccessState`, `BlocConsumer` dispara `SnackBarUtils.showSnackBarBlack` com `table_reset_success`.

---

## 4. Tokens Visuais e i18n (`flutter_template`)
- **Cores e Extensões (`app_colors.dart`, `app_themes.dart`):**
  - Suporte integral a `AppThemeType.MonLight` e `AppThemeType.MonDark`:
    - `Theme.of(context).extension<TextColors>()` (`general`, `secondary`, `withLink`).
    - `Theme.of(context).extension<BackgroundExtensionColors>()` (`background`, `surface`, `onSurface`).
    - `Theme.of(context).extension<DrinksThemeColors>()` (`activeCardTint`, `activeCardBorder`).
    - `AppColors.primary` (`#10B981`) para destaque de valores, ícones de pessoa, badge `+N`, chip selecionado e botão `+1`.
    - `AppColors.alertRed` (`#F44336`) para botão `-1` (via `AppCircularCounterButton`).
- **Tipografia (`app_styles.dart` — `OpenSans`):**
  - Título AppBar: `AppStyles.bold20()`
  - Valor por Pessoa (destaque) e contador numérico de pessoas: `AppStyles.extraBold28()`
  - Total Geral no resumo: `AppStyles.bold16()`
  - Labels de seção/inputs e subtítulos do resumo: `AppStyles.semiBold14()` / `AppStyles.medium12()`
  - Detalhamento do resumo (Subtotal / Taxa): `AppStyles.regular14()` (label) e `AppStyles.semiBold14()` (valor)
  - Chips, badge `+N` e banner de dica: `AppStyles.semiBold12()` / `AppStyles.bold12()` / `AppStyles.medium12()`
- **Espaçamento e Bordas:**
  - Grid base 4pt/8pt: paddings externos `16px`, espaçamentos verticais `10px`, `12px`, `16px`, `20px`; espaçamento entre inputs `12px`; `Wrap` dos ícones e chips `8px`.
  - Raios de borda: `12px` para `PeopleCounterCardWidget` e `_ZeroBillHintBanner`, `14px` para `TableSummaryCardWidget`, `10px` para `TextField` (via `inputDecorationTheme`), `999px` (pill) para badge `+N` e `AppGhostButton` (`StadiumBorder`).
- **Chaves de Tradução (`assets/lang/pt.json` e `assets/lang/en.json`):**

| Chave | `pt.json` | `en.json` | Status |
| :--- | :--- | :--- | :--- |
| `nav_table_counter` | `"Rachar Conta"` | `"Split Bill"` | Atualizar |
| `table_counter_title` | `"Rachar Conta"` | `"Split Bill"` | Atualizar |
| `people_at_table_label` | `"Pessoas na mesa"` | `"People at table"` | Nova |
| `person_singular` | `"pessoa"` | `"person"` | Nova |
| `person_plural` | `"pessoas"` | `"people"` | Nova |
| `bill_total_label` | `"Total da Conta (R$)"` | `"Bill Total (R$)"` | Nova |
| `service_fee_label` | `"Serviço / Garçom (%)"` | `"Service / Tip (%)"` | Manter |
| `subtotal_label` | `"Subtotal"` | `"Subtotal"` | Nova |
| `service_fee_summary_label` | `"Taxa do Garçom"` | `"Service Fee"` | Nova |
| `grand_total_label` | `"Total Geral:"` | `"Grand Total:"` | Manter |
| `amount_per_person_label` | `"Valor por Pessoa"` | `"Per Person"` | Atualizar (remover `:` se usado como cabeçalho do destaque) |
| `reset_table` | `"Limpar Conta"` | `"Reset Bill"` | Atualizar |
| `table_reset_success` | `"Conta limpa com sucesso."` | `"Bill reset successfully."` | Atualizar |
| `split_bill_zero_hint` | `"Informe o total da conta para calcular a divisão entre as pessoas."` | `"Enter the bill total to calculate the split per person."` | Nova |
| `add_person_semantics` | `"Adicionar 1 pessoa"` | `"Add 1 person"` | Nova |
| `remove_person_semantics` | `"Remover 1 pessoa"` | `"Remove 1 person"` | Nova |

---

## 5. Micro-interações, Acessibilidade e Responsividade
- **Animações e `disableAnimations`:**
  - `PeopleCounterCardWidget` e `TableSummaryCardWidget` devem consultar `MediaQuery.disableAnimationsOf(context)`.
  - Quando `true`, todas as durações de `AnimatedSwitcher`, `AnimatedSize`, `AnimatedScale` e `AnimatedOpacity` devem ser `Duration.zero` (ou renderização direta sem transição), evitando travamentos em testes e respeitando acessibilidade do sistema.
- **Feedbacks:**
  - `HapticFeedback.lightImpact()` ao tocar em `-1` / `+1` (já encapsulado em `AppCircularCounterButton`).
  - `SnackBarUtils.showSnackBarBlack` ao limpar a conta (`TableCounterResetSuccessState`).
- **Alvos de toque e adaptação:**
  - Botões `-1` e `+1` com `64x64px` (`>= 48x48px`).
  - `AppGhostButton` com altura `48px`.
  - `ChoiceChip` em `Wrap` para evitar overflow horizontal em telas estreitas (ex.: largura `320px`–`360px`) ou fontes ampliadas (`textScaler`).
  - `SafeArea` + `SingleChildScrollView` garantem rolagem fluida quando o teclado numérico estiver aberto.

---

## 6. Mapeamento de Arquivos para a Fase 3 (`squad-dev`)
- **Atualizar:**
  - `lib/features/shell/presentation/ui/screens/main_shell_screen.dart` (trocar ícone da aba 2 para `Icons.groups_outlined` / `Icons.groups_rounded`)
  - `lib/features/table_counter/domain/entities/table_counter_entity.dart` (substituir `count` / `unitPrice` por `billTotal`, adicionar `subtotal` e `serviceFeeAmount`)
  - `lib/features/table_counter/data/models/table_counter_model.dart` (serializar `billTotal` com fallback seguro `0.0` em `fromMap` para dados legados)
  - `lib/features/table_counter/presentation/bloc/table_counter_bloc.dart` e `table_counter_event.dart` (trocar eventos de bebida por `IncrementPeopleCountEvent`, `DecrementPeopleCountEvent`, `UpdateBillTotalEvent`, mantendo `UpdateServiceFeePercentEvent` e `ResetTableCounterEvent`)
  - `lib/features/table_counter/presentation/ui/screens/table_counter_screen.dart` (substituir contador circular e input de preço unitário por `PeopleCounterCardWidget`, `AppCurrencyTextField` de `billTotal`, `Wrap` de chips `[0%, 10%, 12%, 15%]`, `TableSummaryCardWidget` atualizado e `AppGhostButton`)
  - `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart` (destacar Valor por Pessoa + exibir Subtotal, Taxa do Garçom, Total Geral e banner `split_bill_zero_hint`)
  - `lib/features/table_counter/presentation/ui/widgets/widgets_export.dart` (exportar `people_counter_card_widget.dart` e remover `circular_drink_counter_widget.dart`)
  - `assets/lang/pt.json` e `assets/lang/en.json` (atualizar e adicionar chaves da tabela da Seção 4)
  - `test/features/table_counter/**` e `test/features/shell/**` (atualizar testes unitários e de widget conforme novos contratos e UI)
- **Criar:**
  - `lib/features/table_counter/presentation/ui/widgets/people_counter_card_widget.dart`
  - `test/features/table_counter/presentation/ui/widgets/people_counter_card_widget_test.dart`
- **Remover:**
  - `lib/features/table_counter/presentation/ui/widgets/circular_drink_counter_widget.dart`

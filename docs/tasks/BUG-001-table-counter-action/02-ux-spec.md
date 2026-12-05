# UX/UI Spec — BUG-001-table-counter-action: Orientação visual no Contador de Mesa quando contador está zerado

- **Tipo da Task:** BUGFIX (Impacto Visual: SIM)

## 0. Antes / Depois (BUGFIX)
- **Antes (com bug):** Na `TableCounterScreen`, quando `table.count == 0` (estado inicial ou após reset), mesmo com `Preço Unitário (R$)`, `Pessoas (qtd)` e `Serviço / Garçom (%)` preenchidos, o `TableSummaryCardWidget` exibe apenas `Total Geral: R$ 0,00` e `Valor por Pessoa: R$ 0,00`, seguido pelo botão `Resetar Mesa`, sem qualquer orientação visual de que o cálculo é automático em tempo real e depende de incrementar ao menos 1 item no botão `+1`.
- **Depois (esperado):** Mantendo o cálculo 100% reativo e `R$ 0,00` enquanto `table.count == 0`, o `TableSummaryCardWidget` passa a exibir, logo abaixo de `Valor por Pessoa`, uma faixa informativa discreta e clara (ícone `Icons.info_outline_rounded` + texto orientativo) instruindo o usuário a adicionar ao menos 1 item no `+1` para calcular. Assim que `table.count >= 1`, essa orientação é ocultada automaticamente; ao retornar para `0` (via `-1` ou `Resetar Mesa`), ela volta a ser exibida imediatamente.
- **Limite do ajuste:**
  - NÃO adicionar botão `Calcular` nem alterar o fluxo de cálculo reativo.
  - NÃO alterar `CircularDrinkCounterWidget`, `_TableInputsRow`, `_QuickFeeChipsRow`, `AppGhostButton` (`Resetar Mesa`), AppBar ou navegação.
  - NÃO alterar a fórmula matemática de `TableCounterEntity` nem a lógica de persistência.

## 1. Fluxo de Navegação (`RoutesList`)
- **Rota / Entrada:** `TableCounterScreen` (Aba 2 da `BottomNavigationBar` na estrutura principal de navegação).
- **Saídas / Ações:** Sem alterações de navegação; toda a interação permanece na própria tela.

## 2. Arquitetura da Tela e Hierarquia de Componentes
Trecho afetado em `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart` (consumido por `TableCounterScreen`):

```text
TableSummaryCardWidget (Container com drinksColors.activeCardTint e activeCardBorder)
└── Column
    ├── RichText ("Total Geral: R$ ...")
    ├── SizedBox(height: 8)
    ├── RichText ("Valor por Pessoa: R$ ...")
    └── [Condicional: if (table.count == 0)]
        ├── SizedBox(height: 12)
        └── _ZeroCountHintBanner (Container arredondado 12px)
            └── Row
                ├── Icon(Icons.info_outline_rounded, size: 16)
                ├── SizedBox(width: 8)
                └── Expanded(Text(context.translate('table_counter_zero_hint')))
```

### Reuso vs. Novos Componentes
- **Reutilizar do projeto:** `TableSummaryCardWidget` (`lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`), `TextColors`, `BackgroundExtensionColors`, `DrinksThemeColors`, `AppStyles` e `context.translate(...)`.
- **Criar novos:** Nenhum arquivo novo obrigatório; recomenda-se extrair um widget privado `_ZeroCountHintBanner` dentro de `table_summary_card_widget.dart` para manter a legibilidade e evitar método `_build...`.

## 3. Estados da Tela (Obrigatórios)
- **Loading:** N/A (inalterado na `TableCounterScreen`).
- **Empty (`table.count == 0`):** `Total Geral` e `Valor por Pessoa` continuam exibindo `R$ 0,00`, e `_ZeroCountHintBanner` é renderizado dentro de `TableSummaryCardWidget` com a mensagem orientativa.
- **Error:** N/A (inalterado na `TableCounterScreen`).
- **Success (`table.count >= 1`):** `_ZeroCountHintBanner` não é renderizado na árvore de widgets; `TableSummaryCardWidget` exibe apenas `Total Geral` e `Valor por Pessoa` recalculados em tempo real.

## 4. Tokens Visuais e i18n (`flutter_template`)
- **Cores / Extensões (Light `MonLight` e Dark `MonDark`, sem cores hardcoded):**
  - Fundo do banner: `bgColors?.surface.withValues(alpha: 0.7)` (ou `drinksColors?.activeCardTint`) com fallback para `Theme.of(context).colorScheme.surface`.
  - Borda do banner (`width: 1`): `(drinksColors?.activeCardBorder ?? AppColors.primary).withValues(alpha: 0.25)`.
  - Ícone (`Icons.info_outline_rounded`, `size: 16`): `textColors?.withLink ?? AppColors.primary` (garante contraste adequado tanto no tema claro quanto no escuro).
  - Texto: `textColors?.general` (ou `textColors?.secondary`).
- **Tipografia:** `AppStyles.medium12()` (`OpenSans`, peso 500, tamanho 12) aplicado ao texto da orientação, com `textAlign: TextAlign.start` e `Expanded` para quebra de linha segura em telas menores.
- **Espaçamento e Bordas:**
  - Espaçamento superior entre `Valor por Pessoa` e o banner: `12px` (`SizedBox(height: 12)`).
  - Padding interno do banner: `EdgeInsets.symmetric(horizontal: 12, vertical: 8)` (grid 4pt/8pt).
  - Raio de borda do banner: `BorderRadius.circular(12)`.
- **Chaves de Tradução (`assets/lang/`):**
  - `assets/lang/pt.json`:
    `"table_counter_zero_hint": "Adicione ao menos 1 item no +1 para calcular."`
  - `assets/lang/en.json`:
    `"table_counter_zero_hint": "Add at least 1 item using +1 to calculate."`

## 5. Micro-interações e Responsividade
- **Feedbacks:** Exibição e ocultação imediatas e reativas conforme `table.count` emitido pelo `TableCounterBloc` (sem necessidade de snackbars adicionais).
- **Alvos de toque e adaptação:** O banner é puramente informativo (não intercepta toques). O uso de `Expanded` no `Text` dentro da `Row` evita `RenderFlex` overflow em telas estreitas ou com fontes ampliadas pelo sistema (`textScaler`).

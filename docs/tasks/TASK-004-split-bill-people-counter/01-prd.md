# PRD — TASK-004-split-bill-people-counter: Evolução do Contador de Mesa para Rachar Conta com Contador Visual de Pessoas

- **Tipo da Task:** FEATURE
- **Impacto Visual (BUGFIX):** N/A
- **Envolve API:** NÃO

## 1. Contexto Técnico do Repositório
- **Stack:** Flutter `3.41.6` (FVM), Clean Architecture (`lib/features/table_counter/{data,domain,presentation}`), `flutter_bloc`, `dartz` (`Either<Failure?, T>`), `get_it`, `SharedPreferencesService`, `AppLocalizations` (`context.translate`).
- **Módulos / Arquivos Relacionados:**
  - `lib/features/table_counter/domain/entities/table_counter_entity.dart`
  - `lib/features/table_counter/data/models/table_counter_model.dart`
  - `lib/features/table_counter/data/datasources/table_counter_datasource.dart`
  - `lib/features/table_counter/domain/repositories/table_counter_repository.dart`
  - `lib/features/table_counter/domain/usecases/{load,save,reset}_table_counter_usecase.dart`
  - `lib/features/table_counter/presentation/bloc/{table_counter_bloc,table_counter_event,table_counter_state}.dart`
  - `lib/features/table_counter/presentation/ui/screens/table_counter_screen.dart`
  - `lib/features/table_counter/presentation/ui/widgets/{circular_drink_counter_widget,table_summary_card_widget,widgets_export}.dart`
  - `lib/features/shell/presentation/ui/screens/main_shell_screen.dart`
  - `lib/core/services/shared_preferences_service/shared_preferences_service_keys.dart`
  - `lib/core/ui/widgets/{app_currency_text_field,app_circular_counter_button,app_ghost_button}.dart`
  - `assets/lang/pt.json` e `assets/lang/en.json`
  - `test/features/table_counter/**`
- **Dependências / Integrações:** Persistência 100% local via `SharedPreferencesService` (`SharedPreferencesServiceKeys.tableCounterState`), registro de erros via `FirebaseCrashlytics`, localização via `assets/lang/pt.json` e `assets/lang/en.json`.

## 2. Objetivo e Descrição
Atualmente, a segunda aba do aplicativo (**Contador de Mesa**) possui um contador circular principal (`-1` / `+1`) voltado para contar bebidas individuais associadas a um único `Preço Unitário (R$)`, além de campos menores para `Pessoas (qtd)` e `Serviço / Garçom (%)`.

Na prática de bares e restaurantes, quando um grupo sai junto (ex.: 4 pessoas pedem 2 porções e 20 cervejas, somando R$ 450,00 + taxa do garçom), o usuário já possui o **valor total da conta** e precisa dividi-lo rapidamente entre as pessoas da mesa, ajustando a taxa do garçom e visualizando quanto cada pessoa vai pagar.

Esta feature substitui o contador principal atual por um **seletor visual de pessoas na mesa** (com botões `-1` / `+1` e exibição dinâmica de **ícones de pessoa** ilustrando a quantidade de pessoas na mesa), troca o input de preço unitário pelo **valor total da conta**, mantém o ajuste da **porcentagem do garçom** e renomeia a tela/aba para refletir seu real propósito (**Rachar Conta** / **Split Bill**).

## 3. Regras de Negócio
1. **Nome da Tela e da Aba (`nav_table_counter` / `table_counter_title`):**
   - **Recomendação:** Renomear para **Rachar Conta** em português (`pt.json`) e **Split Bill** em inglês (`en.json`).
   - O nome é curto (evita truncamento na `BottomNavigationBar`), segue o tom direto e informal do app em pt-BR ("Calculadora de Bebidas", "Embalagem Livre", "Mais barato") e comunica imediatamente a finalidade da tela.
   - *(Alternativa caso o stakeholder prefira tom mais neutro: **Dividir Conta** / **Split Bill**).*
2. **Widget Principal — Pessoas na Mesa (Substituição do Contador Atual):**
   - O widget principal da tela deixa de contar bebidas/itens e passa a controlar a **quantidade de pessoas na mesa** (`peopleCount`, inteiro, mínimo `1`, máximo sugerido `99`).
   - Deve possuir controles claros de decremento (`-1`, desabilitado quando `peopleCount == 1`) e incremento (`+1`).
   - Deve exibir uma **representação visual com ícones de pessoa** ilustrando a quantidade atual de pessoas na mesa (a cada pessoa adicionada, um novo ícone de pessoa aparece; ao remover, um ícone desaparece).
   - Para manter a legibilidade visual em grupos grandes, quando `peopleCount` ultrapassar o limite visual confortável (ex.: `10` ícones individuais), a UI deve compactar o excedente com um indicador numérico (ex.: `10 ícones + "+N"` ou contador numérico em destaque acompanhado dos ícones).
3. **Input de Valor Total da Conta:**
   - Substituir o campo `Preço Unitário (R$)` pelo campo **Total da Conta (R$)** (`billTotal`, `double >= 0.0`, padrão `0.0`), utilizando `AppCurrencyTextField` com máscara monetária BRL (`R$ 0,00`).
4. **Input de Porcentagem do Garçom (Taxa de Serviço):**
   - Manter o campo numérico decimal **Serviço / Garçom (%)** (`serviceFeePercent`, `double >= 0.0`, padrão `10.0`).
   - Disponibilizar chips de seleção rápida para as porcentagens mais comuns (`0%`, `10%`, `12%`, `15%`), permitindo também digitação de qualquer valor customizado.
5. **Cálculo em Tempo Real:**
   - Todos os valores devem ser recalculados reativamente a cada alteração de `billTotal`, `peopleCount` ou `serviceFeePercent`:
     - **Subtotal (Conta):** `billTotal`
     - **Taxa do Garçom (R$):** `serviceFeeAmount = billTotal * (serviceFeePercent / 100.0)`
     - **Total Geral (com taxa):** `totalAmount = billTotal + serviceFeeAmount`
     - **Valor por Pessoa:** `amountPerPerson = totalAmount / (peopleCount < 1 ? 1 : peopleCount)`
   - O card de resumo deve destacar o **Valor por Pessoa** e exibir o **Total Geral**, além do detalhamento de **Subtotal** e **Taxa do Garçom** quando aplicável.
   - Quando `billTotal == 0`, exibir banner discreto orientando o usuário a informar o valor total da conta para calcular a divisão.
6. **Persistência Local e Retrocompatibilidade:**
   - Persistir `billTotal`, `peopleCount` e `serviceFeePercent` automaticamente no `SharedPreferencesService` (`tableCounterState`).
   - `TableCounterModel.fromMap` deve tratar com segurança dados antigos salvos localmente (sem `billTotal`), evitando exceções de parsing e assumindo `billTotal = 0.0` (ou fallback seguro) se a chave não existir.
   - O botão de reset ("Limpar Conta" / "Resetar") restaura o estado padrão (`billTotal: 0.0`, `peopleCount: 1`, `serviceFeePercent: 10.0`) e exibe feedback via `SnackBarUtils.showSnackBarBlack`.
7. **Acessibilidade, Animações e Internacionalização:**
   - Toda animação de adição/remoção de ícones de pessoa, transição de valores ou exibição de banner deve respeitar `MediaQuery.disableAnimationsOf(context)`.
   - Todas as strings visíveis devem usar `context.translate(...)` com chaves atualizadas em `assets/lang/pt.json` e `assets/lang/en.json`.

## 4. Fora de Escopo (Não fazer nesta task)
- Divisão desigual/customizada por pessoa (ex.: Pessoa A paga X, Pessoa B paga Y) ou seleção individual de itens consumidos por cada pessoa.
- Criação ou gerenciamento de múltiplas contas/mesas simultâneas.
- Integração com API remota, login ou compartilhamento em rede.
- Alterações na aba 1 (`CalculatorScreen`).

## 5. Critérios de Aceite (Testáveis)
- [ ] **CA-01 (Nome da Tela e Aba):** Dado que o usuário abre o app em `pt` ou `en`, quando visualiza a `BottomNavigationBar` e o título da segunda aba, então o rótulo exibido é **"Rachar Conta"** (em `pt`) e **"Split Bill"** (em `en`) — ou o nome aprovado no Checkpoint 1.
- [ ] **CA-02 (Contador Visual de Pessoas — Adicionar e Remover):** Dado que a tela inicia com `1` pessoa, quando o usuário toca em `+1` três vezes, então a quantidade passa para `4`, o botão `-1` fica habilitado e `4` ícones de pessoa são exibidos ilustrando o grupo; ao tocar em `-1` até voltar para `1`, os ícones diminuem para `1` e o botão `-1` fica desabilitado.
- [ ] **CA-03 (Compactação para Muitas Pessoas):** Dado que o usuário adiciona mais pessoas do que o limite visual de ícones individuais (ex.: `> 10`), quando a lista de ícones é renderizada, então não ocorre overflow na tela e o excedente é indicado de forma clara (ex.: badge `+N`).
- [ ] **CA-04 (Cálculo Completo — Caso de Referência do Stakeholder):** Dado que o usuário informa **Total da Conta = R$ 450,00**, seleciona **4 pessoas** e **Taxa do Garçom = 10%**, quando os valores são processados, então o card de resumo exibe em tempo real: Taxa do Garçom `R$ 45,00`, Total Geral `R$ 495,00` e Valor por Pessoa `R$ 123,75`.
- [ ] **CA-05 (Taxa do Garçom — Chips e Valor Customizado):** Dado que a conta está em `R$ 450,00` para `4` pessoas, quando o usuário seleciona o chip `0%` (ou `12%`, `15%`) ou digita um percentual customizado (ex.: `8`), então o Total Geral e o Valor por Pessoa são recalculados imediatamente conforme o percentual informado.
- [ ] **CA-06 (Estado Inicial / Valor Zero):** Dado que `billTotal == 0`, quando o resumo é exibido, então o Total Geral e Valor por Pessoa mostram `R$ 0,00` e uma dica orienta o usuário a preencher o valor total da conta.
- [ ] **CA-07 (Persistência e Retrocompatibilidade):** Dado que o usuário preencheu `R$ 450,00`, `4` pessoas e `10%`, quando fecha e reabre o app (ou recarrega o estado salvo), então os valores permanecem restaurados; e se houver JSON legado sem `billTotal` no `SharedPreferences`, o carregamento não falha.
- [ ] **CA-08 (Reset):** Dado que há valores preenchidos na tela, quando o usuário toca no botão de reset, então `billTotal` volta para `0,00`, `peopleCount` volta para `1`, `serviceFeePercent` volta para `10%`, os ícones voltam para `1` pessoa e uma `SnackBar` de confirmação é exibida.
- [ ] **CA-09 (Acessibilidade e Sem Overflow):** Dado que `MediaQuery.disableAnimationsOf(context)` é `true`, quando o usuário adiciona/remove pessoas ou altera valores, então nenhuma animação bloqueia ou falha, e os testes de widget passam sem erros de overflow.

## 6. Decisões para Alinhar no Checkpoint 1
1. **Nome da tela/aba:** Confirmar entre **Rachar Conta** (recomendado) ou **Dividir Conta** em `pt.json` (e **Split Bill** em `en.json`), além de eventual troca do ícone da aba (`Icons.table_bar` -> `Icons.groups` ou `Icons.payments`).
2. **Remoção do contador de bebidas (`+1` / `unitPrice`):** Confirmar que o contador circular de bebidas e o preço unitário serão totalmente substituídos pelo contador de pessoas + total da conta (sem manter contador de itens nesta tela).
3. **Limite de ícones de pessoa visíveis:** Confirmar o limite máximo de ícones individuais exibidos antes de compactar com `+N` (recomendado: `10` ícones individuais + indicador `+N`).
4. **Chips rápidos de taxa do garçom:** Confirmar a lista de chips rápidos (recomendado: `0%`, `10%`, `12%`, `15%`, mantendo campo editável para qualquer valor).
5. **Edição direta do número de pessoas:** Confirmar se a quantidade de pessoas será controlada apenas pelos botões `-1` / `+1` no widget principal de pessoas (recomendado, mais limpo e direto) ou se também deve manter um campo de texto numérico para digitação direta.

## 7. Histórico de Revisões
| Data | Origem | Alteração |
| :--- | :--- | :--- |
| 2026-12-05 | Inicial | Criação do PRD a partir da inspeção técnica do repositório e solicitação do stakeholder |

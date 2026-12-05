# PRD — BUG-001-table-counter-action: Orientação visual no Contador de Mesa quando contador está zerado

- **Tipo da Task:** BUGFIX
- **Impacto Visual (BUGFIX):** SIM
- **Envolve API:** NÃO

## 1. Contexto Técnico do Repositório
- **Stack:** Flutter `3.41.6` (FVM), Clean Architecture (`lib/features/<feature>/{data,domain,presentation}`), `flutter_bloc`, `dartz` (`Either<Failure?, T>`), `get_it`, `Navigator` + `RoutesList`
- **Módulos / Arquivos Relacionados:**
  - `lib/features/table_counter/domain/entities/table_counter_entity.dart`
  - `lib/features/table_counter/presentation/bloc/table_counter_bloc.dart`
  - `lib/features/table_counter/presentation/ui/screens/table_counter_screen.dart`
  - `lib/features/table_counter/presentation/ui/widgets/circular_drink_counter_widget.dart`
  - `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart`
  - `assets/lang/pt.json`
  - `assets/lang/en.json`
  - `test/features/table_counter/domain/entities/table_counter_entity_test.dart`
  - `test/features/table_counter/presentation/bloc/table_counter_bloc_test.dart`
  - `test/features/table_counter/presentation/ui/table_counter_screen_test.dart`
- **Dependências / Integrações:** `SharedPreferencesService` (persistência local via `TableCounterDatasource`), `AppLocalizations` (`assets/lang/pt.json` e `assets/lang/en.json`). Não utiliza `ApiEndpoints` nem `MockHelper`.

## 2. Objetivo e Descrição
Eliminar a confusão de usabilidade na tela **Contador de Mesa** (`TableCounterScreen`), onde o usuário preenche `Preço Unitário (R$)`, `Pessoas (qtd)` e `Serviço / Garçom (%)` com o contador de consumo em `0`, vê `Total Geral: R$ 0,00` e `Valor por Pessoa: R$ 0,00` e encontra apenas o botão `Resetar Mesa`, interpretando que falta um botão de ação para calcular.

Conforme alinhado com o stakeholder, o cálculo continuará **100% reativo em tempo real** (sem adicionar botão `Calcular`), mantendo `R$ 0,00` enquanto `count == 0`, porém exibindo uma **orientação visual clara** quando o contador estiver zerado (ex.: *"Adicione ao menos 1 item no +1 para calcular"*).

## 3. Regras de Negócio
1. **Cálculo reativo preservado:** Todos os cálculos (`subtotal`, `totalAmount` e `amountPerPerson`) continuam sendo atualizados automaticamente em tempo real via `TableCounterBloc` sempre que houver alteração em `count`, `unitPrice`, `peopleCount` ou `serviceFeePercent`, sem botão `Calcular`.
2. **Regra para contador zerado (`count == 0`):** Enquanto `count == 0`, `subtotal`, `Total Geral` (`totalAmount`) e `Valor por Pessoa` (`amountPerPerson`) devem permanecer `R$ 0,00`.
3. **Orientação visual obrigatória quando `count == 0`:** Quando `table.count == 0`, a UI deve exibir uma mensagem/aviso orientativo claro indicando ao usuário que é necessário adicionar ao menos 1 item no botão `+1` para calcular (ex.: *"Adicione ao menos 1 item no +1 para calcular"*).
4. **Ocultação automática ao incrementar:** Assim que `table.count >= 1`, a mensagem orientativa de contador zerado não deve mais ser exibida (ou deve refletir o estado ativo normal do resumo).
5. **Internacionalização:** Todo texto novo exibido na UI deve utilizar `context.translate(...)` com chaves cadastradas em `assets/lang/pt.json` e `assets/lang/en.json`.

## 4. Fora de Escopo (Não fazer nesta task)
- Adicionar botão explícito de `Calcular` ou alterar o modelo de cálculo reativo para cálculo sob demanda.
- Alterar a fórmula matemática de `TableCounterEntity` (`count == 0` continuar multiplicando por `0`).
- Alterar regras de persistência local (`TableCounterDatasource`) ou outras features (`home`, `calculator`, etc.).

## 5. Relato e Diagnóstico do Bug (BUGFIX)
- **Passos para Reproduzir:**
  1. Abrir o app e navegar para a aba `Contador de Mesa` (`TableCounterScreen`).
  2. Manter o contador circular em `0` (estado inicial ou após reset).
  3. Preencher `Preço Unitário (R$)` (ex.: `450,00`), `Pessoas (qtd)` (ex.: `4`) e `Serviço / Garçom (%)` (ex.: `10`).
  4. Observar o card de resumo e a parte inferior da tela.
- **Comportamento Esperado:** O usuário entende de imediato que o cálculo é automático e depende de adicionar itens no contador (`+1`), visualizando uma orientação clara enquanto `count == 0`.
- **Comportamento Atual:** O card exibe `Total Geral: R$ 0,00` e `Valor por Pessoa: R$ 0,00`, e o único botão visível é `Resetar Mesa`, sem qualquer indicação de que `count == 0` está zerando a multiplicação ou de que basta tocar em `+1`.
- **Ambiente:** Mobile (Android/iOS), persistência local (`SharedPreferences`), tema Light/Dark, locale `pt_BR` / `en_US`.
- **Frequência e Gravidade:** Sempre reproduzível quando `count == 0` / Gravidade Média (impacta compreensão do fluxo principal da aba).
- **Evidências:** Print anexado pelo stakeholder mostrando `count = 0`, `Preço Unitário = 450,00`, `Pessoas = 4`, `Serviço = 10%`, `Total Geral: R$ 0,00`, `Valor por Pessoa: R$ 0,00` e apenas o botão `Resetar Mesa`.
- **Hipótese de Causa Raiz:**
  - `lib/features/table_counter/domain/entities/table_counter_entity.dart:25-34`: `subtotal => count * unitPrice` retorna `0.0` quando `count == 0`, zerando `totalAmount` e `amountPerPerson`.
  - `lib/features/table_counter/presentation/ui/screens/table_counter_screen.dart:114-143` e `lib/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart:37-71`: a UI atualiza em tempo real via `TableCounterBloc`, mas não exibe orientação visual explicando a dependência do `+1` quando `count == 0`, deixando apenas o botão `Resetar Mesa` visível.
- **Plano de Correção:** Adicionar orientação visual clara (com suporte a i18n e temas Light/Dark) na `TableCounterScreen` / `TableSummaryCardWidget` quando `table.count == 0`, mantendo intacta a lógica reativa do `TableCounterBloc` e a fórmula da `TableCounterEntity`.
- **Risco de Regressão:** Fluxo de incremento/decremento (`+1`/`-1`), atualização dos campos `Preço Unitário`, `Pessoas` e `Serviço (%)`, seleção dos chips `0%`/`10%` e ação `Resetar Mesa` na `TableCounterScreen`.

## 6. Critérios de Aceite (Testáveis)
- [ ] **CA-01 (Orientação quando `count == 0`):** Dado que o usuário está na `TableCounterScreen` com `count == 0` (independentemente de `unitPrice`, `peopleCount` e `serviceFeePercent` preenchidos), quando a tela é renderizada, então `Total Geral` exibe `R$ 0,00`, `Valor por Pessoa` exibe `R$ 0,00` e uma mensagem orientativa clara é exibida instruindo a adicionar ao menos `1` item no `+1` para calcular.
- [ ] **CA-02 (Ocultação da orientação e cálculo reativo ao incrementar):** Dado que o usuário preencheu `unitPrice > 0` com `count == 0` e visualiza a orientação, quando toca em `+1`, então `count` passa para `1`, os valores de `Total Geral` e `Valor por Pessoa` são recalculados automaticamente em tempo real e a mensagem orientativa de contador zerado deixa de ser exibida.
- [ ] **CA-03 (Não Reprodução — Retorno ao zero via `-1` ou `Resetar Mesa`):** Dado que `count >= 1`, quando o usuário decrementa até `0` via `-1` ou toca em `Resetar Mesa`, então `Total Geral` e `Valor por Pessoa` voltam a exibir `R$ 0,00` e a orientação visual de contador zerado volta a ser exibida imediatamente.
- [ ] **CA-04 (Não Regressão — Cálculos e Controles Existentes):** Dado que `count >= 1`, quando o usuário altera `Preço Unitário`, `Pessoas`, `Serviço (%)` ou seleciona os chips `0%`/`10%`, então os valores de `Total Geral` e `Valor por Pessoa` continuam sendo recalculados em tempo real conforme `TableCounterEntity`, sem regressão nos testes unitários e de widget existentes.
- [ ] **CA-05 (i18n):** Dado o app nos idiomas `pt` e `en`, quando `count == 0`, então a orientação visual é exibida no idioma correspondente usando `AppLocalizations`.

## 7. Histórico de Revisões
| Data | Origem | Alteração |
| :--- | :--- | :--- |
| 2026-12-04 | Inicial | Criação do PRD após diagnóstico técnico e alinhamento das opções com o stakeholder (Opção C no fluxo e Opção A para `count == 0`) |

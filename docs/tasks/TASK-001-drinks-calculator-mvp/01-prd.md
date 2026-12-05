# PRD — TASK-001-drinks-calculator-mvp: Calculadora de Bebidas (MVP)

- **Tipo da Task:** `NEW_PROJECT`
- **Impacto Visual (BUGFIX):** `N/A`
- **Envolve API:** `SIM`

---

## 1. Contexto Técnico do Repositório
- **Stack:** Flutter `3.41.6` (FVM via `.fvmrc`), Dart SDK `>=3.8.0 <4.0.0`, Clean Architecture (`lib/features/<feature>/{data,domain,presentation}`), `flutter_bloc`, `dartz` (`Either<Failure?, T>`), `get_it`, `provider` (`ThemeProvider`, `LocaleProvider`), `Navigator` + `RoutesList` + `getRoute`.
- **Renomeação & Limpeza do Template:**
  - Renomear o pacote Dart em `pubspec.yaml` de `flutter_template` para `drinks_calculator` (atualizando imports `package:drinks_calculator/...`) e o título da aplicação para `"Calculadora de Bebidas"`.
  - **Remover módulos de exemplo:** `lib/features/login/`, `lib/features/home/`, `lib/features/clients/`, seus respectivos testes em `test/features/{login,home,clients}/`, rotas obsoletas em `lib/core/routes/`, chaves i18n específicas dessas features em `assets/lang/{pt,en}.json` e mocks antigos em `lib/core/helpers/mock_helper.dart`.
  - **Remover dependências/helpers sem uso no MVP:** `firebase_auth`, `SessionHelper` (e referências a `Authorization` por sessão de login), `sqflite`, `cached_network_image`, `flutter_secure_storage` (ou manter apenas o que for necessário à futura camada Firebase/Express caso acordado — por padrão manter `FirebaseCore`, `FirebaseCrashlytics`, `FirebasePerformance`, `ApiService`, `EnvironmentHelper`, `MockHelper`, `SharedPreferencesService`, `AppLocalizations`, `ThemeProvider` e `LocaleProvider`).
  - **Novas dependências previstas para o MVP:** `share_plus` e `path_provider` (para capturar print da tela/card de resultado em PNG e compartilhar via WhatsApp/share nativo), além de `package_info_plus` (ou leitura dinâmica de versão para exibição em **Ajustes**).
- **Módulos / Arquivos Alvo:**
  - `lib/core/` (`app_colors.dart`, `app_themes.dart`, `app_styles.dart`, `ui/widgets/`, `routes/`, `services/apis/api_endpoints.dart`, `services/shared_preferences_service/`, `helpers/mock_helper.dart`, `localization/`)
  - `lib/features/calculator/` (`data`, `domain`, `presentation`)
  - `lib/features/table_counter/` (`data`, `domain`, `presentation`)
  - `lib/features/settings/` (`presentation` + integração com `ThemeProvider` e `LocaleProvider`)
  - `assets/lang/{pt,en}.json`, `assets/icons/beverages/{dark,light}/`
  - `mocks/mock.json` (Mockoon v33, porta `3000`, baseado na estrutura de `mocks/modelo.json`)
  - `test/` (espelhamento completo de `lib/` seguindo `.agents/rules/unittests.md`)

---

## 2. Objetivo e Descrição
Construir o aplicativo **"Calculadora de Bebidas"** a partir do fork limpo do `flutter_template`, oferecendo uma experiência rápida, moderna (temas Dark e Light) e offline-first com cache local para:
1. **Calculadora de Custo-Benefício (SDUI):** comparar rapidamente o preço por mililitro (`R$/ml`) e por litro (`R$/L`) entre diferentes embalagens de **Cerveja**, **Refrigerante**, **Energético** e **Suco**, com carregamento independente por categoria via API REST (Mockoon inicialmente, preparado para Express/Firebase no futuro), suporte a multiplicadores livres (`-` / `+`) para fardos fechados, embalagens customizadas ilimitadas e compartilhamento do resultado como **imagem (print)**.
2. **Contador de Mesa & Racha Conta:** controlar quantidade consumida com feedback háptico (`-1` / `+1`), calcular em tempo real o **Total Geral** e o **Valor por Pessoa** com taxa de serviço/garçom (`%`) e persistir os dados localmente.
3. **Ajustes:** tela dedicada acessada pelo ícone `≡` no topo da Calculadora contendo Tema (Automático/Claro/Escuro), Idioma (`pt_BR`/`en_US`), versão do app e contato do desenvolvedor.

---

## 3. Regras de Negócio

### RN-01 — Arquitetura SDUI, Requisições Independentes e Cache Offline-First (TTL 1 dia)
1. **Desacoplamento por Categoria:**
   - A lista de abas/categorias (`beer`, `soda`, `energy_drink`, `juice`) pode ser obtida via endpoint de índice (`GET /v1/beverages/categories`) ou inicializada com as 4 categorias principais, e **cada categoria possui seu endpoint próprio e independente**:
     - `GET /v1/beverages/categories/beer`
     - `GET /v1/beverages/categories/soda`
     - `GET /v1/beverages/categories/energy_drink`
     - `GET /v1/beverages/categories/juice`
   - A falha ao carregar uma categoria **nunca bloqueia ou interfere** no carregamento/uso das demais categorias.
2. **Política de Cache Local (TTL = 24 horas / 1 dia):**
   - Armazenamento local em `SharedPreferencesService` com chave por categoria (ex.: `sdui_cache_beer`, `sdui_cache_soda`, ...) contendo `{ "cachedAt": "<ISO-8601>", "payload": { ... } }`.
   - **Sem asset JSON estático de fallback:** o fallback em caso de falha de rede é exclusivamente o **cache local**.
   - **Fluxo de leitura:**
     - Se existe cache válido (`now - cachedAt < 24h`) e não for um *refresh* forçado: utiliza imediatamente o cache local sem desperdício de rede.
     - Se não existe cache ou o cache expirou (`>= 24h`) ou o usuário solicitou atualização: dispara a request via `ApiService`.
     - **Sucesso na request:** sempre atualiza o payload e `cachedAt` no cache local antes de retornar os dados.
     - **Erro na request (`TimeoutFailure`, `ServerFailure`, offline):** se existir qualquer cache local salvo (mesmo expirado há mais de 1 dia), retorna os dados do cache local como fallback seguro; somente se **não houver cache local** (primeira execução offline ou dados limpos pelo usuário) a categoria entra em estado de **Erro** com botão de tentar novamente.
3. **Internacionalização via Tokens (i18n):**
   - O JSON retornado pela API/Mockoon retorna **tokens de string** (ex.: `"category_beer"`, `"pkg_litrao_1000"`), e não textos fixos traduzidos.
   - A UI resolve cada token via `context.translate(token)` usando `assets/lang/pt.json` e `assets/lang/en.json` (com fallback seguro para o próprio token caso uma chave nova ainda não exista no bundle).

### RN-02 — Calculadora de Custo-Benefício & Embalagens Customizadas
1. **Catálogo inicial por categoria (conforme Style Guide e escopo MVP):**
   - **Cerveja (`beer`):** Litrão (`1000 ml`), Garrafa (`600 ml`), Latão (`550 ml`), Latão (`473 ml`), Long Neck (`355 ml`), Lata (`350 ml`), Garrafinha (`300 ml`), Latinha (`269 ml`), Shot (`250 ml`).
   - **Refrigerante (`soda`):** Pet (`3000 ml`), Pet (`2500 ml`), Pet (`2000 ml`), Garrafa/Pet (`1500 ml`), Pet (`1000 ml`), Pet (`600 ml`), Lata (`350 ml`), Ks (`290 ml`), Latinha (`220 ml`), Caçulinha (`200 ml`).
   - **Energético (`energy_drink`):** Garrafa (`2000 ml`), Garrafa (`1000 ml`), Latão (`473 ml`), Lata (`355 ml`), Lata Padrão (`269 ml`), Lata Slim (`250 ml`).
   - **Suco (`juice`):** Caixa/Garrafa (`1500 ml`), Caixa/Garrafa (`1000 ml`), Lata/Garrafinha (`330 ml`), Caixinha (`200 ml`).
2. **Inputs de cada embalagem:**
   - **Valor monetário (`R$`):** máscara de moeda BRL (ex.: `0,00`, aceita edição rápida por teclado numérico).
   - **Multiplicador (quantidade no pack):** input numérico livre editável com botões **`-`** e **`+`**, valor padrão **`1`** e mínimo **`1`** (sem dropdown).
3. **Embalagem Customizada ("Embalagem Livre"):**
   - Toda categoria exibe, além dos slots pré-definidos vindos do JSON SDUI, **1 slot customizável fixo** (`? ml` + `R$` + multiplicador padrão `1` com `-`/`+`).
   - O usuário pode clicar em **`+ Adicionar embalagem`** para adicionar **quantos slots customizáveis adicionais desejar** na categoria (e remover slots extras adicionados).
4. **Fórmula de Cálculo e Ranking:**
   - Somente itens válidos entram no ranking: `price > 0`, `volumeMl > 0` e `multiplier >= 1`. Itens vazios/zerados são ignorados.
   - Se menos de 1 (ou, idealmente, 0) item válido estiver preenchido ao clicar em **Calcular**, exibir feedback claro ao usuário (`SnackbarUtils` / mensagem de validação). (Com 1 item válido já exibe o custo/ml e custo/L; com 2+ realiza comparação percentual).
   - **Volume total do item:** `totalVolumeMl = volumeMl * multiplier`.
   - **Preço por ml:** `pricePerMl = price / totalVolumeMl` (exibido com 3 ou 4 casas decimais conforme necessidade, ex.: `R$ 0,008 por ml`).
   - **Preço por Litro:** `pricePerLiter = pricePerMl * 1000` (ex.: `R$ 8,00 por Litro`).
   - **Ordenação:** crescente por `pricePerMl` (empates preservam ordem ou exibem `+ 0,00%`).
   - **Destaque e Diferença Percentual:**
     - 1ª colocada recebe destaque visual com badge **"Mais barato"**.
     - Demais colocadas (`i > 0`) exibem o percentual a mais em relação à 1ª:
       `percentMore = ((item.pricePerMl - best.pricePerMl) / best.pricePerMl) * 100` (formatado como `+ 13,33%`).
5. **Ações da Calculadora e Resultado:**
   - **Limpar:** zera preços, volumes customizados e restaura multiplicadores para `1` apenas na categoria ativa (mantendo os slots extras ou restaurando para 1 slot livre conforme UX).
   - **Compartilhar Resultado (Imagem):** captura uma imagem PNG de alta legibilidade da área de resultado (`RepaintBoundary` -> `ui.Image` -> arquivo temporário via `path_provider`) e abre a folha de compartilhamento nativa (`share_plus`) para envio rápido no WhatsApp ou outros apps.
   - **Refazer Cálculo:** fecha a tela/modal de resultado preservando os valores digitados para ajuste rápido.

### RN-03 — Contador de Mesa & Racha Conta
1. **Navegação:** ocupa a **2ª e última aba** da `BottomNavigationBar` (`Calculadora` | `Contador de Mesa`). A aba `Ajustes` **não** fica na `BottomNavigationBar`.
2. **Controles e Feedback:**
   - Display circular central exibindo a quantidade atual (`int >= 0`).
   - Botões grandes **`-1`** (vermelho `#F44336`, não permite baixar de `0`) e **`+1`** (verde `#10B981`), ambos disparando feedback háptico (`HapticFeedback`).
3. **Campos e Cálculos Reativos:**
   - **Valor unitário (`R$`):** máscara BRL (padrão `0,00`).
   - **Quantidade de pessoas:** inteiro `>= 1` (padrão `1`).
   - **Taxa de serviço / garçom (`%`):** numérico, **padrão `10%`** (com atalhos rápidos para `0%` e `10%` ou edição livre `>= 0`).
   - **Fórmulas em tempo real:**
     - `subtotal = count * unitPrice`
     - `totalAmount = subtotal * (1 + serviceFeePercent / 100)`
     - `amountPerPerson = totalAmount / peopleCount`
4. **Reset e Persistência:**
   - **Resetar Mesa:** zera o contador (`0`) e restaura padrões (`serviceFeePercent = 10%`, mantendo ou zerando preço/pessoas conforme UX — definido claramente para zera contador/preço e voltar `peopleCount = 1`, `serviceFeePercent = 10%`).
   - **Persistência Local:** toda alteração no estado da mesa é salva no `SharedPreferencesService` e restaurada automaticamente ao reabrir o app.

### RN-04 — Ajustes & Acesso via Menu (`≡`)
1. Acessado exclusivamente pelo ícone **`≡`** no cabeçalho da tela da Calculadora (removido da `BottomNavigationBar`).
2. Exibe:
   - Seletor de **Tema** (`ThemeSelectorWidget` — Automático, Claro, Escuro).
   - Seletor de **Idioma** (`LocaleSelector` — `pt_BR`, `en_US`).
   - **Versão do App** (ex.: `0.1.0+1` lida via `package_info_plus`).
   - **Contato do Desenvolvedor:** `Carlos André Couto` — `carlosandrecouto@live.com` (com ação de copiar/abrir e-mail se desejado).
   - Opcional em build debug: atalho para visualização interna do Style Guide de widgets.

### RN-05 — Design System, Style Guide em Widgets e Recorte de Ícones PNG
1. **Paleta de Cores (`AppColors` & `appThemeData`):**
   - **Principal / Fundo Dark:** `#0A192F` (superfícies/cards elevados em navy escuro, ex.: `#112240` / `#172A46`).
   - **Destaque / Acento (Primary CTA):** `#10B981` (verde esmeralda).
   - **Secundário:** `#F2A900` (âmbar/dourado).
   - **Apoio / Alerta / Negativo:** `#F44336` (vermelho).
   - **Suporte:** `#5B3A29` (marrom).
   - **Neutral:** `#FFFFF1` / `#FFFFFF` (claro/off-white).
   - **Tema Light (`MonLight`):** fundo claro (`#F1F5F9` / `#F8FAFC`), cards brancos `#FFFFFF`, textos e títulos em `#0A192F`, mantendo os acentos `#10B981`, `#F2A900`, `#F44336` e `#5B3A29`.
2. **Biblioteca de Widgets Reutilizáveis (`lib/core/ui/widgets/`):**
   - Criar componentes compartilhados seguindo o Style Guide enviado (Primary Button, Secondary Button, Ghost Button, Icon Share Button, Circular Counter Button `-1`/`+1`, Status/Percent Badge Pill, Currency TextField, Multiplier Stepper `-`/`+`, Beverage Package Card, Error/Empty/Loading States).
3. **Ícones PNG das Bebidas (Dark & Light):**
   - Recortar os ícones individuais a partir das imagens de Style Guide fornecidas (versão Dark e versão Light) e salvá-los em `assets/icons/beverages/dark/*.png` e `assets/icons/beverages/light/*.png` com transparência limpa e declaração no `pubspec.yaml`.

---

## 4. Contratos de Entidades, JSON SDUI e Mockoon

### 4.1 Contrato JSON SDUI por Categoria (Exemplo: `GET /v1/beverages/categories/beer`)
```json
{
  "categoryId": "beer",
  "titleKey": "category_beer",
  "order": 1,
  "allowCustomPackages": true,
  "defaultCustomSlots": 1,
  "updatedAt": "2026-12-04T12:00:00Z",
  "packages": [
    {
      "id": "beer_litrao_1000",
      "nameKey": "pkg_litrao",
      "volumeMl": 1000,
      "iconKey": "beer_litrao",
      "defaultMultiplier": 1,
      "order": 1
    },
    {
      "id": "beer_garrafa_600",
      "nameKey": "pkg_garrafa",
      "volumeMl": 600,
      "iconKey": "beer_garrafa",
      "defaultMultiplier": 1,
      "order": 2
    }
  ]
}
```
> *Nota:* Para `GET /v1/beverages/categories`, o retorno lista as 4 categorias (`id`, `titleKey`, `endpoint`, `order`) ou o app pode disparar em paralelo as 4 requests configuradas em `ApiEndpoints`. Os detalhes exatos dos payloads e status de erro serão validados com `curl` contra o Mockoon na **Fase 1B (`01b-api-contract.md`)**.

### 4.2 Entidades de Domínio Previstas
- **`BeverageCategoryEntity` (`Equatable`):** `id`, `titleKey`, `order`, `allowCustomPackages`, `defaultCustomSlots`, `packages` (`List<BeveragePackageEntity>`).
- **`BeveragePackageEntity` (`Equatable`):** `id`, `nameKey`, `volumeMl`, `iconKey`, `defaultMultiplier`, `order`, `isCustom`.
- **`PackageInputEntity` (`Equatable`):** `package`, `price` (`double`), `multiplier` (`int`), `customVolumeMl` (`int?`).
- **`ComparisonResultItemEntity` (`Equatable`):** `packageName`, `volumeMl`, `multiplier`, `totalPrice`, `totalVolumeMl`, `pricePerMl`, `pricePerLiter`, `percentageMore` (`double`), `isCheapest` (`bool`), `rankPosition` (`int`).
- **`TableCounterEntity` (`Equatable`):** `count` (`int`), `unitPrice` (`double`), `peopleCount` (`int`), `serviceFeePercent` (`double`), getters derivados `subtotal`, `totalAmount`, `amountPerPerson`.

### 4.3 Endpoints Mockoon (`mocks/mock.json`)
Seguindo a estrutura de `mocks/modelo.json` (`lastMigration: 33`, `port: 3000`, `cors: true`, `routes`, `rootChildren`):
- `GET /v1/beverages/categories` — Lista metadados e ordem das categorias (`beer`, `soda`, `energy_drink`, `juice`).
- `GET /v1/beverages/categories/beer` — Schema SDUI completo da categoria Cerveja (9 embalagens).
- `GET /v1/beverages/categories/soda` — Schema SDUI completo da categoria Refrigerante (10 embalagens).
- `GET /v1/beverages/categories/energy_drink` — Schema SDUI completo da categoria Energético (6 embalagens).
- `GET /v1/beverages/categories/juice` — Schema SDUI completo da categoria Suco (4 embalagens).

---

## 5. Fora de Escopo (Não fazer nesta task)
- Backend real em Express/Firebase Functions ou leitura ao vivo do Firebase Remote Config (serão integrados em etapa futura mantendo o mesmo contrato JSON).
- Autenticação de usuário / tela de login / criação de conta.
- Histórico persistido de comparações antigas ou banco relacional `sqflite`.
- Integração direta com API oficial de WhatsApp (compartilhamento usa a folha nativa do sistema via imagem PNG).

---

## 6. Plano de Testes (Obrigatório — `.agents/rules/unittests.md`)
Meta mínima de **>= 90% de cobertura LCOV** no escopo alterado:
1. **Camada Domain (Unitários):**
   - `Entities`: verificação de tipos, `props` e igualdade via `HelpersTestUtils.testObjectEquality`.
   - `CalculateBestValueUseCase`: ordenação crescente por `R$/ml`, cálculo de fardo com multiplicador (`volume * multiplier`), cálculo de `pricePerLiter`, percentual `+X%` sobre o 1º colocado, exclusão de itens com preço `<= 0` ou volume customizado `<= 0`, empate de preços e lista vazia/insuficiente.
   - `GetCategoryCatalogUseCase` & `TableCounterUseCases`: fluxos `Right(...)` e `Left(Failure)` mockando os `Repository` correspondentes com `Mocktail`.
2. **Camada Data (Unitários):**
   - `Models` (`fromMap` / `toMap` para cache): parsing válido, coerções seguras de `num`/`int`/`String`, valores ausentes.
   - `BeverageCatalogDataSource`: sucesso via `ApiServiceMock` com gravação no `SharedPreferencesService` mock; retorno direto de cache válido (< 24h); renovação de cache expirado (>= 24h); fallback para cache local em erro (`errorTimeout`, `errorStatusCode`, `errorGeneric`); retorno `Left(...)` quando há erro de rede e **não há** cache local; independência entre categorias; registro de erros de parser no `FirebaseCrashlyticsMock`.
   - `TableCounterLocalDataSource`: leitura/escrita/reset no `SharedPreferencesService`.
3. **Camada Presentation (`bloc_test` + Widget Tests):**
   - `CalculatorBloc`: carregamento independente por categoria, atualização de preço/multiplicador/volume customizado, adição/remoção de slots livres ilimitados, limpeza da aba atual, cálculo e emissão de estado de ranking, isolamento de erro em uma única aba.
   - `TableCounterBloc`: incremento/decremento com trava em `0`, atualização de valor unitário/pessoas/taxa %, cálculo reativo de total e valor por pessoa, reset e restauração do cache.
   - **Widget Tests:** fluxo principal da Calculadora (seleção de abas, preenchimento de preço + stepper `-`/`+`, adição de embalagem livre, cálculo e renderização do Ranking com badge `"Mais barato"` e percentuais), fluxo do Contador de Mesa (`+1`/`-1`, inputs reativos, reset), troca de tema/idioma na tela de Ajustes e validação do Style Guide.

---

## 7. Critérios de Aceite (Testáveis)
- [ ] **CA-01 (Limpeza & Identidade):** Projeto sem referências às features `login`, `home` e `clients`, pacote renomeado para `drinks_calculator`, iniciando diretamente na tela principal com as 2 abas (`Calculadora` e `Contador de Mesa`) e menu `≡` para `Ajustes`.
- [ ] **CA-02 (Mockoon & SDUI Independente):** `mocks/mock.json` válido no formato Mockoon v33 servindo as rotas independentes de cada categoria com tokens de i18n; erro em uma categoria exibe estado de erro com retry apenas nela, sem impactar as outras abas.
- [ ] **CA-03 (Cache Offline-First 24h):** Dado cache válido (< 24h), a categoria carrega offline sem erro; após request bem-sucedida, o cache é atualizado; em falha de rede com cache prévio (mesmo expirado), o cache é exibido; sem cache prévio e com falha de rede, exibe erro com botão de retry.
- [ ] **CA-04 (i18n Completo):** Todos os textos e tokens SDUI são resolvidos em `pt_BR` e `en_US` via `assets/lang/{pt,en}.json`.
- [ ] **CA-05 (Cálculo & Embalagem Livre):** Inputs com máscara BRL, stepper livre `-`/`+` (padrão `1`), 1 slot customizável fixo + botão para adicionar slots extras ilimitados; resultado ordenado por menor `R$/ml`, 1º com badge `"Mais barato"`, demais com `+X,XX%` e `R$/L` em todos os itens válidos.
- [ ] **CA-06 (Compartilhar Imagem):** Acionar **Compartilhar Resultado** gera imagem PNG do resultado e aciona o share nativo do SO.
- [ ] **CA-07 (Contador de Mesa):** Botões `-1`/`+1` com feedback háptico, trava em `0`, taxa padrão `10%`, cálculo reativo em tempo real e persistência local ao reabrir o app.
- [ ] **CA-08 (Ajustes & Style Guide):** Menu `≡` abre Ajustes com Tema (Light/Dark), Idioma (`pt_BR`/`en_US`), versão do app e contato (`Carlos André Couto` / `carlosandrecouto@live.com`); widgets reutilizáveis em `lib/core/ui/widgets/` e ícones PNG recortados para dark/light nos assets.
- [ ] **CA-09 (Qualidade & CI):** `fvm dart format --output=none --set-exit-if-changed .`, `fvm flutter analyze --fatal-infos --fatal-warnings` e `fvm flutter test --coverage` (>= 90% no escopo) passam sem falhas.

---

## 8. Histórico de Revisões
| Data | Origem | Alteração |
| :--- | :--- | :--- |
| 2026-12-04 | Inicial | Criação do PRD após inspeção do repositório e alinhamento completo com stakeholder |

# Flutter Template Base

Este repositório é um **Template de Arquitetura** para aceleração e padronização no desenvolvimento de novos aplicativos Flutter. Além de um template funcional, este projeto serve como portfólio onde aplico as melhores práticas de Engenharia de Software focadas no desenvolvimento Mobile, orientadas a escalabilidade, manutenibilidade e modularidade.

## Tecnologias e Padrões Principais

- **Clean Architecture:** Separação estrita em camadas (Domain, Data, Presentation) com UseCases.
- **BLoC (Business Logic Component):** Gerenciamento de estado reativo e previsível.
- **Service Locator (get_it):** Injeção de dependência elegante e prática.
- **Functional Programming (dartz):** Tratamento de erros via Either eOption.
- **FVM (Flutter Version Manager):** Garantia de consistência da versão do Flutter.
- **Environment Configuration (.env):** Gerenciamento de variáveis sensíveis e chaveamento Prod/Dev.
- **Sistema Centralizado de Mocks:** Desenvolvimento offline sem dependência de APIs.
- **Integração com IA (Antigravity):** Regras de arquitetura e Workflows acoplados ao projeto.
- ** flutter_secure_storage:** Armazenamento seguro de dados sensíveis.
- **sqflite:** Banco de dados local SQLite.
- **Provider:** Auxilia o BLoC para provimento de estado global.
- **cached_network_image:** Cache de imagens para performance.

---

## Design do Sistema & Arquitetura

O projeto adota Clean Architecture com UseCases e Repository Pattern isolando regras de negócio do UI e pacotes externos. Cada funcionalidade é um módulo em `lib/features/`:

```text
lib/
 ├─ core/                      # Infraestrutura
 │   ├─ entities/              # Entidades genéricas (ApiResponse)
 │   ├─ enums/                 # Enums globais
 │   ├─ errors/                # Failures (ServerFailure, TimeoutFailure, SessionExpiredFailure)
 │   ├─ helpers/               # EnvironmentHelper, SessionHelper, MockHelper, SecureStorageHelper
 │   ├─ localization/         # i18n com Flutter ARB
 │   ├─ providers/            # LocaleProvider, ThemeProvider
 │   ├─ routes/               # Sistema de rotas centralizado
 │   ├─ services/             # ApiService, ApiRequest
 │   ├─ ui/constants/         # AppColors, AppThemes, AppStyles, ThemeExtensions
 │   ├─ usecases/              # UseCase base abstrato
 │   ├─ widgets/              # Componentes reuseáveis (LocaleSelector)
 │   └─ utils/                # SnackbarUtils, LoadUtils
 └─ features/
     └─ [feature]/
         ├─ domain/            # UseCases, Entities, Repositories
         ├─ data/             # Models, DataSources
         └─ presentation/    # BLoC, Pages, Widgets
```

### Padrões Implementados

- **Export Barrels (*_export.dart):** Organización de imports
- **UseCase Pattern:** Abstracts com método call e Either
- **Factory Constructors:**fromMap/fromJson nos Models
- **Repository Pattern:**Interface no domain, implementação no data
- **Error Handling:**Failure classes com Either
- **Dependency Injection:**get_it com registering de factories e singletons
- **Theme Engine Dinâmico:** Gerenciamento de temas (Light/Dark/System) utilizando `ThemeData`, `AppColors` e propriedades tipadas customizadas via `ThemeExtension` (`TextColors`, `BackgroundExtensionColors`) do Flutter.

---

## Configurações Iniciais e Instalação

### 1. Flutter Version Manager (FVM)

Este projeto utiliza FVM para travar a versão do SDK. Requer `fvm` instalado globalmente.

```bash
fvm install
fvm flutter pub get
```

### 2. Variáveis de Ambiente (.env)

Copie `.env.example` ou crie `.env`:

```text
BASE_URL=https://api.exemplo.com.br/v1
USE_MOCK=true
```

### 3. Firebase

Este projeto utiliza **Firebase Auth** e **Crashlytics**. Arquivos de configuração **não são commitados**.

Para configurar:
1. Crie projeto no [Console Firebase](https://console.firebase.google.com/)
2. Adicione apps Android/iOS com Package Names adequados
3. Baixe e place os arquivos:
   - **Android:** `android/app/google-services.json`
   - **iOS:** `ios/Runner/GoogleService-Info.plist`
4. Registre SHA-1 se usar Google Sign-In

---

## Sistema de Mocks (Desenvolvimento Offline)

O `MockHelper` intercepta requisições quando `USE_MOCK=true`:

- **Ativação:** `USE_MOCK=true` no `.env`
- **Como funciona:** DataSource checa `EnvironmentHelper.instance.useMock` e retorna dados do MockHelper
- **Como adicionar:** Adicione JSON na classe MockHelper associada ao endpoint

---

## 🧪 Estratégia de Testes Unitários Padronizada

O projeto adota uma arquitetura de testes robusta e limpa baseada em **Mocktail** e no padrão **AAA (Arrange, Act, Assert)**, focando em testar a responsabilidade certa no lugar certo para evitar sobre-engenharia:

- **DataSources (Integração & Tratamento):** Testam a integração com serviços e payloads de rede. Utilizam stubs centralizados (`ApiServiceMock.setupCall`, `FirebaseAuthHelperMock` e `FirebaseCrashlyticsMock`), validando o mapeamento exato e cobrindo rigorosamente **5 cenários obrigatórios** (Sucesso, Erro de Parser/JSON nulo, Timeout/Conexão, Sessão Expirada e Erros Genéricos).
- **Models (Parsing & Conversão):** Validam a corretude do parse de dados externos (JSON/Map) para objetos Dart, certificando-se de herdar da Entidade e checando tipagem de atributos (`Check type and if not null`) e valores mapeados (`Check returned data`).
- **Entities (Contratos de Dados):** Focadas puramente na validação de tipos de dados de negócio expostos (`Check type`) e na igualdade de valor estrutural (`Equatable`).
- **UseCases (Regras de Fluxo):** Mocks diretos do `Repository` via Mocktail para verificar as decisões de fluxo de negócio básicas (Sucesso e Erro), sem duplicar a complexidade de rede e parser.

---

## 🤖 Automação e IA (Agentes)

Este projeto é pré-configurado de fábrica para agentes inteligentes baseados em LLMs (como o **DeepMind Antigravity**) e assistentes de código, fornecendo diretrizes explícitas para garantir consistência arquitetural:

- **`.agents/rules/`:** Regras obrigatórias injetadas no contexto do agente cobrindo especificações de Design System, padrões de código, documentação de APIs e arquitetura de testes (`unittests.md`).
- **`.agents/workflows/`:** Rotinas estruturadas automatizadas invocáveis no chat através de *slash commands*:
  - `/check_dependencies` - Audita e lista versões do `pubspec.yaml`.
  - `/flutter_clean_full` - Executa a limpeza profunda de caches locais, pods e resolve pacotes.
  - `/prepare_build_release` - Guia interativo para bumps de versão e builds nativas.
  - `/validate_requirements` - Reflete e previne a criação de código complexo redundante.
  - `/generate_datasource_test` `[NOVO]` - Gera o teste unitário completo de DataSource cobrindo os 5 cenários padrão do Mocktail.
  - `/generate_model_test` `[NOVO]` - Gera o teste unitário de Model com fixtures de JSON e validações de tipos/dados.
  - `/generate_entity_test` `[NOVO]` - Gera o esqueleto de teste de tipo e integridade de Entity.
  - `/generate_usecase_test` `[NOVO]` - Gera o teste do fluxo de negócio do UseCase mockando a interface do repositório.
  - `/verify_ci` `[NOVO]` - Pipeline local que valida formatação (`dart format`), linter (`flutter analyze`) e testes (`flutter test`) antes do envio.

---

Feito com extrema atenção aos detalhes para construção de projetos altamente profissionais, rápidos e escaláveis. Bom desenvolvimento!
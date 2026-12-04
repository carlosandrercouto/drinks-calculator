---
name: consultar-documentacao-modulo
description: >-
  Busca contexto documentado de uma feature (`home`, `login`, `clients`) ou do
  `core` em `flutter_template` antes de vasculhar o codigo. Use quando pedir
  "busque informacoes sobre a feature", "consulte a documentacao do modulo",
  "entenda a feature X", "qual endpoint ou rota essa feature usa", ou precisar
  de contexto arquitetural documentado para implementar, revisar ou explicar algo.
argument-hint: "Informe a feature (home, login, clients) ou core e a duvida"
user-invocable: true
---

# Consultar Documentação de Feature/Módulo (`flutter_template`)

## Objetivo

Recuperar contexto confiável sobre `core` ou uma feature (`home`, `login`, `clients`, etc.) a partir da documentação gerada em `<docsRoot>` (ou `README.md` + `.agents/rules/`), evitando exploração ampla desnecessária do código.

Esta skill é exclusivamente de **consulta**: não altera código, documentação ou configurações.

## Fonte de verdade e prioridade

Procure `<docsRoot>` (por padrão `docs/`, caso já exista no projeto, ou caminho informado pelo usuário):

1. **Catálogo e fichas técnicas de IA (`<docsRoot>/ia-conhecimento/`):**
   - `<docsRoot>/ia-conhecimento/flutter-template-catalog.md`
   - `<docsRoot>/ia-conhecimento/<slug>.md` e `<docsRoot>/ia-conhecimento/README.md`
2. **Documentação do repositório:**
   - `README.md` na raiz e `.agents/rules/` (`general.md`, `architecture-flutter.md`, `design-system.md`, `unittests.md`)
3. **Documentação HTML humana (`<docsRoot>/doc-modulos/`):**
   - `<docsRoot>/doc-modulos/<feature>.html` e `core.html` (tabelas de contrato, fluxos e links).
4. **Código e testes (`lib/` e `test/`):**
   - consulte pontualmente quando a documentação ainda não existir (como ocorre antes da primeira execução de `assimilar-conhecimento-documentacao`) ou para confirmar um símbolo exato:
     - Endpoints: `lib/core/services/apis/api_endpoints.dart` e `lib/core/helpers/mock_helper.dart`
     - Rotas: `lib/core/routes/routes_list.dart` e `lib/core/routes/routes.dart`
     - DI global e providers: `lib/main.dart`
     - Feature alvo: `lib/features/<feature>/{domain,data,presentation}/` e `test/features/<feature>/`

## Fluxo de consulta

1. Entenda o alvo (`core`, `home`, `login`, `clients`, etc.) e o tipo de dúvida (arquitetura, `ApiEndpoints`, `RoutesList`, `Bloc`/`Event`/`State`, `UseCase`, `DataSource`, `Model.fromMap`, `ThemeExtension`, testes).
2. Leia primeiro `<docsRoot>/.docstate.json` e `<docsRoot>/ia-conhecimento/` (se `<docsRoot>` existir).
3. Confirme somente o necessário nos arquivos diretos de `lib/` e `test/`.
4. Responda em português separando com rastreabilidade:
   - **Documentado:** fatos vindos de docs/README/rules.
   - **Confirmado no código:** fatos lidos diretamente em `lib/` ou `test/` (com links clicáveis).
   - **Não documentado:** lacunas que podem ser registradas depois via `assimilar-conhecimento-documentacao`.
   - **Impacto para a tarefa:** como orientar a implementação ou revisão.

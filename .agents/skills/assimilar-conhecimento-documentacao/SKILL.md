---
name: assimilar-conhecimento-documentacao
description: >-
  Le o repositorio `flutter_template`, uma feature em `lib/features/<feature>/`,
  ou `lib/core/` (ou assimila descobertas tecnicas no chat) e sincroniza documentacao
  em dois formatos: HTML em linguagem humana para consultas rapidas (navegavel) e
  Markdown tecnico (.md) para IA consultar. Use quando pedirem: "documenta a feature X",
  "assimile o conhecimento", "atualize a documentacao", "registre essa descoberta
  tecnica", "sincronize docs", "consolide a doc", "gera a documentacao completa".
argument-hint: "Descreva a feature (home, login, clients, core) ou descoberta tecnica e o escopo (pontual, incremental ou completo)"
user-invocable: true
---

# Assimilar conhecimento e documentação (`flutter_template`)

## Objetivo

Ler `flutter_template` (módulo/feature ou descoberta técnica da conversa) e transformar esse entendimento em documentação persistente em **dois canais complementares**:

- **HTML em linguagem humana** para leitura e consulta rápida de devs e stakeholders.
- **Markdown técnico (`.md`) para IA** com contratos, arquitetura e evidências reais para consulta de agentes.

> Vale `trabalho-seguro`. Atua apenas sobre arquivos de documentação (`<docsRoot>`): não altera código em `lib/` ou `test/` e nunca faz commit sem permissão explícita.

## Modos de execução

1. **Modo pontual / Escopo direcionado (padrão):** documenta uma feature (`home`, `login`, `clients`), área de `lib/core/` ou descoberta técnica específica (contrato de `ApiEndpoints`, fluxo de `Bloc`, erro/retry, decisão de arquitetura).
2. **Modo incremental por baseline:** usa `<docsRoot>/.docstate.json` (ver `references/baseline-git.md`) e processa apenas `BASE..HEAD` em `lib/features/` e `lib/core/`.
3. **Modo varredura completa:** mapeia todas as features em `lib/features/` + `lib/core/`, reconcilia índices e grava `.docstate.json`.

## Destino `<docsRoot>`

Atualmente o repositório não possui uma pasta `docs/` versionada (apenas `README.md` na raiz). Caso o usuário não tenha informado `<docsRoot>` (ex.: `docs/` ou caminho externo), **pergunte antes de criar diretórios novos no repositório**.

## Formatos obrigatórios de saída

### A) HTML em linguagem humana (`<docsRoot>/doc-modulos/`)
- `<docsRoot>/index.html`: hub principal da documentação.
- `<docsRoot>/doc-modulos/index.html`: visão geral de `core` e das features (`home`, `login`, `clients`, etc.).
- `<docsRoot>/doc-modulos/<feature>.html`: página da feature com âncoras (`#arquitetura`, `#fluxos`, `#contratos`, `#estados-bloc`, `#testes`) e tabelas de contratos (`ApiEndpoints`, `RoutesList`, `Model.fromMap`).

### B) Markdown técnico para IA (`<docsRoot>/ia-conhecimento/<slug>.md`)
- Para varredura completa, mantenha também `<docsRoot>/ia-conhecimento/flutter-template-catalog.md` e `<docsRoot>/ia-conhecimento/README.md`.
- Estrutura mínima do `.md`:

```md
# <título técnico>

## Metadados
- projeto: flutter_template
- escopo: <core | feature>
- feature: <home | login | clients | ...>
- fonte: <caminhos reais em lib/>
- commit_range:
- atualizado_em:

## Resumo executivo

## Arquitetura e Estrutura
- BLoC / Events / States e Providers envolvidos
- mapa de arquivos, classes e símbolos principais
- dependências internas (`lib/core/`) e externas

## Evidências
- arquivos e símbolos relevantes
- testes espelhados em `test/`

## Contratos técnicos
- `ApiEndpoints` / `MockHelper` / payloads e `fromMap`
- `RoutesList` / navegação e argumentos
- `FirebaseCrashlytics` / `dart:developer` `log()`
- `Failures` (`TimeoutFailure`, `SessionExpiredFailure`, `ServerFailure`)

## Fluxos e Regras de Negócio

## Impacto, limites e dívidas técnicas

## Relações
- docs humanas relacionadas (`../doc-modulos/<feature>.html`)
- conhecimentos dependentes
```

## Regras duras

- **Dois formatos sempre**: HTML humano (`doc-modulos/`) + Markdown técnico (`ia-conhecimento/`).
- **Sem inventar**: toda afirmação precisa de evidência verificável em `lib/`, `test/` ou histórico `git` (somente leitura).
- **Sem segredos**: nunca registrar chaves/valores de `.env`, `google-services.json`, `GoogleService-Info.plist` ou `firebase_options.dart`.
- **Sem tocar código de produção** e **sem commit sem permissão**.

## Referências

- `references/baseline-git.md` — `.docstate.json` adaptado para `lib/features/` e `lib/core/`.
- `references/indice-hub.md` — estrutura e sincronização de hubs HTML e catálogo de IA.

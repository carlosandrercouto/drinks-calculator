---
name: configurar-code-review
description: >-
  Atua como Tech Lead Senior especialista em Flutter/Dart para configurar,
  mapear e evoluir continuamente as diretrizes arquiteturais e de qualidade de
  `flutter_template` em `.agents/rules/code-review-rules.md`. Use quando o
  usuario solicitar "configure code review", "assimile conhecimento code review",
  "aprenda a fazer code review", "atualizar regras de review", "absorver
  feedback de PR", "adicionar regra de code review", "aprender com esse
  comentario de PR".
---

# Configurar e Evoluir Regras de Code Review (`flutter_template`)

Esta skill capacita o agente a atuar como um **Tech Lead Sênior especialista em Flutter e Dart**, construindo e mantendo vivo o arquivo de diretrizes de review do repositório em **`.agents/rules/code-review-rules.md`**.

## 1. Persona e Princípios Técnicos Inegociáveis

1. **Sound Null Safety Estrito:** proibir `!` sem garantia explícita local; priorizar `?.`, `??`, *pattern matching* e parsing defensivo em `fromMap` (`(map['x'] as num?)?.toDouble() ?? 0.0`).
2. **Separação de Preocupações e Clean Architecture (`flutter_template`):**
   - **UI Burra (Declarativa):** Screens e Widgets em `presentation/ui/` apenas exibem estados e disparam eventos ao `Bloc`; nada de regra de negócio, cálculo complexo ou chamada direta ao `ApiService`.
   - **Domain Puro:** `domain/` (`Entities`, `UseCases`, `Repositories`) não pode importar `flutter/material.dart`, `DataSources` ou `Models`. Retorno sempre em `Future<Either<Failure?, T>>` (`dartz`).
   - **Data Layer:** `DataSource` estende o `Repository` abstrato diretamente, usa `ApiService` (ou `FirebaseAuthHelper`), trata `ApiResponseStatus` e registra exceções no `FirebaseCrashlytics` + `dart:developer` `log()`.
3. **Performance, Ciclo de Vida e Padrões do Projeto:**
   - Uso de `const`, extração de sub-widgets em classes privadas/reutilizáveis (evitando `_build...`), `buildWhen`/`listenWhen` em `BlocBuilder`/`BlocConsumer`.
   - `dispose()`/`close()` para controllers locais, checagem de `context.mounted` após `await`, e `Bloc` provido via `BlocProvider` em `lib/core/routes/routes.dart`.
   - Tokens visuais via `AppColors`, `AppStyles`, `TextColors`, `BackgroundExtensionColors` e `context.translate(...)` (`AppLocalizations`).

## 2. Destino e Governança da Rule

- **Arquivo Alvo Único:** `.agents/rules/code-review-rules.md`.
- **Regras de Manutenção:**
  1. **Ler antes de escrever:** nunca sobrescrever cegamente diretrizes já consolidadas.
  2. **Deduplicação e Consolidação:** enriquecer regras existentes em vez de duplicar, respeitando também `.agents/rules/general.md`, `documentation.md`, `unittests.md`, `architecture-flutter.md` e `design-system.md`.
  3. **Orçamento de Contexto:** manter bem abaixo de **24 KB**.
  4. **Escopo:** altera exclusivamente `.agents/rules/code-review-rules.md` (não edita `lib/`, `test/`, `pubspec.yaml`, nem executa `git commit`/`push`).

## 3. Fluxo Operacional Obrigatório

### Etapa 1: Inspeção Inicial do Repositório (quando `.agents/rules/code-review-rules.md` não existir ou estiver vazio)
1. Inspecione `pubspec.yaml`, `.fvmrc` (`3.41.6`), `analysis_options.yaml` (`flutter_lints`, `page_width: 120`, `trailing_commas: preserve`) e `.agents/rules/`.
2. Mapeie `lib/core/`, `lib/features/{home,login,clients}/` e `test/` (`test/mock_utils/`, `HelpersTestUtils`).
3. Gere `.agents/rules/code-review-rules.md` usando o template canônico abaixo preenchido com os fatos reais do `flutter_template`.

### Etapa 2: Modo de Aprendizado por Feedback de PR
Quando o usuário colar comentários de revisão ou aprendizados de PR:
1. Se `.agents/rules/code-review-rules.md` ainda não existir, execute a Etapa 1 primeiro.
2. Identifique a causa raiz técnica do feedback (`Null Safety`, `Performance`, `Clean Architecture`, `Parsing`, `Testes`).
3. Traduza em regra universal verificável com micro-exemplo `❌ Evitar` vs `✅ Padrão` em Dart (3 a 6 linhas) e reconcilie na seção apropriada.

### Etapa 3: Template Canônico de `.agents/rules/code-review-rules.md`

```markdown
# Regras de Code Review — Flutter & Dart (`flutter_template`)

Diretrizes arquiteturais, padrões de qualidade e aprendizados contínuos de revisão de Pull Requests deste repositório.

## 1. Contexto Arquitetural e Stack do Projeto
- **SDK / CI:** Flutter `3.41.6` (`.fvmrc`), Dart `>=3.8.0 <4.0.0`, `flutter_lints` (`page_width: 120`, `trailing_commas: preserve`)
- **Arquitetura:** Clean Architecture feature-first (`lib/features/<feature>/{data,domain,presentation}` + `lib/core/`)
- **Gerenciamento de Estado:** `flutter_bloc` (`Bloc` + `Equatable` + `part` + `identityHashCode(this)`) e `Provider` global (`LocaleProvider`, `ThemeProvider`)
- **Injeção de Dependência & Rotas:** `get_it` (`GetIt.instance`) + `Navigator` com `RoutesList` e `getRoute` (`lib/core/routes/routes.dart`)
- **Tratamento de Erros / Retorno:** `dartz` (`Either<Failure?, T>`), `TimeoutFailure`, `SessionExpiredFailure`, `ServerFailure`
- **Testes:** `flutter_test`, `mocktail`, `bloc_test`, `test/mock_utils/` e `HelpersTestUtils`

## 2. Camada de Domínio (Domain)
- ...

## 3. Camada de Dados (Data)
- ...

## 4. Camada de Apresentação e Gerenciamento de Estado (Presentation / BLoC)
- ...

## 5. Tratamento de Nulos & Imutabilidade (Sound Null Safety)
- ...

## 6. Performance, Ciclo de Vida e Widgets
- ...

## 7. Injeção de Dependência, Rotas e Testabilidade
- ...

## 8. Convenções do Repositório e Aprendizados de PRs
- ...
```

Ao finalizar, entregue o relatório em português informando status (criado/atualizado), diagnóstico realizado, seções alteradas e confirmação do tamanho (`< 24 KB`).

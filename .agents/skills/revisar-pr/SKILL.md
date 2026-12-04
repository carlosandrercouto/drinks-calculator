---
name: revisar-pr
description: >-
  Faz o code review de uma PR ou branch local em `flutter_template` com foco em BUGS,
  e devolve o levantamento tecnico + a mensagem pronta pra colar na PR (no modo PR),
  em portugues humano, com sugestao de correcao em cada ponto. Use SEMPRE que pedir:
  "revisa a PR #123", "faz o code review da branch X", "CR dessa PR", "revisa esse diff",
  ou no MODO LOCAL ("revisa minha task", "self review do que eu fiz", "revisa minha branch local").
  No modo PR peco descricao da PR + task; no modo local peco SO a task. NUNCA publica
  comentario na PR nem aprova/reprova por conta propria, e nunca faz checkout/commit sem permissao.
---

# Code review de PR com foco em bugs (`flutter_template`)

Ajuda a encontrar **bugs reais** e desvios arquiteturais relevantes em PRs ou branches locais de `carlosandrercouto/flutter-template`, entregando um retorno enxuto e humano.

## Perfil de quem lê

Dev experiente em Flutter/Dart:
- **Não explique Flutter/Dart básico** (`async`/`await`, `mounted`, `BlocBuilder`).
- **Explique o que é específico do `flutter_template`** conforme aparece no achado (`ApiService`/`ApiResponseStatus`, `Either<Failure?, T>`, `RoutesList`, `ThemeExtension`, `SessionHelper`, `MockHelper`).
- Situe rápido o papel do arquivo/símbolo no fluxo antes do "por que quebra".

## Dois modos de uso

- **Modo PR (review de outro dev):** PR no GitHub (`gh pr view` / `gh pr diff`). Usuário cola **descrição da PR + descrição da task**. Entrega: levantamento técnico + mensagem pronta pra colar na PR.
- **Modo local (self review da minha task):** diff na branch local (`git diff main...HEAD` + `git diff HEAD`). Usuário cola **só a task**. Entrega: **só o levantamento técnico** (sem mensagem de PR).

**Gate de partida:** se faltou entrada obrigatória do modo, **pare e pergunte antes de rodar qualquer comando do review** (só siga sem ela se o usuário confirmar explicitamente que não há descrição).

## Passo 1: pegar o diff (somente leitura)

### Modo PR (`gh` CLI)
```bash
gh pr view <num> --json title,body,headRefName,baseRefName,additions,deletions,files
gh pr diff <num>
```
- **Regra de segurança do repositório:** não execute `gh pr checkout` nem `git checkout` automaticamente sem autorização explícita do usuário; caso precise de contexto fora do diff, peça antes ou peça para o usuário fazer checkout.

### Modo local (git somente leitura)
```bash
git rev-parse --abbrev-ref HEAD
git status -sb
git diff main...HEAD
git diff HEAD
```
- Se a branch base não for `main`, confirme via `git merge-base` ou pergunte ao usuário.
- No modo local, pode rodar verificações somente leitura:
  - `fvm dart format --output=none --set-exit-if-changed .`
  - `fvm flutter analyze --fatal-infos --fatal-warnings`
  - `fvm flutter test <testes-afetados>`

## Passo 2: triagem por risco

1. Agrupe por feature (`lib/features/{home,login,clients,...}`) ou `lib/core/`.
2. Ordem de leitura:
   - `presentation/bloc/` e `domain/usecases/` (estados, `Either.fold`, `isClosed`, tratamento de `TimeoutFailure`/`SessionExpiredFailure`);
   - `data/datasources/` e `data/models/` (`ApiResponseStatus`, `fromMap`, nullability, `FirebaseCrashlytics`, `MockHelper`);
   - `lib/main.dart` (`GetIt`) e `lib/core/routes/routes.dart` (`RoutesList` + `BlocProvider`);
   - `presentation/ui/` (`context.mounted`, `dispose`, `AppColors`/`AppStyles`/`ThemeExtension`, `context.translate`).
3. Pule sem culpa: `*_export.dart`, `pubspec.lock`, docs, assets (registre o que pulou).

## Passo 3: o que procurar (prioridade)

### P1 — Bugs
- **Either mal usado:** `fold` ignorando branch de falha ou não emitindo estado de erro/encerrando loading.
- **`ApiService` não lança exceção HTTP:** `ApiService` encapsula resposta em `ApiResponse(status: ApiResponseStatus...)`; `try/catch` esperando exceção HTTP nunca roda para `errorTimeout`/`errorSessionExpired`/`errorGeneric` — o datasource deve checar `apiResponse.status` (e só usar `try/catch` ao redor do `fromMap`/parse!).
- **Async + UI / BLoC:** `BuildContext` após `await` sem `context.mounted`; `emit` após `await` se o BLoC puder fechar (`isClosed`); `TextEditingController`/`FocusNode`/`StreamSubscription` sem `dispose`/`cancel`.
- **DI e rotas (`lib/core/routes/routes.dart` & `lib/main.dart`):** nova screen sem entrada em `RoutesList` ou sem `BlocProvider` em `routes`; nova dependência no `GetIt` sem `dependsOn` ou `isReady`.
- **Parsing `fromMap`:** cast direto sem guarda de tipo/nullability (`map['x'] as String` quando pode vir `null` ou `num` como `int`/`double`).
- **Base URL / `ApiEndpoints` / `MockHelper`:** endpoint novo sem `ApiEndpoints` ou quebrando quando `USE_MOCK=true` no `.env`.

### P1 também — Código fora do padrão do `flutter_template`
Cite o padrão real do repo como referência (`lib/features/home/`):
- Lógica de negócio ou chamada de API dentro de `Screen`/`Widget`.
- `domain/` importando `material.dart` ou camada `data/`.
- `print()`/`debugPrint()` em produção no lugar de `dart:developer` `log(..., name: ...)`.
- Cor/texto/string hardcoded fora de `AppColors`/`AppStyles`/`ThemeExtension`/`context.translate`.
- Função pura/UseCase/DataSource/BLoC novo sem teste espelhado em `test/`.

### Reconhecimento genuíno & P2 sugestões
- Registre decisões técnicas bem tomadas com rigor específico (ex.: guarda de tipo no `fromMap`, proteção de `mounted`, uso correto de `HelpersTestUtils`).
- No máximo 3 a 5 sugestões P2 relevantes (estilo já coberto por `dart format`/`flutter_lints` não entra).

## Passo 4: verificar antes de apontar

- Leia o código ao redor no arquivo real para evitar falsos positivos.
- Descreva o cenário concreto de falha (qual entrada/estado quebra).

## Passo 5: mensagem pro MR/PR (somente no modo PR)

- Português, primeira pessoa do singular, tom direto de colega sênior, **cabe numa tela**.
- **Nunca travessão (`—` ou `–`), nunca emoji.**
- Sem abertura genérica ("Ótimo trabalho!", "Espero ter ajudado").
- Máximo 3 pontos no bloco que segura o merge, cada um com arquivo:linha, problema, bloco Original e bloco Sugestão.

## Regras duras

- Nunca começar sem as entradas obrigatórias do modo.
- Review é **somente leitura**: nunca editar arquivos, nunca commitar, nunca alterar branch (`git checkout`), nunca publicar comentários via `gh pr review`/`gh pr comment` sem ordem explícita.

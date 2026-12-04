---
name: valide-testes-unitarios
user-invocable: true
description: >-
  Valida testes unitarios e de widget/screen de uma feature ou do core de
  `flutter_template`, executa as suites com FVM, mede cobertura LCOV e garante
  no minimo 90% de cobertura no escopo alvo. Use quando pedirem: "valide os
  testes", "valide os testes unitarios", "rode os testes unitarios", "confira a
  cobertura", "garanta 90% de cobertura", ou "valide os testes da feature X".
argument-hint: "Informe a feature (home, login, clients) ou core"
---

# Validar os testes (`flutter_template`)

## Objetivo

Validar de ponta a ponta os testes de uma feature (`home`, `login`, `clients`) ou de `core` em `flutter_template`:

- localizar testes unitários, widget/screen e eventuais integrados relacionados;
- executar a suíte com FVM (`fvm flutter test`);
- gerar e interpretar cobertura de linha com `coverage/lcov.info`;
- garantir **no mínimo 90% de cobertura agregada** do código de produção alvo (excluindo `*_export.dart` e gerados);
- corrigir lacunas reais seguindo `.agents/rules/unittests.md` e a skill `escrever-testes`;
- validar formatação e análise estática estrita do CI (`dart format` + `flutter analyze --fatal-infos --fatal-warnings`), sem fazer commit ou push.

## Estrutura do projeto

- **Raiz / Package:** `flutter_template` (`pubspec.yaml`), Flutter `3.41.6` (`.fvmrc`).
- **Features:** `lib/features/<feature>/{data,domain,presentation}` -> espelho `test/features/<feature>/`.
- **Core:** `lib/core/` -> espelho `test/core/` (excluindo `test/mock_utils/` e `helpers_test_utils.dart` da conta de cobertura).

## Regras de segurança

1. Siga `.agents/rules/unittests.md` e `escrever-testes`.
2. Preserve alterações existentes do usuário. Nunca use `git reset`, `git checkout` destrutivo ou limpeza de arquivos.
3. **Não altere código de produção** (`lib/`) apenas para aumentar cobertura.
4. **Não crie testes artificiais** ou tautológicos para getters triviais, `*_export.dart` ou classes só de constantes.
5. Nunca faça commit, push ou criação de branch sem permissão explícita (`trabalho-seguro`).

## Procedimento

### 1. Resolver o contexto e inventariar os testes

Identifique o alvo (`home`, `login`, `clients`, `core` ou projeto completo) e compare `lib/<escopo>/` contra `test/<escopo>/` por camada:
- `data`: datasources, models
- `domain`: entities, usecases
- `presentation`: bloc, event, state, screens, widgets
- (se existir `test/integration_tests/` ou `integration_test/`): registre e rode separadamente.

### 2. Executar a suíte do alvo

```bash
fvm flutter test test/features/<feature>
# ou para todo o projeto:
fvm flutter test
```

Ao analisar falhas, verifique:
- `ApiServiceMock` / `FirebaseCrashlyticsMock` / `FirebaseAuthHelperMock` em `test/mock_utils/` e `reset(mock)` no `tearDown()`;
- sequência de estados (`isA<...>`) e verificação de `bloc.state` nos `blocTest`;
- contratos de `fromMap` e `Either<Failure?, T>`.

### 3. Medir cobertura (meta >= 90%)

```bash
fvm flutter test test/features/<feature> --coverage
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature> --min 90
```

- O critério obrigatório é **cobertura agregada de linha >= 90%** nos arquivos executáveis de `lib/features/<feature>/` (ignorando `*_export.dart` e arquivos gerados).
- Liste **arquivos individuais abaixo de 90%** e verifique se há arquivos em `lib/features/<feature>/` que nem foram importados por nenhum teste.

### 4. Corrigir lacunas reais

Se a cobertura ficar abaixo de 90% ou houver lacuna comportamental relevante:
1. Identifique no `coverage/lcov.info` as linhas não cobertas (`DA:<linha>,0`) e o comportamento que representam.
2. Adicione testes realistas seguindo `escrever-testes` (`references/moldes.md`) e `.agents/rules/unittests.md`.
3. Rode novamente a suíte e recalcule a cobertura (máximo de 3 ciclos antes de reportar bloqueio).

### 5. Fechar validação (alinhado ao CI em `.github/workflows/dart.yml`)

```bash
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze --fatal-infos --fatal-warnings
git diff --check
```

Checklist final:
- [ ] Testes do escopo passaram (`fvm flutter test`);
- [ ] Cobertura agregada de linha >= 90% no escopo alvo;
- [ ] `fvm dart format --output=none --set-exit-if-changed .` retornou 0;
- [ ] `fvm flutter analyze --fatal-infos --fatal-warnings` retornou `No issues found!`;
- [ ] `git diff --check` sem erros;
- [ ] Nenhum arquivo fora do escopo solicitado foi alterado.

## Formato do relatório

Responda em português com:

1. **Contexto resolvido:** feature/escopo alvo.
2. **Testes executados:** comando, total aprovados/falhas.
3. **Cobertura (LCOV):** percentual agregado (`linhas cobertas / total instrumentado`) e lista de arquivos abaixo de 90%.
4. **Analyze e Formatação:** resultado de `dart format` e `flutter analyze --fatal-infos --fatal-warnings`.
5. **Alterações feitas nos testes:** arquivos criados ou atualizados (se houver).
6. **Bloqueios ou lacunas remanescentes:** pontos que dependem de decisão ou código de produção acoplado.

Nunca afirme que a cobertura atende 90% sem apresentar o cálculo real extraído do `coverage/lcov.info`.

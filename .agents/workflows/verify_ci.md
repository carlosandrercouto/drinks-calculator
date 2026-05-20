---
description: Pipeline de validação local para garantir conformidade com as regras de CI/CD do GitHub Actions antes de realizar o push.
---

# Verificação de Requisitos do CI (Pre-Push)

Este workflow descreve as validações manuais ou automatizadas que devem ser executadas localmente antes de realizar o `git push` para a branch `main`. O objetivo é garantir que o pipeline remoto de CI/CD em `.github/workflows/dart.yml` passe com sucesso logo na primeira tentativa.

> [!IMPORTANT]
> A pipeline remota falhará se houver qualquer erro de formatação, aviso/alerta de análise estática (linter) ou falha nos testes unitários.

---

## 🛠️ Passo a Passo da Verificação Local

### 1. Resolução de Dependências
Garanta que todas as dependências estão resolvidas e atualizadas localmente:
- **Padrão:** `flutter pub get`
- **FVM (se utilizado no projeto):** `fvm flutter pub get`

### 2. Formatação de Código (Dart Format)
O CI roda com a flag `--set-exit-if-changed`, o que significa que se algum arquivo estiver fora do padrão de formatação oficial do Dart, a pipeline falhará.
- **Padrão:** `dart format --output=none --set-exit-if-changed .`
- **FVM:** `fvm dart format --output=none --set-exit-if-changed .`

> [!TIP]
> Caso o comando acima acuse problemas de formatação, você pode corrigir todos os arquivos automaticamente executando:
> `dart format .` ou `fvm dart format .`

### 3. Análise Estática (Linter e Warnings)
O CI utiliza as flags `--fatal-infos` e `--fatal-warnings` para garantir conformidade estrita e impedir o push de códigos com avisos não resolvidos.
- **Padrão:** `flutter analyze --fatal-infos --fatal-warnings`
- **FVM:** `fvm flutter analyze --fatal-infos --fatal-warnings`

> [!WARNING]
> Corrija absolutamente todos os problemas reportados pelo linter. Não subestime *infos* e *warnings*, pois ambos travarão o CI.

### 4. Execução de Testes Unitários e de Cobertura
Rode a suíte de testes unitários garantindo que todos os testes passem (são mais de 100 testes atualmente no projeto).
- **Padrão:** `flutter test --coverage`
- **FVM:** `fvm flutter test --coverage`

---

## 📋 Checklist Rápido Pré-Push

Antes de rodar o `git push`, marque os itens abaixo como validados:

- [ ] Executou `flutter pub get` sem erros de conflito de dependências.
- [ ] O comando de verificação de formatação (`dart format --output=none --set-exit-if-changed .`) retornou com sucesso (código 0).
- [ ] O comando `flutter analyze --fatal-infos --fatal-warnings` retornou "No issues found!".
- [ ] Todos os testes unitários passaram com sucesso (`flutter test`).
- [ ] (Opcional) A cobertura de testes foi gerada em `coverage/lcov.info`.

---

## 🚀 Script de Automação (Opcional)
Se desejar executar todos os passos com um único comando localmente antes de cada push, você pode rodar a seguinte sequência encadeada no seu terminal:

```bash
# Versão padrão
flutter pub get && dart format --output=none --set-exit-if-changed . && flutter analyze --fatal-infos --fatal-warnings && flutter test --coverage

# Versão com FVM
fvm flutter pub get && fvm dart format --output=none --set-exit-if-changed . && fvm flutter analyze --fatal-infos --fatal-warnings && fvm flutter test --coverage
```

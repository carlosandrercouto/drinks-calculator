# QA & Code Review Report — <TASK-ID>

- **Tipo da Task:** <FEATURE | BUGFIX | NEW_PROJECT>
- **Ciclo:** <1 | 2 | 3>
- **Veredito:** **[APPROVED | CHANGES_REQUESTED]**

## Gate 1 — Análise Estática e Code Review
- [ ] `fvm dart format --output=none --set-exit-if-changed .` retornou 0.
- [ ] `fvm flutter analyze --fatal-infos --fatal-warnings` retornou `No issues found!`.
- [ ] Aderência às `.agents/rules/` (`general.md`, `architecture-flutter.md`, `design-system.md`, `documentation.md`, `unittests.md`), sem cores/fontes/espaçamentos hardcoded copiados crus do Figma.
- [ ] Aderência visual à seção **Referência Figma** do `02-ux-spec.md` `<ou N/A se sem Figma>`.
- [ ] Fidelidade ao `01b-api-contract.md` (`Model.fromMap`, `MockHelper`, Mockoon/infra backend quando aplicável, campos nulos, `ApiResponseStatus`) `<ou N/A>`.
- [ ] Cobertura LCOV no escopo alterado `>= 90%` (`<X>%`, `<lh>/<lf>` linhas).

## Gate 2 — Validação Funcional (Critérios de Aceite)
| Critério | Status | Evidência (Teste / Execução) |
| :--- | :--- | :--- |
| CA-01 | ✅ / ❌ | <ex: `fvm flutter test test/features/...` passou> |
| CA-02 | ✅ / ❌ | <evidência> |

### Estados de Tela (UX Spec)
- [ ] Loading `<ou N/A>`
- [ ] Empty `<ou N/A>`
- [ ] Error (com retry para `timeout`, `sessionExpired` e `genericError`) `<ou N/A>`
- [ ] Success `<ou N/A>`

<!-- Manter somente a seção do tipo da task -->
## Verificações Específicas — FEATURE
- [ ] Segue o padrão de `lib/features/home/` (`Bloc`, `UseCase`, `DataSource`, `Model`, `RoutesList`, `*_export.dart`).
- [ ] Sem alterações fora do escopo.
- [ ] Suíte pré-existente 100% verde (sem regressão).

## Verificações Específicas — BUGFIX
- [ ] Causa raiz registrada: `<caminho/arquivo.dart:linha>` — <explicação>.
- [ ] Correção mínima, atuando na causa raiz e restrita ao escopo.
- [ ] Teste de regressão `<caminho/do/teste>` falha sem a correção e passa com ela.
- [ ] Fluxos de Risco de Regressão validados.

## Apontamentos (Preencher se CHANGES_REQUESTED)
1. **[Severidade: Alta/Média]** `caminho/do/arquivo.dart:linha` — <Descrição objetiva e correção esperada>.

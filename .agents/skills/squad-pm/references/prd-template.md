# PRD — <TASK-ID>: <Título da Tarefa>

- **Tipo da Task:** <FEATURE | BUGFIX | NEW_PROJECT>
- **Impacto Visual (BUGFIX):** <SIM | NÃO | N/A>
- **Envolve Backend:** <SIM | NÃO>
- **Modo Figma:** <LEITURA | CRIAÇÃO | N/A>
- **Referência Figma:** <URL / node-id | Criar página/seção via figma-bridge | N/A>

## 1. Contexto Técnico do Repositório
- **Stack:** Flutter `3.41.6` (FVM), Clean Architecture (`lib/features/<feature>/{data,domain,presentation}`), `flutter_bloc`, `dartz` (`Either<Failure?, T>`), `get_it`, `Navigator` + `RoutesList`
- **Módulos / Arquivos Relacionados:** <listar caminhos reais em `lib/` e `test/`>
- **Dependências / Integrações:** <`ApiEndpoints`, `MockHelper`, Mockoon (`mocks/mock.json`), APIs Node.js, Firebase (Auth/Firestore/Functions/Storage/Crashlytics), bancos SQL/NoSQL, Redis/Elasticsearch, `SharedPreferencesService`, `SecureStorageService`, `assets/lang/`>

## 2. Objetivo e Descrição
<Descrição clara do problema a resolver e do valor entregue ao usuário>

## 3. Regras de Negócio
1. <Regra clara e verificável>
2. <Regra clara e verificável>

## 4. Fora de Escopo (Não fazer nesta task)
- <Item excluído explicitamente para evitar scope creep>

<!-- Seção condicional: manter somente em BUGFIX -->
## 5. Relato e Diagnóstico do Bug (BUGFIX)
- **Passos para Reproduzir:**
  1. <passo>
- **Comportamento Esperado:** <o que deveria acontecer>
- **Comportamento Atual:** <o que acontece hoje>
- **Ambiente:** <Android/iOS, `USE_MOCK`, tema Light/Dark, locale>
- **Frequência e Gravidade:** <sempre | intermitente> / <crítica | alta | média | baixa>
- **Evidências:** <logs, stack trace, Crashlytics>
- **Hipótese de Causa Raiz:** <descrição + `caminho/arquivo.dart:linha`>
- **Plano de Correção:** <abordagem com a menor mudança suficiente>
- **Risco de Regressão:** <fluxos que compartilham o código afetado>

## 6. Critérios de Aceite (Testáveis)
- [ ] **CA-01:** Dado [contexto], quando [ação], então [resultado esperado].
- [ ] **CA-02:** Dado [erro/timeout/sessão expirada], quando [ação], então [comportamento esperado].
<!-- BUGFIX: incluir CA de Não reprodução e CA de Não regressão -->

## 7. Histórico de Revisões
| Data | Origem | Alteração |
| :--- | :--- | :--- |
| YYYY-MM-DD | Inicial | Criação do PRD após alinhamento com stakeholder |

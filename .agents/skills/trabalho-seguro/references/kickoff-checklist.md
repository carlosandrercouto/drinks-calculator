# Kickoff - levantamento e plano de ação (`flutter_template`)

O que fazer no início de qualquer trabalho em `flutter_template`, antes de tocar em código.

## 1. Reancorar no estado atual (git somente leitura)

```bash
git branch --show-current    # estou na branch certa?
git status -sb               # tem mudança não commitada / não relacionada?
git log --oneline -3         # de onde estou partindo?
```

Se estiver em `main` ou em branch de outra feature, **pare e pergunte / proponha** criar ou trocar de branch antes de continuar (sem executar troca de branch sem autorização).

## 2. Perguntas de levantamento (ajuste ao pedido)

Só siga em frente quando estas estiverem respondidas (com certeza pelo código ou pelo usuário):

- **Objetivo:** qual é o resultado esperado, em uma frase? Como saberemos que ficou pronto?
- **Escopo:** o que está dentro e o que está **fora**? Há algo que explicitamente NÃO devo tocar?
- **Feature/Camada:** é nova feature em `lib/features/<feature>/`, alteração em feature existente (`home`, `login`, `clients`) ou infraestrutura em `lib/core/`?
- **Mock vs API:** precisa atualizar `MockHelper` (`USE_MOCK=true` no `.env`) e `ApiEndpoints`?
- **Decisões em aberto:** onde há mais de um caminho razoável? Apresente opções objetivas para confirmar.
- **Dependências:** exige pacote novo no `pubspec.yaml`? Confirme antes de adicionar.
- **Verificação:** validar via `fvm dart format --output=none --set-exit-if-changed .`, `fvm flutter analyze --fatal-infos --fatal-warnings` e `fvm flutter test --coverage`.

## 3. Plano de ação (checklist)

```text
Plano para: <objetivo em uma frase>
Branch: <branch atual, confirmada>
Fora do escopo: <o que não vou tocar>

[ ] 1. <passo> -> verificação: <como sei que ficou ok>
[ ] 2. <passo> -> verificação: ...
Verificação final: fvm dart format / fvm flutter analyze --fatal-infos --fatal-warnings / fvm flutter test
```

Em trabalho não-trivial, aguarde o OK do usuário no plano antes de executar.

## 4. Durante e no fim

- Ao fechar cada item: mostre o que mudou (`arquivo:linha`) e a evidência real.
- No fim: resumo (o que mudou / onde / como validar / o que ficou de fora). Não commitar sem permissão.

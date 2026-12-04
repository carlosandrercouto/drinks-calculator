# Pare e pergunte - gatilhos (`flutter_template`)

Situações em que NÃO se decide ou age sozinho: pare e confirme com o usuário primeiro.

## Git / versionamento

- **Commit, push ou manipulação de branches:** somente leitura (`status`, `diff`, `log`, `branch`, `rev-parse`, `merge-base`) é permitida por padrão. Nunca execute `git commit`, `git push`, `git checkout`, `git reset`, `git rebase`, `git stash`, `--no-verify` ou `--force` sem autorização explícita.

## Destrutivo / difícil de reverter

- Deletar ou sobrescrever arquivo/pasta que **você não criou nesta sessão**.
- Mexer em credenciais, `.env`, `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, `key.properties`, `*.jks`, ou pipeline CI (`.github/workflows/dart.yml`).
- Alterar `pubspec.yaml` (adicionar, remover ou atualizar pacotes) ou `.fvmrc` sem discutir impacto.
- Alterar configurações nativas (`android/`, `ios/`, `firebase/`) sem alinhamento prévio.

## Ambiguidade / decisão

- Requisito pouco claro ou com mais de uma interpretação plausível.
- Trade-off arquitetural relevante: apresente as opções e recomendação ao usuário em vez de assumir.

## Escopo e convenções do projeto

- Ampliar o trabalho além do plano aprovado ou fazer refactor cosmético fora do escopo.
- Introduzir gerenciamento de estado diferente de `flutter_bloc` (ou `Provider` global), roteamento diferente de `RoutesList` + `getRoute`, ou contrariar `.agents/rules/`.

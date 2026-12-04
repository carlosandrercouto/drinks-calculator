---
name: criar-commit-cz
description: >-
  Gera o texto de commit (tipo + escopo + titulo curto + descricao longa, cada um
  separado) no formato que o usuario usa com o Commitizen (cz) no terminal em
  `flutter_template`. Use SOMENTE quando mencionar explicitamente commitizen, cz,
  ".cz-config.js", ou pedir "titulo e descricao longa" pro commit. NAO use para
  pedidos genericos sem mencao a cz (nesses casos use `comentarios-task-commits`).
---

# Texto de commit para Commitizen (`cz`) — `flutter_template`

Gera o texto de commit em **quatro saídas separadas** (Tipo, Escopo, Título e Descrição longa), prontas para colar nos prompts do `cz` no terminal.

> Vale `.agents/rules/general.md`: comandos `git` de **leitura** (`git status`, `git diff`) são permitidos para inspecionar o stage; **nunca** execute `git commit` ou `git push` sem pedido explícito.

## Fonte da verdade: só o que está no stage

Antes de escrever, rode (somente leitura):

```bash
git status --porcelain
git diff --cached --stat
git diff --cached -- <arquivos relevantes>
```

- Considere **somente** arquivos na primeira coluna do `git status --porcelain` (stage/index).
- Ignore alterações apenas no working tree (segunda coluna) e untracked (`??`), a menos que o usuário confirme que pretende incluí-las antes do commit.
- Se não houver nada no stage ainda, avise o usuário ou descreva claramente o conjunto de alterações da tarefa atual sem inventar arquivos.

## Formato (quatro blocos separados)

```text
Tipo:
<tipo>

Escopo:
<escopo>

Título:
<descrição>

Descrição longa:
<texto longo em um único parágrafo, usando | no lugar de quebras de linha>
```

### Regras dos campos para `flutter_template`

- **Tipo:** uma palavra do Conventional Commits (`feat`, `fix`, `refactor`, `test`, `chore`, `docs`, `ci`). Informativo para seleção com as setas no `cz`.
- **Escopo:** somente o valor (sem parênteses/dois pontos). Atualmente o projeto não possui `.cz-config.js`, portanto use o nome da área/feature em kebab-case:
  - `core`: mudanças em `lib/core/` (tema, rotas, helpers, services, localization, providers, widgets globais).
  - `home`, `login`, `clients` (ou nome da nova feature): mudanças em `lib/features/<feature>/` e `test/features/<feature>/`.
  - `ci`: mudanças em `.github/workflows/`.
  - `config` ou `agents`: mudanças em `pubspec.yaml`, `.fvmrc`, `.vscode/`, `.agents/`.
  - `docs`: mudanças em `README.md` ou `docs/`.
- **Título:** somente a descrição no imperativo em português, sem tipo, sem escopo e frase curta.
- **Descrição longa:** parágrafos técnicos em português começando com verbo no imperativo (`Adiciona`, `Implementa`, `Ajusta`, `Cria`, `Corrige`, `Remove`), citando arquivos, classes e métodos reais.
- **Quebra de linha vira `|`:** entregue a descrição longa em **um único parágrafo** usando `|` no lugar de toda quebra de linha.
- **Proibido:** nunca use travessão (`—` ou `–`) e nunca use emoji.

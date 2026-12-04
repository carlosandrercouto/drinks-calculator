# Baseline e o jump do git (`flutter_template`)

Como a skill `assimilar-conhecimento-documentacao` sabe o que mudou desde a última atualização no modo incremental.

## O marcador: `<docsRoot>/.docstate.json`

```json
{
  "baseline": "<sha do HEAD na ultima passada completa>",
  "updatedAt": "2026-12-03",
  "modulesPath": "lib/features/",
  "modules": {
    "core": "<ultimo sha>",
    "home": "<ultimo sha>",
    "login": "<ultimo sha>",
    "clients": "<ultimo sha>"
  },
  "knowledge": {
    "home-transactions": {
      "sha": "<sha>",
      "updatedAt": "2026-12-03",
      "html": "doc-modulos/home.html",
      "md": "ia-conhecimento/home-transactions.md"
    }
  },
  "pendentes": {
    "prioritarios": [],
    "baixa_prioridade": []
  }
}
```

## O jump: features alteradas desde a baseline (git somente leitura)

```bash
DOCS_ROOT="docs"
BASE=$(python3 -c "import json;print(json.load(open('$DOCS_ROOT/.docstate.json'))['baseline'])")

# Features em lib/features/ que mudaram
git diff --name-only "$BASE"..HEAD -- "lib/features/" | \
  sed "s#lib/features/##" | cut -d/ -f1 | sort -u

# Mudanças em lib/core/
git diff --name-only "$BASE"..HEAD -- "lib/core/"
```

Detalhe por feature:

```bash
git log --oneline "$BASE"..HEAD -- lib/features/<feature>/
git diff "$BASE"..HEAD -- lib/features/<feature>/
```

## Regras

- O SHA manda, não a data. Range incremental sempre `"$BASE"..HEAD`.
- Nunca deixe o range virar "repo inteiro" por acidente quando o pedido for apenas incremental.
- Grave `<docsRoot>/.docstate.json` somente depois de HTML, Markdown e índices terem sido atualizados com sucesso.

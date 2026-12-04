# Manter os índices (`flutter_template`)

## Estrutura de diretórios em `<docsRoot>`

```text
<docsRoot>/
├── index.html                                # Hub principal da documentação
├── .docstate.json                            # Estado e baseline (SHA por feature/slug)
├── doc-modulos/
│   ├── index.html                            # Visão geral: core + features (home, login, clients...)
│   ├── core.html                             # Infraestrutura compartilhada (lib/core/)
│   └── <feature>.html                        # Página humana da feature (com âncoras #)
└── ia-conhecimento/
    ├── README.md                             # Índice técnico para consulta rápida da IA
    ├── flutter-template-catalog.md           # Catálogo consolidado do projeto
    └── <slug>.md                             # Documento técnico denso por feature/tema
```

## Formato do hub HTML (`<docsRoot>/doc-modulos/index.html`)

Use layout limpo, responsivo e de alto contraste com cards apontando para `core.html` e `<feature>.html`.

```html
<a class="card" href="<feature>.html">
  <div class="ct"><Título da Feature></div>
  <div class="cd"><Resumo objetivo do propósito, BLoC, endpoints e fluxos.></div>
  <span class="cp">lib/features/<feature>/</span>
</a>
```

## Índice técnico de IA (`<docsRoot>/ia-conhecimento/README.md`)

```markdown
# Índice de Conhecimento Técnico (IA) — `flutter_template`

| Escopo / Feature | Arquivo `.md` | Doc Humana (HTML) | Resumo Técnico |
|------------------|---------------|-------------------|----------------|
| `features/home` | [`home.md`](home.md) | [`../doc-modulos/home.html`](../doc-modulos/home.html) | HomeBloc, saldo e transações |
```

## Validação local

```bash
python3 -m http.server -d <docsRoot> 8756
```
Cheque que todos os links relativos entre `index.html`, `doc-modulos/` e `ia-conhecimento/` resolvem sem 404.

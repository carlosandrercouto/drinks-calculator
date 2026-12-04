# Cobertura (LCOV): gerar, filtrar por escopo e garantir >= 90%

## Meta de cobertura

O critério padrão exigido pela skill `valide-testes-unitarios` é **cobertura agregada de linha >= 90%** para o código de produção do escopo solicitado:

```text
cobertura agregada = (linhas executadas / linhas instrumentadas) * 100 >= 90%
```

Além do percentual agregado, acompanhe e reporte quaisquer arquivos executáveis individuais (`data`, `domain`, `presentation`) que fiquem abaixo de 90%.

## 1. Gerar o LCOV

Para uma feature específica (ex.: `home`, `login`, `clients`):

```bash
fvm flutter test test/features/<feature> --coverage
```

Para toda a suíte do projeto (como no CI `.github/workflows/dart.yml`):

```bash
fvm flutter test --coverage
```

## 2. Filtrar e calcular apenas o escopo alvo

O arquivo `coverage/lcov.info` pode conter arquivos de `lib/core/` ou de outras features carregados por import transitivo. Ao validar uma feature (ex.: `lib/features/home/`), filtre **somente os arquivos de produção daquele escopo**, ignorando:
- arquivos de outros módulos/features;
- arquivos barrel `*_export.dart`;
- arquivos gerados (`*.g.dart`, `*.freezed.dart`, `*.config.dart`).

Cálculo rápido no terminal para um escopo `<prefixo>` (ex.: `lib/features/home/`):

```bash
python3 - "lib/features/<feature>/" <<'PY'
import sys

prefix = sys.argv[1]
sf = None
total_lf = 0
total_lh = 0
below_90 = []

with open('coverage/lcov.info', encoding='utf-8') as f:
    lf = lh = 0
    for line in f:
        line = line.strip()
        if line.startswith('SF:'):
            sf = line[3:]
            lf = lh = 0
        elif line.startswith('LF:'):
            lf = int(line[3:])
        elif line.startswith('LH:'):
            lh = int(line[3:])
        elif line == 'end_of_record' and sf:
            if (
                prefix in sf
                and not sf.endswith(('_export.dart', '.g.dart', '.freezed.dart', '.config.dart'))
            ):
                total_lf += lf
                total_lh += lh
                pct = (lh / lf * 100) if lf else 100.0
                if pct < 90.0:
                    below_90.append((sf, lh, lf, pct))
            sf = None

agg = (total_lh / total_lf * 100) if total_lf else 0.0
print(f"Cobertura agregada ({prefix}): {agg:.2f}% ({total_lh}/{total_lf} linhas)")
if below_90:
    print("\nArquivos abaixo de 90%:")
    for path, h, f_cnt, p in sorted(below_90, key=lambda x: x[3]):
        print(f"  - {path}: {p:.1f}% ({h}/{f_cnt})")
PY
```

## 3. Exibir com `coverage_report.py`

```bash
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature>           # tabela da feature
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature> --html    # + coverage/report.html interativo
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature> --min 90  # exit 1 se ficar abaixo de 90%
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --module <feature> --card --png
```

## Leitura honesta (gotchas importantes)

1. **O LCOV só lista arquivo que a suíte importou.** Se um arquivo executável de `lib/features/<feature>/` nunca foi importado por nenhum teste (ex.: telas/widgets sem widget test), ele não aparece no `lcov.info` nem como 0%. Sempre compare os arquivos de `lib/features/<feature>/` com `test/features/<feature>/`.
2. **Linha tocada por import transitivo não substitui teste unitário.** Cada camada (`data`, `domain`, `presentation`) deve ter sua própria suíte espelhada.
3. **Zero testes artificiais ou mudanças cosméticas em `lib/`.**

## Higiene

- `coverage/` está no `.gitignore` do projeto: não commite `lcov.info`, `report.html` nem PNGs gerados.

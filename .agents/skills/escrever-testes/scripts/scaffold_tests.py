#!/usr/bin/env python3
"""
scaffold_tests.py - gera os ESQUELETOS de teste de uma feature em `flutter_template`.

Escaneia `lib/features/<feature>/` espelhando exatamente a arvore de pastas em
`test/features/<feature>/`:
  - domain/usecases/*_usecase.dart        -> test/features/<feature>/domain/usecases/*_test.dart
  - domain/entities/*.dart               -> test/features/<feature>/domain/entities/*_test.dart
  - data/datasources/*_datasource.dart   -> test/features/<feature>/data/datasources/*_test.dart
  - data/models/*_model.dart             -> test/features/<feature>/data/models/*_test.dart
  - presentation/bloc/*_bloc.dart        -> test/features/<feature>/presentation/bloc/*_test.dart
  - presentation/ui/{screens,widgets}/   -> test/features/<feature>/presentation/ui/widgets_smoke_test.dart

Nao sobrescreve arquivo existente e ignora arquivos `*_export.dart`.

Uso (na raiz do repo):
  python3 .agents/skills/escrever-testes/scripts/scaffold_tests.py --module home --dry-run
  python3 .agents/skills/escrever-testes/scripts/scaffold_tests.py --module home
"""
import argparse
import os
import re
import sys

sys.stdout.reconfigure(encoding="utf-8")


def read_package_name(root):
    """Le o nome do package do pubspec.yaml sem exigir PyYAML."""
    pubspec = os.path.join(root, "pubspec.yaml")
    try:
        with open(pubspec, encoding="utf-8") as f:
            for line in f:
                m = re.match(r"^\s*name:\s*([a-zA-Z0-9_]+)", line)
                if m:
                    return m.group(1)
    except OSError:
        pass
    return "flutter_template"


def detect_modules_path(root):
    """Auto-detecta o caminho das features/modulos no projeto."""
    candidates = [
        "features",
        "app/modules",
        "modules",
        "src",
    ]
    for c in candidates:
        p = os.path.join(root, "lib", c)
        if os.path.isdir(p):
            return c
    return None


def rel_import(package, root, dart_file):
    rel = os.path.relpath(dart_file, os.path.join(root, "lib")).replace(os.sep, "/")
    return f"package:{package}/{rel}"


def find_class(path, pattern):
    try:
        src = open(path, encoding="utf-8").read()
    except OSError:
        return None
    m = re.search(pattern, src)
    return m.group(1) if m else None


def is_export_or_generated(filename):
    return (
        filename.endswith("_export.dart")
        or filename.endswith(".g.dart")
        or filename.endswith(".freezed.dart")
    )


def scan(root, module, modules_path):
    base = os.path.join(root, "lib", modules_path, module)
    if not os.path.isdir(base):
        sys.exit(f"feature/modulo nao encontrado: {base}")

    targets = {
        "use_case": [],
        "entity": [],
        "datasource": [],
        "model": [],
        "bloc": [],
        "widget": [],
    }

    uc_dir = os.path.join(base, "domain", "usecases")
    if os.path.isdir(uc_dir):
        for f in sorted(os.listdir(uc_dir)):
            if f.endswith(".dart") and not is_export_or_generated(f):
                p = os.path.join(uc_dir, f)
                cls = find_class(p, r"class\s+(\w+)\s+extends\s+\w*UseCase") or find_class(
                    p, r"class\s+(\w+UseCase)"
                )
                if cls:
                    targets["use_case"].append((p, cls))

    ent_dir = os.path.join(base, "domain", "entities")
    if os.path.isdir(ent_dir):
        for f in sorted(os.listdir(ent_dir)):
            if f.endswith(".dart") and not is_export_or_generated(f):
                p = os.path.join(ent_dir, f)
                cls = find_class(p, r"class\s+(\w+)\s+extends\s+Equatable") or find_class(
                    p, r"class\s+(\w+)"
                )
                if cls:
                    targets["entity"].append((p, cls))

    ds_dir = os.path.join(base, "data", "datasources")
    if os.path.isdir(ds_dir):
        for f in sorted(os.listdir(ds_dir)):
            if f.endswith(".dart") and not is_export_or_generated(f):
                p = os.path.join(ds_dir, f)
                cls = find_class(p, r"class\s+(\w+)\s+extends\s+\w*Repository") or find_class(
                    p, r"class\s+(\w+(?:Datasource|DataSource|Repository))\b"
                )
                if cls:
                    targets["datasource"].append((p, cls))

    mdl_dir = os.path.join(base, "data", "models")
    if os.path.isdir(mdl_dir):
        for f in sorted(os.listdir(mdl_dir)):
            if f.endswith(".dart") and not is_export_or_generated(f):
                p = os.path.join(mdl_dir, f)
                cls = find_class(p, r"class\s+(\w+Model)\b") or find_class(p, r"class\s+(\w+)")
                if cls:
                    targets["model"].append((p, cls))

    bloc_dir = os.path.join(base, "presentation", "bloc")
    if os.path.isdir(bloc_dir):
        for f in sorted(os.listdir(bloc_dir)):
            if f.endswith("_bloc.dart") and not is_export_or_generated(f):
                p = os.path.join(bloc_dir, f)
                cls = find_class(p, r"class\s+(\w+Bloc)\s+extends\s+Bloc")
                if cls:
                    targets["bloc"].append((p, cls))

    for sub in ("screens", "widgets"):
        wd_dir = os.path.join(base, "presentation", "ui", sub)
        if os.path.isdir(wd_dir):
            for f in sorted(os.listdir(wd_dir)):
                if f.endswith(".dart") and not is_export_or_generated(f):
                    p = os.path.join(wd_dir, f)
                    cls = find_class(
                        p, r"class\s+(\w+)\s+extends\s+(?:StatelessWidget|StatefulWidget)"
                    )
                    if cls:
                        targets["widget"].append((p, cls))

    return targets


HEADER = (
    "// Esqueleto gerado pela skill escrever-testes (scaffold_tests.py).\n"
    "// Preencha os TODOs seguindo .agents/rules/unittests.md e\n"
    "// .agents/skills/escrever-testes/references/moldes.md\n"
)


def t_use_case(imp, cls):
    return f"""{HEADER}// Molde M1: UseCase cobre sempre Right (sucesso) e Left (erro).
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '{imp}';

// TODO(M1): importe o Repository e crie: class Mock<Feature>Repository extends Mock implements <Feature>Repository {{}}

void main() {{
  // TODO(M1): late MockRepository mockRepository;
  // TODO(M1): late {cls} usecase;

  test('Deve retornar sucesso', () async {{
    fail('TODO(M1): stub Right(entity) no mockRepository, execute {cls} e verifique Right + verify().called(1)');
  }});

  test('Deve retornar erro', () async {{
    fail('TODO(M1): stub Left(null) no mockRepository, execute {cls} e verifique Left(isNull)');
  }});
}}
"""


def t_entity(imp, cls):
    return f"""{HEADER}// Molde M3: Entity valida tipos e props.
import 'package:flutter_test/flutter_test.dart';

import '{imp}';

void main() {{
  late {cls} entity;

  setUpAll(() {{
    // TODO(M3): instancie {cls} com dados fixos const
  }});

  group('{cls}', () {{
    test('Check type', () {{
      fail('TODO(M3): expect(entity, isA<{cls}>()); valide tipos das propriedades e entity.props');
    }});
  }});
}}
"""


def t_datasource(imp, cls):
    return f"""{HEADER}// Molde M2: DataSource cobre os 5 cenarios obrigatorios (sucesso, parser, timeout, sessao expirada, erro generico).
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '{imp}';
import '../../../../mock_utils/api_service_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

void main() {{
  late FirebaseCrashlyticsMock firebaseCrashlyticsMock;
  late ApiServiceMock apiServiceMock;
  late {cls} datasource;

  setUp(() {{
    firebaseCrashlyticsMock = FirebaseCrashlyticsMock();
    apiServiceMock = ApiServiceMock();
    // TODO(M2): datasource = {cls}(apiService: apiServiceMock, firebaseCrashlytics: firebaseCrashlyticsMock);
  }});

  tearDown(() {{
    reset(apiServiceMock);
    reset(firebaseCrashlyticsMock);
  }});

  group('{cls}', () {{
    test('deve retornar entidade quando sucesso com map valido', () async {{
      fail('TODO(M2): apiServiceMock.setupCall(ApiResponse(status: ApiResponseStatus.success, result: ...))');
    }});

    test('deve retornar Left com nulo quando der erro de parser', () async {{
      fail('TODO(M2): force erro no fromMap + firebaseCrashlyticsMock.setupDefaults');
    }});

    test('deve retornar TimeoutFailure quando status for errorTimeout', () async {{
      fail('TODO(M2): ApiResponseStatus.errorTimeout -> isA<TimeoutFailure>()');
    }});

    test('deve retornar SessionExpiredFailure quando status for errorSessionExpired', () async {{
      fail('TODO(M2): ApiResponseStatus.errorSessionExpired -> isA<SessionExpiredFailure>()');
    }});

    test('deve retornar Left com nulo quando for qualquer outro erro de API', () async {{
      fail('TODO(M2): ApiResponseStatus.errorGeneric -> isNull');
    }});
  }});
}}
"""


def t_model(imp, cls):
    return f"""{HEADER}// Molde M3: Model valida fromMap (Check type and if not null + Check returned data).
import 'package:flutter_test/flutter_test.dart';

import '{imp}';

void main() {{
  late {cls} model;

  const mockJson = <String, dynamic>{{
    // TODO(M3): defina fixture Map<String, dynamic> (nunca JSON String)
  }};

  setUpAll(() {{
    model = {cls}.fromMap(map: mockJson);
  }});

  group('{cls}', () {{
    test('Check type and if not null', () {{
      fail('TODO(M3): valide heranca da Entity, tipos dos campos e model.props');
    }});

    test('Check returned data', () {{
      fail('TODO(M3): valide cada campo mapeado com equals(...)');
    }});
  }});
}}
"""


def t_bloc(imp, cls):
    return f"""{HEADER}// Molde M4: BLoC instanciado no build:, expect com isA<State>(), verify com bloc.state.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '{imp}';

void main() {{
  // TODO(M4): declare Mock<Feature>Repository, inicialize no setUp() e reset() no tearDown().

  group('{cls}', () {{
    test('estado inicial deve estar correto', () {{
      fail('TODO(M4): instancie {cls} e valide estado inicial');
    }});
  }});
}}
"""


def t_widgets(module, widgets):
    lst = "\n".join(f"//   - {cls} ({os.path.basename(p)})" for p, cls in widgets)
    return f"""{HEADER}// Molde M5: Widget/Screen tests com tema do projeto e MockBloc.
import 'package:flutter/material.dart';
import 'package:flutter_template/core/enums/app_theme_type_enum.dart';
import 'package:flutter_template/core/ui/constants/app_themes.dart';
import 'package:flutter_test/flutter_test.dart';

// Screens e Widgets encontrados na feature {module}:
{lst}

Widget makeTestableWidget(Widget child) {{
  return MaterialApp(
    theme: appThemeData[AppThemeType.MonLight],
    home: Scaffold(body: child),
  );
}}

void main() {{
  testWidgets('TODO(M5): renderizacao, interacao e navegacao dos widgets/screens', (tester) async {{
    fail('TODO(M5): implemente testes por estado (Loading, Empty, Error, Success)');
  }});
}}
"""


def main():
    ap = argparse.ArgumentParser(description="Gera esqueletos de teste de uma feature do flutter_template.")
    ap.add_argument("--module", required=True, help="nome da feature (ex: home, login, clients)")
    ap.add_argument("--root", default=".", help="raiz do repo (default: cwd)")
    ap.add_argument("--package", default=None, help="nome do package (default: lido do pubspec.yaml)")
    ap.add_argument(
        "--modules-path",
        default=None,
        help="caminho relativo a lib/ das features (auto-detectado se omitido)",
    )
    ap.add_argument("--dry-run", action="store_true", help="so lista o que seria gerado")
    args = ap.parse_args()

    root = os.path.abspath(args.root)
    package = args.package or read_package_name(root)
    print(f"package: {package}")

    modules_path = args.modules_path or detect_modules_path(root)
    if not modules_path:
        sys.exit("nao consegui detectar a pasta de features/modulos. Use --modules-path <path relativo a lib/>")
    print(f"modules path: lib/{modules_path}/")

    targets = scan(root, args.module, modules_path)

    plans = []
    out_base = os.path.join(root, "test", modules_path, args.module)

    for p, cls in targets["use_case"]:
        out = os.path.join(out_base, "domain", "usecases", os.path.basename(p).replace(".dart", "_test.dart"))
        plans.append((out, t_use_case(rel_import(package, root, p), cls)))
    for p, cls in targets["entity"]:
        out = os.path.join(out_base, "domain", "entities", os.path.basename(p).replace(".dart", "_test.dart"))
        plans.append((out, t_entity(rel_import(package, root, p), cls)))
    for p, cls in targets["datasource"]:
        out = os.path.join(out_base, "data", "datasources", os.path.basename(p).replace(".dart", "_test.dart"))
        plans.append((out, t_datasource(rel_import(package, root, p), cls)))
    for p, cls in targets["model"]:
        out = os.path.join(out_base, "data", "models", os.path.basename(p).replace(".dart", "_test.dart"))
        plans.append((out, t_model(rel_import(package, root, p), cls)))
    for p, cls in targets["bloc"]:
        out = os.path.join(out_base, "presentation", "bloc", os.path.basename(p).replace(".dart", "_test.dart"))
        plans.append((out, t_bloc(rel_import(package, root, p), cls)))
    if targets["widget"]:
        out = os.path.join(out_base, "presentation", "ui", "widgets_smoke_test.dart")
        plans.append((out, t_widgets(args.module, targets["widget"])))

    if not plans:
        sys.exit("nada testavel encontrado. Confira a estrutura da feature e o --modules-path.")

    created, skipped = 0, 0
    for out, content in plans:
        exists = os.path.isfile(out)
        mark = "SKIP (ja existe)" if exists else ("DRY " if args.dry_run else "CRIA")
        print(f"  {mark:18s} {os.path.relpath(out, root)}")
        if exists:
            skipped += 1
            continue
        if not args.dry_run:
            os.makedirs(os.path.dirname(out), exist_ok=True)
            with open(out, "w", encoding="utf-8", newline="\n") as fh:
                fh.write(content)
            created += 1

    resumo = f"alvos: {sum(len(v) for v in targets.values())} | arquivos: {len(plans)} | criados: {created} | pulados: {skipped}"
    print(("[dry-run] " if args.dry_run else "") + resumo)
    if created and not args.dry_run:
        test_rel = os.path.relpath(out_base, root)
        print(f"proximo passo: preencher os TODOs e rodar: fvm flutter test {test_rel}")


if __name__ == "__main__":
    main()

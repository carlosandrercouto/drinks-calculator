---
description: Gera o esqueleto de testes unitários para um Model de dados validando o parsing (fromMap/fromJson) e garantindo integridade de tipos e valores.
---

# Geração de Testes Unitários de Model

Este workflow padroniza a criação de arquivos de teste para a camada de Models, focando estritamente em garantir a integridade do parsing a partir de representações de dados de API (JSON/Map).

---

## 📋 Padrão de Estrutura de Teste de Model

Todo arquivo de teste de Model deve seguir esta estrutura focada em mapeamento de tipos e valores:

```dart
import 'package:flutter_template/features/SUA_FEATURE/data/models/SEU_model.dart';
import 'package:flutter_template/features/SUA_FEATURE/domain/entities/SUA_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SeuModel model;

  final mockJson = {
    // Defina o JSON mockado representativo da resposta da API
    'id': '123',
    'name': 'Mapeado',
  };

  setUpAll(() {
    model = SeuModel.fromMap(mockJson);
  });

  group('SeuModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<SuaEntity>()]));
      expect(model.id, allOf([isA<String>()]));
      expect(model.name, allOf([isA<String>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.id, allOf([equals('123')]));
      expect(model.name, allOf([equals('Mapeado')]));
      expect(model.props, allOf([isA<List>()]));
    });
  });
}
```

---

## 🚀 Como Invocar este Workflow

Para criar testes de um novo Model seguindo este padrão:

1. Digite `/generate_model_test` no chat.
2. Informe o **nome da Feature**, o **nome do Model** e o **método de factory/parsing** correspondente.
3. O agente criará automaticamente o arquivo no caminho correto sob `/test/features/...` estruturado exatamente como o template acima.

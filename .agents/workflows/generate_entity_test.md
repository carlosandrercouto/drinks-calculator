---
description: Gera o esqueleto de testes unitários para uma Entity com foco estrito na validação de tipos de dados.
---

# Geração de Testes Unitários de Entity

Este workflow padroniza a criação de arquivos de teste para a camada de Entities no domínio, focando estritamente em garantir a integridade dos tipos e propriedades da classe de negócio.

---

## 📋 Padrão de Estrutura de Teste de Entity

Todo arquivo de teste de Entity deve seguir esta estrutura minimalista e focada em tipos:

```dart
import 'package:flutter_template/features/SUA_FEATURE/domain/entities/SUA_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SuaEntity entity;

  setUpAll(() {
    entity = const SuaEntity(
      // Instancie a entidade com dados fixos de teste
      id: '1',
      name: 'Teste',
    );
  });

  group('SuaEntity', () {
    test('Check type', () {
      expect(entity, allOf([isA<SuaEntity>()]));
      expect(entity.id, allOf([isA<String>()]));
      expect(entity.name, allOf([isA<String>()]));
      
      // Valida que props está presente e estende List
      expect(entity.props, allOf([isA<List>()]));
    });
  });
}
```

---

## 🚀 Como Invocar este Workflow

Para criar testes de uma nova Entity seguindo este padrão:

1. Digite `/generate_entity_test` no chat.
2. Informe o **nome da Feature** e o **nome da Entity** correspondente.
3. O agente criará automaticamente o arquivo no caminho correto sob `/test/features/...` estruturado exatamente como o template acima.

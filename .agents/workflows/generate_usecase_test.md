---
description: Gera o esqueleto de testes unitários para um UseCase cobrindo exclusivamente as ramificações de sucesso e erro.
---

# Geração de Testes Unitários de UseCase

Este workflow padroniza a criação de arquivos de teste para a camada de UseCases do domínio. Como toda a lógica de parser e integrações complexas é exaustivamente validada na camada de DataSource, os testes de UseCase devem ser mantidos simples e focar apenas no fluxo básico (sucesso e erro) mockando o repositório.

---

## 📋 Padrão de Estrutura de Teste de UseCase

Todo arquivo de teste de UseCase deve seguir esta estrutura:

```dart
import 'package:dartz/dartz.dart';
import 'package:flutter_template/features/SUA_FEATURE/domain/entities/SUA_entity.dart';
import 'package:flutter_template/features/SUA_FEATURE/domain/repositories/SEU_repository.dart';
import 'package:flutter_template/features/SUA_FEATURE/domain/usecases/SEU_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class SeuRepositoryMock extends Mock implements SeuRepository {}

main() {
  late SeuUseCase useCase;
  late SeuRepositoryMock repositoryMock;

  setUpAll(() {
    repositoryMock = SeuRepositoryMock();
    useCase = SeuUseCase(repositoryMock);
  });

  group('SeuUseCase', () {
    test('Deve retornar sucesso', () async {
      // Arrange
      final entityMock = SuaEntity(
        id: '1',
        name: 'Teste',
      );

      when(
        () => repositoryMock.suaChamadaMetodo(),
      ).thenAnswer((_) => Future.value(Right(entityMock)));

      // Act
      final result = await useCase();

      // Assert
      result.fold(
        (leftFailure) => fail('Deveria ser Right'),
        (rightResult) {
          expect(rightResult, equals(entityMock));
        },
      );
    });

    test('Deve retornar erro', () async {
      // Arrange
      when(
        () => repositoryMock.suaChamadaMetodo(),
      ).thenAnswer((_) => Future.value(Left(null)));

      // Act
      final response = await useCase();

      // Assert
      response.fold(
        (leftFailure) => expect(leftFailure, isNull),
        (rightResult) => fail('Deveria ser Left'),
      );
    });
  });
}
```

---

## 🚀 Como Invocar este Workflow

Para criar testes de um novo UseCase seguindo este padrão:

1. Digite `/generate_usecase_test` no chat.
2. Informe o **nome da Feature**, o **nome do UseCase** e o **método do Repositório** correspondente.
3. O agente criará automaticamente o arquivo no caminho correto sob `/test/features/...` estruturado exatamente como o template acima.

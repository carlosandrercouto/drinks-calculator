import 'package:flutter_template/core/enums/api_response_status_enum.dart';
import 'package:flutter_template/core/helpers/mock_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockHelper mockHelper;

  setUp(() {
    mockHelper = MockHelper.instance;
  });

  group('MockHelper', () {
    test('deve retornar a mesma instância (Singleton)', () {
      final instance1 = MockHelper.instance;
      final instance2 = MockHelper.instance;
      expect(identical(instance1, instance2), isTrue);
    });

    test('shouldMockRoute deve retornar true para rotas registradas', () {
      expect(mockHelper.shouldMockRoute('/auth/login'), isTrue);
      expect(mockHelper.shouldMockRoute('/auth/reset-password'), isTrue);
      expect(mockHelper.shouldMockRoute('/home/transactions'), isTrue);
      expect(mockHelper.shouldMockRoute('/mass-data'), isTrue);
    });

    test('shouldMockRoute deve retornar false para rotas não registradas', () {
      expect(mockHelper.shouldMockRoute('/unregistered/route'), isFalse);
    });

    test(
      'call deve retornar ApiResponseStatus.errorGeneric para endpoint desconhecido',
      () async {
        // Act
        final result = await mockHelper.call(endpoint: '/unknown');

        // Assert
        expect(result.status, ApiResponseStatus.errorGeneric);
      },
    );

    test(
      'call deve retornar sucesso para /auth/login com credenciais válidas',
      () async {
        // Act
        final result = await mockHelper.call(
          endpoint: '/auth/login',
          body: {'email': 'user@test.com', 'password': '123456'},
        );

        // Assert
        expect(result.status, ApiResponseStatus.success);
        expect(result.result, isA<Map<String, dynamic>>());
        final resultMap = result.result as Map<String, dynamic>;
        expect(resultMap['token'], isNotEmpty);
        expect(resultMap['userId'], 'user-001');
      },
    );

    test(
      'call deve retornar sucesso mas com mensagem de erro para /auth/login com credenciais inválidas',
      () async {
        // Act
        final result = await mockHelper.call(
          endpoint: '/auth/login',
          body: {'email': 'wrong@test.com', 'password': 'wrong'},
        );

        // Assert
        expect(result.status, ApiResponseStatus.success);
        final resultMap = result.result as Map<String, dynamic>;
        expect(resultMap['error'], 'Usuário ou Senha Inválidos');
        expect(resultMap['token'], isEmpty);
      },
    );

    test('call deve retornar sucesso para /auth/reset-password', () async {
      // Act
      final result = await mockHelper.call(
        endpoint: '/auth/reset-password',
        body: {'email': 'user@test.com'},
      );

      // Assert
      expect(result.status, ApiResponseStatus.success);
      final resultMap = result.result as Map<String, dynamic>;
      expect(
        resultMap['message'],
        'E-mail de recuperação enviado com sucesso.',
      );
    });

    test(
      'call deve retornar sucesso e dados corretos para /home/transactions',
      () async {
        // Act
        final result = await mockHelper.call(endpoint: '/home/transactions');

        // Assert
        expect(result.status, ApiResponseStatus.success);
        final resultMap = result.result as Map<String, dynamic>;
        expect(resultMap['balance'], isNotNull);
        expect(resultMap['transactions'], isA<List>());
        expect((resultMap['transactions'] as List).length, 7);
      },
    );

    test(
      'call deve retornar sucesso e dados corretos para /mass-data',
      () async {
        // Act
        final result = await mockHelper.call(endpoint: '/mass-data');

        // Assert
        expect(result.status, ApiResponseStatus.success);
        final resultMap = result.result as Map<String, dynamic>;
        expect(resultMap['data'], isA<List>());
        expect((resultMap['data'] as List).length, 2);
      },
    );
  });
}

---
description: Gera o esqueleto de testes unitários para um DataSource seguindo o padrão estrito de Mocktail e os 5 cenários obrigatórios.
---

# Geração de Testes Unitários de DataSource

Este workflow automatiza e padroniza a criação de arquivos de teste para a camada de DataSources, garantindo conformidade com a convenção do projeto que utiliza o `ApiServiceMock` com a abordagem pura do **Mocktail**.

---

## 📋 Padrão de Estrutura de Teste

Todo arquivo de testes de DataSource deve seguir esta estrutura básica:

```dart
import 'package:flutter_template/core/enums/api_response_status_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/core/entities/api_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Imports dos mocks centralizados
import '../../../../mock_utils/api_service_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

// Imports da Feature
import 'package:flutter_template/features/SUA_FEATURE/data/datasources/SEU_datasource.dart';
import 'package:flutter_template/features/SUA_FEATURE/data/models/SEU_model.dart';
import 'package:flutter_template/core/services/apis/api_endpoints.dart';

void main() {
  late FirebaseCrashlyticsMock firebaseCrashlyticsMock;
  late ApiServiceMock apiServiceMock;
  late SeuDatasource datasource;

  setUp(() {
    firebaseCrashlyticsMock = FirebaseCrashlyticsMock();
    apiServiceMock = ApiServiceMock();

    datasource = SeuDatasource(
      apiService: apiServiceMock,
      firebaseCrashlytics: firebaseCrashlyticsMock,
    );
  });

  group('SeuDatasource', () {
    test(
      'deve retornar SeuModel quando sucesso com map validos',
      () async {
        // Arrange
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.success,
            result: {
              'data': { ... }, // Dados mockados de sucesso
            },
          ),
        );

        // Act
        final result = await datasource.suaChamadaMetodo();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.seuEndpoint.url,
            request: any(named: 'request'),
            currentStackTrace: any(named: 'currentStackTrace'),
            devLog: any(named: 'devLog'),
            apiRequestTimeout: any(named: 'apiRequestTimeout'),
            useIsolateForDecode: any(named: 'useIsolateForDecode'),
          ),
        ).called(1);

        result.fold(
          (leftFailure) => fail('Deveria ser Right'),
          (rightResult) {
            expect(rightResult, isA<SeuModel>());
          },
        );
      },
    );

    test(
      'deve retornar Left com nulo quando der erro de parser',
      () async {
        // Arrange
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.success,
            result: { 'data': null }, // Força um erro de parser
          ),
        );
        firebaseCrashlyticsMock.setupDefaults(firebaseCrashlyticsMock);

        // Act
        final result = await datasource.suaChamadaMetodo();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.seuEndpoint.url,
            request: any(named: 'request'),
            currentStackTrace: any(named: 'currentStackTrace'),
            devLog: any(named: 'devLog'),
            apiRequestTimeout: any(named: 'apiRequestTimeout'),
            useIsolateForDecode: any(named: 'useIsolateForDecode'),
          ),
        ).called(1);
        result.fold(
          (leftFailure) => expect(leftFailure, isNull),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar TimeoutFailure quando estatus for errorTimeout',
      () async {
        // Arrange
        apiServiceMock.setupCall(
          ApiResponse(status: ApiResponseStatus.errorTimeout),
        );

        // Act
        final result = await datasource.suaChamadaMetodo();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.seuEndpoint.url,
            request: any(named: 'request'),
            currentStackTrace: any(named: 'currentStackTrace'),
            devLog: any(named: 'devLog'),
            apiRequestTimeout: any(named: 'apiRequestTimeout'),
            useIsolateForDecode: any(named: 'useIsolateForDecode'),
          ),
        ).called(1);
        result.fold(
          (leftFailure) => expect(leftFailure, isA<TimeoutFailure>()),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar SessionExpiredFailure quando estatus for errorSessionExpired',
      () async {
        // Arrange
        apiServiceMock.setupCall(
          ApiResponse(status: ApiResponseStatus.errorSessionExpired),
        );

        // Act
        final result = await datasource.suaChamadaMetodo();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.seuEndpoint.url,
            request: any(named: 'request'),
            currentStackTrace: any(named: 'currentStackTrace'),
            devLog: any(named: 'devLog'),
            apiRequestTimeout: any(named: 'apiRequestTimeout'),
            useIsolateForDecode: any(named: 'useIsolateForDecode'),
          ),
        ).called(1);
        result.fold(
          (leftFailure) => expect(leftFailure, isA<SessionExpiredFailure>()),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar Left com nulo quando for qualquer outro erro de API',
      () async {
        // Arrange
        apiServiceMock.setupCall(
          ApiResponse(status: ApiResponseStatus.errorGeneric),
        );

        // Act
        final result = await datasource.getClientsList();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.seuEndpoint.url,
            request: any(named: 'request'),
            currentStackTrace: any(named: 'currentStackTrace'),
            devLog: any(named: 'devLog'),
            apiRequestTimeout: any(named: 'apiRequestTimeout'),
            useIsolateForDecode: any(named: 'useIsolateForDecode'),
          ),
        ).called(1);
        result.fold(
          (leftFailure) => expect(leftFailure, isNull),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );
  });
}
```

---

## 🚀 Como Invocar este Workflow

Para criar testes de um novo DataSource seguindo este padrão:

1. Digite `/generate_datasource_test` no chat.
2. Informe o **nome da Feature**, o **nome do DataSource** e o **endpoint** correspondente.
3. O agente criará automaticamente o arquivo no caminho correto sob `/test/features/...` estruturado exatamente como o template acima.

import 'package:flutter_template/core/enums/api_response_status_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/core/entities/api_response.dart';
import 'package:flutter_template/core/services/apis/api_endpoints.dart';
import 'package:flutter_template/features/home/data/datasources/home_datasource.dart';
import 'package:flutter_template/features/home/domain/entities/entities_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Mocks centralizados
import '../../../../mock_utils/api_service_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

void main() {
  late FirebaseCrashlyticsMock firebaseCrashlyticsMock;
  late ApiServiceMock apiServiceMock;
  late HomeDatasource datasource;

  setUp(() {
    firebaseCrashlyticsMock = FirebaseCrashlyticsMock();
    apiServiceMock = ApiServiceMock();

    datasource = HomeDatasource(
      apiService: apiServiceMock,
      firebaseCrashlytics: firebaseCrashlyticsMock,
    );
  });

  group('HomeDatasource', () {
    test(
      'deve retornar HomeDataEntity quando sucesso com map validos',
      () async {
        // Arrange
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.success,
            result: {
              'balance': {'available': 100.0, 'incomes': 20.0, 'expenses': 10.0},
              'transactions': [],
            },
          ),
        );

        // Act
        final result = await datasource.getHomeTransactonsData();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getTransactions.url,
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
            expect(rightResult, isA<HomeDataEntity>());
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
            result: {
              'balance': 'invalido', // Provocará erro no parsing do balance
            },
          ),
        );
        firebaseCrashlyticsMock.setupDefaults(firebaseCrashlyticsMock);

        // Act
        final result = await datasource.getHomeTransactonsData();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getTransactions.url,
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
        final result = await datasource.getHomeTransactonsData();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getTransactions.url,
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
        final result = await datasource.getHomeTransactonsData();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getTransactions.url,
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
        final result = await datasource.getHomeTransactonsData();

        // Assert
        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getTransactions.url,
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

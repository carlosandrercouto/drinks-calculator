import 'dart:convert';

import 'package:drinks_calculator/core/entities/api_response.dart';
import 'package:drinks_calculator/core/enums/api_response_status_enum.dart';
import 'package:drinks_calculator/core/errors/session_expired_failure.dart';
import 'package:drinks_calculator/core/errors/timeout_failure.dart';
import 'package:drinks_calculator/core/services/hive_cache_service/hive_cache_service.dart';
import 'package:drinks_calculator/features/calculator/data/datasources/calculator_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/api_service_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

class MockHiveCacheService extends Mock implements HiveCacheService {}

void main() {
  late ApiServiceMock apiServiceMock;
  late MockHiveCacheService hiveCacheMock;
  late FirebaseCrashlyticsMock crashlyticsMock;
  late DateTime currentNow;
  late CalculatorDatasource datasource;

  const Map<String, dynamic> validBeerPayload = {
    'categoryId': 'beer',
    'titleKey': 'category_beer',
    'order': 1,
    'allowCustomPackages': true,
    'defaultCustomSlots': 1,
    'packages': [
      {
        'id': 'beer_litrao_1000',
        'nameKey': 'pkg_beer_litrao',
        'volumeMl': 1000,
        'iconKey': 'beer_litrao',
        'defaultMultiplier': 1,
        'order': 1,
      },
    ],
  };

  const Map<String, dynamic> validIndexPayload = {
    'categories': [
      {
        'categoryId': 'beer',
        'titleKey': 'category_beer',
        'endpoint': '/v1/beverages/categories/beer',
        'order': 1,
      },
    ],
  };

  setUpAll(() {
    registerFallbackValue(HiveCacheServiceKeys.sduiCategoriesIndex);
  });

  setUp(() {
    apiServiceMock = ApiServiceMock();
    hiveCacheMock = MockHiveCacheService();
    crashlyticsMock = FirebaseCrashlyticsMock();
    crashlyticsMock.setupDefaults(crashlyticsMock);
    currentNow = DateTime.utc(2026, 12, 4, 12, 0);

    when(
      () => hiveCacheMock.getValue(
        key: any(named: 'key'),
        suffix: any(named: 'suffix'),
      ),
    ).thenReturn(null);
    when(
      () => hiveCacheMock.saveValue(
        key: any(named: 'key'),
        value: any(named: 'value'),
        suffix: any(named: 'suffix'),
      ),
    ).thenAnswer((_) async {});

    datasource = CalculatorDatasource(
      apiService: apiServiceMock,
      hiveCacheService: hiveCacheMock,
      firebaseCrashlytics: crashlyticsMock,
      clock: () => currentNow,
    );
  });

  tearDown(() {
    reset(apiServiceMock);
    reset(hiveCacheMock);
    reset(crashlyticsMock);
  });

  group('CalculatorDatasource — getCategoryCatalog (5 cenários + Hive Cache 24h)', () {
    test('1. Sucesso na API deve mapear Model e gravar cache no Hive com chave tipada', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.success, result: validBeerPayload),
      );

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Esperava Right'),
        (catalog) {
          expect(catalog.categoryId, 'beer');
          expect(catalog.packages.length, 1);
        },
      );
      verify(
        () => apiServiceMock(
          endpoint: '/v1/beverages/categories/beer',
          request: any(named: 'request'),
          devLog: any(named: 'devLog'),
          currentStackTrace: any(named: 'currentStackTrace'),
        ),
      ).called(1);
      verify(
        () => hiveCacheMock.saveValue(
          key: HiveCacheServiceKeys.sduiBeerCatalog,
          value: any(named: 'value'),
          suffix: null,
        ),
      ).called(1);
    });

    test('2. Erro de parser / payload inválido sem cache deve registrar Crashlytics e retornar Left(null)', () async {
      apiServiceMock.setupCall(
        ApiResponse(
          status: ApiResponseStatus.success,
          result: const {'categoryId': 123, 'packages': 'bad'},
        ),
      );

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      expect(result.isLeft(), isTrue);
      result.fold((failure) => expect(failure, isNull), (_) => fail('Esperava Left'));
      verify(() => crashlyticsMock.recordError(any(), any())).called(1);
    });

    test('3. Timeout sem cache local deve retornar Left(TimeoutFailure)', () async {
      apiServiceMock.setupCall(ApiResponse(status: ApiResponseStatus.errorTimeout));

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      result.fold(
        (failure) => expect(failure, isA<TimeoutFailure>()),
        (_) => fail('Esperava TimeoutFailure'),
      );
    });

    test('4. Sessão expirada sem cache deve retornar Left(SessionExpiredFailure)', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.errorSessionExpired),
      );

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      result.fold(
        (failure) => expect(failure, isA<SessionExpiredFailure>()),
        (_) => fail('Esperava SessionExpiredFailure'),
      );
    });

    test('5. Erro genérico sem cache deve retornar Left(null)', () async {
      apiServiceMock.setupCall(ApiResponse(status: ApiResponseStatus.errorGeneric));

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      result.fold(
        (failure) => expect(failure, isNull),
        (_) => fail('Esperava Left(null)'),
      );
    });

    test('Cache válido (< 24h) no Hive deve retornar imediatamente sem chamar ApiService', () async {
      final freshEnvelope = jsonEncode({
        'cachedAt': currentNow.subtract(const Duration(hours: 6)).toIso8601String(),
        'payload': validBeerPayload,
      });
      when(
        () => hiveCacheMock.getValue(
          key: HiveCacheServiceKeys.sduiBeerCatalog,
          suffix: null,
        ),
      ).thenReturn(freshEnvelope);

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      expect(result.isRight(), isTrue);
      verifyNever(
        () => apiServiceMock(
          endpoint: any(named: 'endpoint'),
          request: any(named: 'request'),
          devLog: any(named: 'devLog'),
          currentStackTrace: any(named: 'currentStackTrace'),
        ),
      );
    });

    test('Cache expirado (>= 24h) com falha na API deve usar o cache do Hive como fallback offline', () async {
      final expiredEnvelope = jsonEncode({
        'cachedAt': currentNow.subtract(const Duration(hours: 30)).toIso8601String(),
        'payload': validBeerPayload,
      });
      when(
        () => hiveCacheMock.getValue(
          key: HiveCacheServiceKeys.sduiBeerCatalog,
          suffix: null,
        ),
      ).thenReturn(expiredEnvelope);
      apiServiceMock.setupCall(ApiResponse(status: ApiResponseStatus.errorTimeout));

      final result = await datasource.getCategoryCatalog(categoryId: 'beer');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Esperava fallback Right do cache'),
        (catalog) => expect(catalog.categoryId, 'beer'),
      );
    });
  });

  group('CalculatorDatasource — getCategoriesIndex', () {
    test('deve buscar índice na API, atualizar cache Hive e servir cache válido em chamadas subsequentes', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.success, result: validIndexPayload),
      );

      final firstResult = await datasource.getCategoriesIndex();
      expect(firstResult.isRight(), isTrue);

      final cachedJson = jsonEncode({
        'cachedAt': currentNow.subtract(const Duration(hours: 2)).toIso8601String(),
        'payload': validIndexPayload,
      });
      when(
        () => hiveCacheMock.getValue(key: HiveCacheServiceKeys.sduiCategoriesIndex),
      ).thenReturn(cachedJson);

      final secondResult = await datasource.getCategoriesIndex();
      expect(secondResult.isRight(), isTrue);
      verify(
        () => apiServiceMock(
          endpoint: '/v1/beverages/categories',
          request: any(named: 'request'),
          devLog: any(named: 'devLog'),
          currentStackTrace: any(named: 'currentStackTrace'),
        ),
      ).called(1);
    });

    test('deve retornar fallback do cache Hive quando getCategoriesIndex falhar na rede', () async {
      final expiredJson = jsonEncode({
        'cachedAt': currentNow.subtract(const Duration(hours: 28)).toIso8601String(),
        'payload': validIndexPayload,
      });
      when(
        () => hiveCacheMock.getValue(key: HiveCacheServiceKeys.sduiCategoriesIndex),
      ).thenReturn(expiredJson);
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.errorStatusCode),
      );

      final result = await datasource.getCategoriesIndex();
      expect(result.isRight(), isTrue);
    });
  });
}

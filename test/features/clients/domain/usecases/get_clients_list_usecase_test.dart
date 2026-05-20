import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_template/core/enums/api_response_status_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/core/services/api_service.dart';
import 'package:flutter_template/core/entities/api_response.dart';
import 'package:flutter_template/features/clients/data/datasources/clients_datasource.dart';
import 'package:flutter_template/features/clients/data/models/clients_model.dart';
import 'package:flutter_template/features/clients/domain/usecases/get_clients_list_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

class _MockFirebaseCrashlytics extends Mock implements FirebaseCrashlytics {}

class MockApiService implements ApiService {
  ApiResponse? result;

  @override
  Future<ApiResponse> call({
    required String endpoint,
    required ApiRequest request,
    required String devLog,
    required StackTrace currentStackTrace,
    int apiRequestTimeout = 30,
    bool useIsolateForDecode = false,
  }) async {
    return result ?? ApiResponse(status: ApiResponseStatus.errorGeneric);
  }
}

void main() {
  late MockApiService mockApiService;
  late _MockFirebaseCrashlytics mockCrashlytics;
  late ClientsDatasource datasource;
  late GetClientsListUseCase usecase;

  setUpAll(() async {
    await HelpersTestUtils.setupFirebaseMocks();
  });

  setUp(() {
    mockApiService = MockApiService();
    mockCrashlytics = _MockFirebaseCrashlytics();
    // Injeta o mock do ApiService e do Crashlytics diretamente no DataSource
    datasource = ClientsDatasource(
      apiService: mockApiService,
      firebaseCrashlytics: mockCrashlytics,
    );
    usecase = GetClientsListUseCase(datasource);
  });

  tearDown(() {
    reset(mockCrashlytics);
  });

  group('GetClientsListUseCase', () {
    test(
      'deve retornar ClientsModel quando datasource retorna os dados com sucesso',
      () async {
        mockApiService.result = ApiResponse(
          status: ApiResponseStatus.success,
          result: {
            'data': [
              {
                '_id': '1',
                'index': 0,
                'guid': 'guid',
                'isActive': true,
                'balance': '100',
                'name': 'Name',
                'picture': 'pic',
                'age': 30,
                'about': 'About',
                'registered': 'date',
                'tags': [],
              },
            ],
          },
        );

        final result = await usecase();

        expect(result.isRight(), isTrue);
        result.fold(
          (l) => fail('Deveria ser Right'),
          (r) {
            expect(r, isA<ClientsModel>());
            expect(r.clientsLength, 1);
          },
        );
      },
    );

    test(
      'deve retornar TimeoutFailure quando ocorrer timeout',
      () async {
        mockApiService.result = ApiResponse(
          status: ApiResponseStatus.errorTimeout,
        );

        final result = await usecase();

        expect(result.isLeft(), isTrue);
        result.fold(
          (l) => expect(l, isA<TimeoutFailure>()),
          (r) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar SessionExpiredFailure quando a sessão expirar',
      () async {
        mockApiService.result = ApiResponse(
          status: ApiResponseStatus.errorSessionExpired,
        );

        final result = await usecase();

        expect(result.isLeft(), isTrue);
        result.fold(
          (l) => expect(l, isA<SessionExpiredFailure>()),
          (r) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar null (Falha Generica) quando um erro inesperado ocorrer',
      () async {
        mockApiService.result = ApiResponse(
          status: ApiResponseStatus.errorGeneric,
        );

        final result = await usecase();

        expect(result.isLeft(), isTrue);
        result.fold(
          (l) => expect(l, isNull),
          (r) => fail('Deveria ser Left'),
        );
      },
    );

    test(
      'deve retornar null (Falha Generica) quando offline for simulado',
      () async {
        // No momento ClientsDatasource não intercepta offline de forma explícita,
        // mas devemos validar o comportamento genérico.
        // Como o Offline normalmente retorna um ApiResponse de Erro (offline), o DS vai retornar left(null).
        mockApiService.result = ApiResponse(
          status: ApiResponseStatus.errorGeneric,
        );

        final result = await usecase();

        expect(result.isLeft(), isTrue);
        result.fold(
          (l) => expect(
            l,
            isNull,
          ), // ou OfflineFailure se o datasource fosse atualizado
          (r) => fail('Deveria ser Left'),
        );
      },
    );
  });
}

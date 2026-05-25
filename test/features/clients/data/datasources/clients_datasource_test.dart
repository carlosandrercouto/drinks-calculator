import 'package:flutter_template/core/enums/api_response_status_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/core/services/apis/api_endpoints.dart';
import 'package:flutter_template/core/entities/api_response.dart';
import 'package:flutter_template/features/clients/data/datasources/clients_datasource.dart';
import 'package:flutter_template/features/clients/data/models/clients_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/api_service_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

void main() {
  late FirebaseCrashlyticsMock firebaseCrashlyticsMock;
  late ApiServiceMock apiServiceMock;
  late ClientsDatasource datasource;

  setUp(() {
    firebaseCrashlyticsMock = FirebaseCrashlyticsMock();
    apiServiceMock = ApiServiceMock();

    datasource = ClientsDatasource(
      apiService: apiServiceMock,
      firebaseCrashlytics: firebaseCrashlyticsMock,
    );
  });

  group('ClientsDatasource', () {
    test(
      'deve retornar ClientsModel quando sucesso com map validos',
      () async {
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.success,
            result: {
              'data': [
                {
                  '_id': '1',
                  'index': 0,
                  'guid': 'guid1',
                  'isActive': true,
                  'balance': '100',
                  'name': 'Client 1',
                  'picture': 'pic.jpg',
                  'age': 30,
                  'about': 'About',
                  'registered': '2023-01-01',
                  'tags': ['tag1'],
                },
              ],
            },
          ),
        );

        final result = await datasource.getClientsList();

        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getMassData.url,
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
            expect(rightResult, isA<ClientsModel>());
            expect(rightResult.clientsLength, 1);
            expect(rightResult.clientsList.first.name, 'Client 1');
          },
        );
      },
    );

    test(
      'deve retornar Left com nulo quando der erro de parser',
      () async {
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.success,
            result: {
              'data': [
                {
                  'GERAR_ERRO': null,
                },
              ],
            },
          ),
        );

        firebaseCrashlyticsMock.setupDefaults(firebaseCrashlyticsMock);

        final result = await datasource.getClientsList();

        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getMassData.url,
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
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.errorTimeout,
          ),
        );

        final result = await datasource.getClientsList();

        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getMassData.url,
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
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.errorSessionExpired,
          ),
        );

        final result = await datasource.getClientsList();

        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getMassData.url,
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
        apiServiceMock.setupCall(
          ApiResponse(
            status: ApiResponseStatus.errorGeneric,
          ),
        );

        final result = await datasource.getClientsList();

        verify(
          () => apiServiceMock.call(
            endpoint: ApiEndpoints.getMassData.url,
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

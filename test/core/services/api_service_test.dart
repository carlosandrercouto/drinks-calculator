import 'dart:async';
import 'dart:io';

import 'package:drinks_calculator/core/enums/api_request_type_enum.dart';
import 'package:drinks_calculator/core/enums/api_response_status_enum.dart';
import 'package:drinks_calculator/core/helpers/environment_helper.dart';
import 'package:drinks_calculator/core/services/api_service.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import '../helpers/helpers_test_utils.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockEnvironmentHelper extends Mock implements EnvironmentHelper {}

class MockFirebasePerformance extends Mock implements FirebasePerformance {}

class MockTrace extends Mock implements Trace {}

void main() {
  late MockHttpClient httpClientMock;
  late MockEnvironmentHelper envHelperMock;
  late MockFirebasePerformance performanceMock;
  late MockTrace traceMock;
  late ApiService apiService;

  setUpAll(() async {
    await HelpersTestUtils.setupFirebaseMocks();
    registerFallbackValue(Uri.parse('http://localhost:3000'));
  });

  setUp(() {
    httpClientMock = MockHttpClient();
    envHelperMock = MockEnvironmentHelper();
    performanceMock = MockFirebasePerformance();
    traceMock = MockTrace();

    when(() => envHelperMock.apiBaseUrl).thenReturn('http://localhost:3000');
    when(() => performanceMock.newTrace(any())).thenReturn(traceMock);
    when(() => traceMock.start()).thenAnswer((_) async {});
    when(() => traceMock.stop()).thenAnswer((_) async {});
    when(() => traceMock.putAttribute(any(), any())).thenReturn(null);

    apiService = ApiService(
      envHelper: envHelperMock,
      httpClient: httpClientMock,
      firebasePerformance: performanceMock,
    );
  });

  tearDown(() {
    reset(httpClientMock);
    reset(envHelperMock);
    reset(performanceMock);
    reset(traceMock);
  });

  group('ApiService', () {
    test('deve retornar success em GET 200, errorSessionExpired em POST 401 e errorStatusCode em PUT 500', () async {
      when(
        () => httpClientMock.get(any(), headers: any(named: 'headers')),
      ).thenAnswer((_) async => http.Response('{"ok": true}', 200));

      final okResp = await apiService(
        endpoint: '/v1/beverages/categories',
        request: ApiRequest(
          requestType: ApiRequestType.GET,
          params: const {'lang': 'pt'},
          body: const {},
        ),
        devLog: 'ApiServiceTest: GET',
        currentStackTrace: StackTrace.current,
      );
      expect(okResp.status, ApiResponseStatus.success);
      expect(okResp.result?['ok'], isTrue);

      when(
        () => httpClientMock.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{"error": "unauthorized"}', 401));

      final unauthResp = await apiService(
        endpoint: '/v1/auth',
        request: ApiRequest(requestType: ApiRequestType.POST, body: const {'a': 1}),
        devLog: 'ApiServiceTest: POST 401',
        currentStackTrace: StackTrace.current,
      );
      expect(unauthResp.status, ApiResponseStatus.errorSessionExpired);

      when(
        () => httpClientMock.put(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{"error": "boom"}', 500));

      final serverErrResp = await apiService(
        endpoint: '/v1/update',
        request: ApiRequest(requestType: ApiRequestType.PUT, body: const {'a': 2}),
        devLog: 'ApiServiceTest: PUT 500',
        currentStackTrace: StackTrace.current,
      );
      expect(serverErrResp.status, ApiResponseStatus.errorStatusCode);
    });

    test('deve mapear TimeoutException, SocketException, FormatException e erro desconhecido', () async {
      when(() => httpClientMock.get(any(), headers: any(named: 'headers'))).thenThrow(TimeoutException('timeout'));
      final t1 = await apiService(
        endpoint: '/v1/test',
        request: ApiRequest(requestType: ApiRequestType.GET, body: const {}),
        devLog: 'timeout',
        currentStackTrace: StackTrace.current,
      );
      expect(t1.status, ApiResponseStatus.errorTimeout);

      when(() => httpClientMock.get(any(), headers: any(named: 'headers'))).thenThrow(const SocketException('offline'));
      final t2 = await apiService(
        endpoint: '/v1/test',
        request: ApiRequest(requestType: ApiRequestType.GET, body: const {}),
        devLog: 'socket',
        currentStackTrace: StackTrace.current,
      );
      expect(t2.status, ApiResponseStatus.errorTimeout);

      when(
        () => httpClientMock.get(any(), headers: any(named: 'headers')),
      ).thenAnswer((_) async => http.Response('{bad_json', 200));
      final t3 = await apiService(
        endpoint: '/v1/test',
        request: ApiRequest(requestType: ApiRequestType.GET, body: const {}),
        devLog: 'format',
        currentStackTrace: StackTrace.current,
      );
      expect(t3.status, ApiResponseStatus.errorJsonDecode);

      when(() => httpClientMock.get(any(), headers: any(named: 'headers'))).thenThrow(StateError('unexpected'));
      final t4 = await apiService(
        endpoint: '/v1/test',
        request: ApiRequest(requestType: ApiRequestType.GET, body: const {}),
        devLog: 'generic',
        currentStackTrace: StackTrace.current,
      );
      expect(t4.status, ApiResponseStatus.errorGeneric);
    });
  });
}

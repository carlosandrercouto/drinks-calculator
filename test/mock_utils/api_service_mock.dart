import 'package:drinks_calculator/core/entities/api_response.dart';
import 'package:drinks_calculator/core/services/api_service.dart';
import 'package:mocktail/mocktail.dart';

class FakeApiRequest extends Fake implements ApiRequest {}

class FakeStackTrace extends Fake implements StackTrace {}

class ApiServiceMock extends Mock implements ApiService {
  ApiServiceMock() {
    _registerFallbacks();
  }

  static bool _fallbacksRegistered = false;

  static void _registerFallbacks() {
    if (!_fallbacksRegistered) {
      registerFallbackValue(FakeApiRequest());
      registerFallbackValue(FakeStackTrace());
      _fallbacksRegistered = true;
    }
  }

  /// Mocka resposta para chamada genérica da API
  void setupCall(ApiResponse response) {
    _registerFallbacks();
    when(
      () => call(
        endpoint: any(named: 'endpoint'),
        request: any(named: 'request'),
        currentStackTrace: any(named: 'currentStackTrace'),
        devLog: any(named: 'devLog'),
        apiRequestTimeout: any(named: 'apiRequestTimeout'),
        useIsolateForDecode: any(named: 'useIsolateForDecode'),
      ),
    ).thenAnswer((_) async => response);
  }
}

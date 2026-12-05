import 'package:drinks_calculator/core/enums/error_state_type_enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorStateType', () {
    test('deve conter as mensagens corretas para cada tipo de erro', () {
      expect(ErrorStateType.timeout.message, 'error_timeout');
      expect(ErrorStateType.noInternetConnection.message, 'error_no_internet_connection');
      expect(ErrorStateType.sessionExpired.message, 'error_session_expired');
      expect(ErrorStateType.genericError.message, 'error_generic');
    });
  });
}

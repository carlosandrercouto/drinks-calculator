import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginErrorType', () {
    test('deve conter as mensagens corretas de erro e códigos do Firebase', () {
      expect(LoginErrorType.userNotFound.errorMessage, 'error_login_user_not_found');
      expect(LoginErrorType.userNotFound.firebaseAuthErrorMessage, 'user-not-found');

      expect(LoginErrorType.wrongPassword.errorMessage, 'error_login_wrong_password');
      expect(LoginErrorType.wrongPassword.firebaseAuthErrorMessage, 'wrong-password');

      expect(LoginErrorType.invalidUserOrPassword.errorMessage, 'error_login_invalid_user_or_password');
      expect(LoginErrorType.invalidUserOrPassword.firebaseAuthErrorMessage, 'invalid-credential');

      expect(LoginErrorType.inactiveUser.errorMessage, 'error_login_inactive_user');
      expect(LoginErrorType.inactiveUser.firebaseAuthErrorMessage, 'user-disabled');

      expect(LoginErrorType.genericError.errorMessage, 'error_login_generic');
      expect(LoginErrorType.genericError.firebaseAuthErrorMessage, '');
    });

    group('fromString', () {
      test('deve retornar o LoginErrorType correspondente para um código do firebase válido', () {
        expect(LoginErrorType.fromString('user-not-found'), LoginErrorType.userNotFound);
        expect(LoginErrorType.fromString('wrong-password'), LoginErrorType.wrongPassword);
        expect(LoginErrorType.fromString('invalid-credential'), LoginErrorType.invalidUserOrPassword);
        expect(LoginErrorType.fromString('user-disabled'), LoginErrorType.inactiveUser);
      });

      test('deve retornar genericError como fallback quando o código for inválido ou nulo', () {
        expect(LoginErrorType.fromString('firebase-error-qualquer'), LoginErrorType.genericError);
        expect(LoginErrorType.fromString(null), LoginErrorType.genericError);
      });
    });
  });
}

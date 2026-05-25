import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/features/login/domain/entities/login_error_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late LoginErrorData entity;

  setUpAll(() {
    entity = const LoginErrorData(
      errorType: LoginErrorType.invalidUserOrPassword,
    );
  });

  group('LoginErrorData Entity', () {
    test('Check type', () {
      expect(entity, allOf([isA<LoginErrorData>()]));
      expect(entity.errorType, allOf([isA<LoginErrorType>()]));
      expect(entity.props, allOf([isA<List>()]));
    });
  });
}

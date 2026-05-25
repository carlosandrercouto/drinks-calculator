import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/features/login/domain/entities/user_login_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late UserLoginData entity;

  setUpAll(() {
    entity = const UserLoginData(
      token: 'token1',
      userId: 'ui1',
      name: 'Dev',
      email: 'dev@test.local',
      error: LoginErrorType.invalidUserOrPassword,
    );
  });

  group('UserLoginData Entity', () {
    test('Check type', () {
      expect(entity, allOf([isA<UserLoginData>()]));
      expect(entity.token, allOf([isA<String>()]));
      expect(entity.userId, allOf([isA<String>()]));
      expect(entity.name, allOf([isA<String>()]));
      expect(entity.email, allOf([isA<String>()]));
      expect(entity.error, allOf([isA<LoginErrorType>()]));
      expect(entity.props, allOf([isA<List>()]));
    });
  });
}

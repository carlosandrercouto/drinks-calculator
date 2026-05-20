import 'package:flutter_template/features/login/domain/entities/user_login_data.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  group('UserLoginData Entity', () {
    test(
      'deve suportar comparação de valor via Equatable',
      () {
        const entity1 = UserLoginData(
          token: 'token1',
          userId: 'ui1',
          name: 'Dev',
          email: 'dev@test.local',
        );

        const entity2 = UserLoginData(
          token: 'token1',
          userId: 'ui1',
          name: 'Dev',
          email: 'dev@test.local',
        );

        const differentEntity = UserLoginData(
          token: 'token2',
          userId: 'ui2',
          name: 'Dev 2',
          email: 'dev2@test.local',
        );

        HelpersTestUtils.testObjectEquality(
          baseObject: entity1,
          equalObject: entity2,
          differentObject: differentEntity,
        );
      },
    );
  });
}

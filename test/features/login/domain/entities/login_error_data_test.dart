import 'package:flutter_template/core/enums/login_error_type_enum.dart';
import 'package:flutter_template/features/login/domain/entities/login_error_data.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  group('LoginErrorData Entity', () {
    test(
      'deve suportar comparação de valor via Equatable',
      () {
        const entity1 = LoginErrorData(
          errorType: LoginErrorType.invalidUserOrPassword,
        );
        const entity2 = LoginErrorData(
          errorType: LoginErrorType.invalidUserOrPassword,
        );
        const differentEntity = LoginErrorData(
          errorType: LoginErrorType.genericError,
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

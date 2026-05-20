import 'package:flutter_template/features/home/domain/entities/balance_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  group('BalanceEntity', () {
    test('deve suportar comparação de valor via Equatable', () {
      const entity1 = BalanceEntity(
        available: 100.0,
        incomes: 50.0,
        expenses: 10.0,
      );

      const entity2 = BalanceEntity(
        available: 100.0,
        incomes: 50.0,
        expenses: 10.0,
      );

      const differentEntity = BalanceEntity(
        available: 200.0,
        incomes: 50.0,
        expenses: 10.0,
      );

      HelpersTestUtils.testObjectEquality(
        baseObject: entity1,
        equalObject: entity2,
        differentObject: differentEntity,
      );
    });
  });
}

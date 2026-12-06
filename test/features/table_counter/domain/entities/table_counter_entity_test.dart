import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  late TableCounterEntity entity;

  setUpAll(() {
    entity = const TableCounterEntity(
      billTotal: 450.0,
      peopleCount: 4,
      serviceFeePercent: 10.0,
    );
  });

  group('TableCounterEntity', () {
    test('Check type e cálculo exato de subtotal, serviceFeeAmount, totalAmount e amountPerPerson', () {
      expect(entity, allOf([isA<TableCounterEntity>()]));
      expect(entity.billTotal, isA<double>());
      expect(entity.peopleCount, isA<int>());
      expect(entity.serviceFeePercent, isA<double>());
      expect(entity.props, isA<List>());

      // 450.00 + 10% (45.00) = 495.00 -> / 4 = 123.75
      expect(entity.subtotal, closeTo(450.0, 0.001));
      expect(entity.serviceFeeAmount, closeTo(45.0, 0.001));
      expect(entity.totalAmount, closeTo(495.0, 0.001));
      expect(entity.amountPerPerson, closeTo(123.75, 0.001));
    });

    test('deve proteger divisão quando peopleCount for menor que 1 e validar Equatable', () {
      final zeroPeople = entity.copyWith(peopleCount: 0);
      expect(zeroPeople.amountPerPerson, closeTo(495.0, 0.001));

      HelpersTestUtils.testObjectEquality<TableCounterEntity>(
        baseObject: entity,
        equalObject: entity.copyWith(),
        differentObject: entity.copyWith(billTotal: 300.0),
      );
    });
  });
}

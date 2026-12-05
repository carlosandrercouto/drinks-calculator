import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  late TableCounterEntity entity;

  setUpAll(() {
    entity = const TableCounterEntity(
      count: 12,
      unitPrice: 7.50,
      peopleCount: 4,
      serviceFeePercent: 10.0,
    );
  });

  group('TableCounterEntity', () {
    test('Check type e cálculo exato de subtotal, totalAmount e amountPerPerson', () {
      expect(entity, allOf([isA<TableCounterEntity>()]));
      expect(entity.count, isA<int>());
      expect(entity.unitPrice, isA<double>());
      expect(entity.peopleCount, isA<int>());
      expect(entity.serviceFeePercent, isA<double>());
      expect(entity.props, isA<List>());

      // 12 * 7.50 = 90.00 -> +10% = 99.00 -> / 4 = 24.75
      expect(entity.subtotal, closeTo(90.0, 0.001));
      expect(entity.totalAmount, closeTo(99.0, 0.001));
      expect(entity.amountPerPerson, closeTo(24.75, 0.001));
    });

    test('deve proteger divisão quando peopleCount for menor que 1 e validar Equatable', () {
      final zeroPeople = entity.copyWith(peopleCount: 0);
      expect(zeroPeople.amountPerPerson, closeTo(99.0, 0.001));

      HelpersTestUtils.testObjectEquality<TableCounterEntity>(
        baseObject: entity,
        equalObject: entity.copyWith(),
        differentObject: entity.copyWith(count: 5),
      );
    });
  });
}

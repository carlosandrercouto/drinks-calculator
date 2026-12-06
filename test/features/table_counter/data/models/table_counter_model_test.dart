import 'package:drinks_calculator/features/table_counter/data/models/table_counter_model.dart';
import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const Map<String, dynamic> validMap = {
    'billTotal': 450.0,
    'peopleCount': 4,
    'serviceFeePercent': 10.0,
  };

  const Map<String, dynamic> legacyMapWithoutBillTotal = {
    'count': 12,
    'unitPrice': 7.5,
    'peopleCount': 3,
    'serviceFeePercent': 12.0,
  };

  group('TableCounterModel', () {
    test('Check type and if not null', () {
      final model = TableCounterModel.fromMap(map: validMap);
      expect(model, isA<TableCounterEntity>());
      expect(model.props, isNotEmpty);
    });

    test('Check returned data, clamp de valores, retrocompatibilidade, fromEntity e toMap', () {
      final model = TableCounterModel.fromMap(map: validMap);
      expect(model.billTotal, 450.0);
      expect(model.peopleCount, 4);
      expect(model.serviceFeePercent, 10.0);
      expect(model.toMap(), validMap);

      // Retrocompatibilidade para JSON legado sem billTotal
      final legacyModel = TableCounterModel.fromMap(map: legacyMapWithoutBillTotal);
      expect(legacyModel.billTotal, 0.0);
      expect(legacyModel.peopleCount, 3);
      expect(legacyModel.serviceFeePercent, 12.0);

      final clampedMin = TableCounterModel.fromMap(
        map: const {
          'billTotal': -5.0,
          'peopleCount': 0,
          'serviceFeePercent': -2.0,
        },
      );
      expect(clampedMin.billTotal, 0.0);
      expect(clampedMin.peopleCount, 1);
      expect(clampedMin.serviceFeePercent, 0.0);

      final clampedMax = TableCounterModel.fromMap(
        map: const {
          'billTotal': 100.0,
          'peopleCount': 150,
          'serviceFeePercent': 10.0,
        },
      );
      expect(clampedMax.peopleCount, 99);

      final fromEntity = TableCounterModel.fromEntity(model);
      expect(fromEntity, model);
    });
  });
}

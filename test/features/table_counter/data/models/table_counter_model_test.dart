import 'package:drinks_calculator/features/table_counter/data/models/table_counter_model.dart';
import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const Map<String, dynamic> validMap = {
    'count': 12,
    'unitPrice': 7.5,
    'peopleCount': 4,
    'serviceFeePercent': 10.0,
  };

  group('TableCounterModel', () {
    test('Check type and if not null', () {
      final model = TableCounterModel.fromMap(map: validMap);
      expect(model, isA<TableCounterEntity>());
      expect(model.props, isNotEmpty);
    });

    test('Check returned data, clamp de valores negativos, fromEntity e toMap', () {
      final model = TableCounterModel.fromMap(map: validMap);
      expect(model.toMap(), validMap);

      final clamped = TableCounterModel.fromMap(
        map: const {
          'count': -3,
          'unitPrice': -5.0,
          'peopleCount': 0,
          'serviceFeePercent': -2.0,
        },
      );
      expect(clamped.count, 0);
      expect(clamped.unitPrice, 0.0);
      expect(clamped.peopleCount, 1);
      expect(clamped.serviceFeePercent, 0.0);

      final fromEntity = TableCounterModel.fromEntity(model);
      expect(fromEntity, model);
    });
  });
}

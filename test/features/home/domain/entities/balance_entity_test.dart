import 'package:flutter_template/features/home/domain/entities/balance_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BalanceEntity entity;

  setUpAll(() {
    entity = const BalanceEntity(
      available: 100.0,
      incomes: 50.0,
      expenses: 10.0,
    );
  });

  group('BalanceEntity', () {
    test('Check type', () {
      expect(entity, allOf([isA<BalanceEntity>()]));
      expect(entity.available, allOf([isA<double>()]));
      expect(entity.incomes, allOf([isA<double>()]));
      expect(entity.expenses, allOf([isA<double>()]));
      expect(entity.props, allOf([isA<List>()]));
    });
  });
}

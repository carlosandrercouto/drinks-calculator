import 'package:flutter_template/features/home/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransactionEntity entity;
  late DateTime testDate;

  setUpAll(() {
    testDate = DateTime(2024, 05, 01);
    entity = TransactionEntity(
      id: '123',
      name: 'Supermercado',
      amount: 80.0,
      date: testDate,
    );
  });

  group('TransactionEntity', () {
    test('Check type', () {
      expect(entity, allOf([isA<TransactionEntity>()]));
      expect(entity.id, allOf([isA<String>()]));
      expect(entity.name, allOf([isA<String>()]));
      expect(entity.amount, allOf([isA<double>()]));
      expect(entity.date, allOf([isA<DateTime>()]));
      expect(entity.props, allOf([isA<List>()]));
    });
  });
}

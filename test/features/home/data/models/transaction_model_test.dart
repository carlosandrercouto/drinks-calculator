import 'package:flutter_template/features/home/data/models/transaction_model.dart';
import 'package:flutter_template/features/home/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransactionModel model;

  final mockJson = {
    'id': 'abc-123',
    'name': 'Compra no Mercado',
    'amount': 250.75,
    'date': '2024-03-15T10:30:00Z',
  };

  setUpAll(() {
    model = TransactionModel.fromMap(map: mockJson);
  });

  group('TransactionModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<TransactionEntity>()]));
      expect(model.id, allOf([isA<String>()]));
      expect(model.name, allOf([isA<String>()]));
      expect(model.amount, allOf([isA<double>()]));
      expect(model.date, allOf([isA<DateTime>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.id, allOf([equals('abc-123')]));
      expect(model.name, allOf([equals('Compra no Mercado')]));
      expect(model.amount, allOf([equals(250.75)]));
      expect(model.date, allOf([equals(DateTime.parse('2024-03-15T10:30:00Z'))]));
      expect(model.props, allOf([isA<List>()]));
    });
  });
}

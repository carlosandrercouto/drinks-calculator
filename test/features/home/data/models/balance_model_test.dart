import 'package:flutter_template/features/home/data/models/balance_model.dart';
import 'package:flutter_template/features/home/domain/entities/balance_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BalanceModel model;

  final mockJson = {
    'available': 1500.50,
    'incomes': 2000.0,
    'expenses': 499.5,
  };

  setUpAll(() {
    model = BalanceModel.fromMap(map: mockJson);
  });

  group('BalanceModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<BalanceEntity>()]));
      expect(model.available, allOf([isA<double>()]));
      expect(model.incomes, allOf([isA<double>()]));
      expect(model.expenses, allOf([isA<double>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.available, allOf([equals(1500.50)]));
      expect(model.incomes, allOf([equals(2000.0)]));
      expect(model.expenses, allOf([equals(499.5)]));
      expect(model.props, allOf([isA<List>()]));
    });
  });
}

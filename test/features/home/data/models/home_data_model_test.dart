import 'package:flutter_template/features/home/data/models/home_data_model.dart';
import 'package:flutter_template/features/home/data/models/balance_model.dart';
import 'package:flutter_template/features/home/data/models/transaction_model.dart';
import 'package:flutter_template/features/home/domain/entities/home_data_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HomeDataModel model;

  final mockJson = {
    'balance': {
      'available': 1500.50,
      'incomes': 2000.0,
      'expenses': 499.5,
    },
    'transactions': [
      {
        'id': '1',
        'name': 'Test 1',
        'amount': 25.0,
        'date': '2024-03-15T10:30:00Z',
      },
    ],
  };

  setUpAll(() {
    model = HomeDataModel.fromMap(map: mockJson);
  });

  group('HomeDataModel', () {
    test('Check type and if not null', () {
      expect(model, allOf([isA<HomeDataEntity>()]));
      expect(model.balance, allOf([isA<BalanceModel>()]));
      expect(model.transactionsList, allOf([isA<List<TransactionModel>>()]));
      expect(model.props, allOf([isA<List>()]));
    });

    test('Check returned data', () async {
      expect(model.balance.available, allOf([equals(1500.50)]));
      expect(model.transactionsList.length, allOf([equals(1)]));
      expect(model.transactionsList.first.id, allOf([equals('1')]));
      expect(model.transactionsList.first.name, allOf([equals('Test 1')]));
      expect(model.props, allOf([isA<List>()]));
    });
  });
}

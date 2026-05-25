import 'package:flutter_template/features/home/domain/entities/balance_entity.dart';
import 'package:flutter_template/features/home/domain/entities/home_data_entity.dart';
import 'package:flutter_template/features/home/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HomeDataEntity entity;
  late BalanceEntity balance;
  late List<TransactionEntity> transactions;

  setUpAll(() {
    balance = const BalanceEntity(available: 10, incomes: 20, expenses: 5);
    transactions = <TransactionEntity>[];

    entity = HomeDataEntity(
      balance: balance,
      transactionsList: transactions,
    );
  });

  group('HomeDataEntity', () {
    test('Check type', () {
      expect(entity, allOf([isA<HomeDataEntity>()]));
      expect(entity.balance, allOf([isA<BalanceEntity>()]));
      expect(entity.transactionsList, allOf([isA<List<TransactionEntity>>()]));
      expect(entity.props, allOf([isA<List>()]));
    });
  });
}

import 'package:flutter_template/features/home/domain/entities/balance_entity.dart';
import 'package:flutter_template/features/home/domain/entities/home_data_entity.dart';
import 'package:flutter_template/features/home/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  group('HomeDataEntity', () {
    test('deve suportar comparação de valor via Equatable', () {
      const balance = BalanceEntity(available: 10, incomes: 20, expenses: 5);
      final transactions = <TransactionEntity>[];

      final entity1 = HomeDataEntity(
        balance: balance,
        transactionsList: transactions,
      );

      final entity2 = HomeDataEntity(
        balance: balance,
        transactionsList: transactions,
      );

      const differentBalance = BalanceEntity(
        available: 99,
        incomes: 20,
        expenses: 5,
      );
      final differentEntity = HomeDataEntity(
        balance: differentBalance,
        transactionsList: transactions,
      );

      HelpersTestUtils.testObjectEquality(
        baseObject: entity1,
        equalObject: entity2,
        differentObject: differentEntity,
      );
    });
  });
}

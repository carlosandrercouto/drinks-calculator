import 'package:flutter_template/features/home/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  group('TransactionEntity', () {
    test(
      'deve suportar comparação de valor via Equatable',
      () {
        final data = DateTime(2024, 05, 01);

        final entity1 = TransactionEntity(
          id: '123',
          name: 'Supermercado',
          amount: 80.0,
          date: data,
        );

        final entity2 = TransactionEntity(
          id: '123',
          name: 'Supermercado',
          amount: 80.0,
          date: data,
        );

        final differentEntity = TransactionEntity(
          id: '999',
          name: 'Supermercado',
          amount: 80.0,
          date: data,
        );

        HelpersTestUtils.testObjectEquality(
          baseObject: entity1,
          equalObject: entity2,
          differentObject: differentEntity,
        );
      },
    );
  });
}

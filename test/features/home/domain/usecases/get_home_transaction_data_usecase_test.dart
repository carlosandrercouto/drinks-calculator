import 'package:dartz/dartz.dart';
import 'package:flutter_template/core/usecases/usecase.dart';
import 'package:flutter_template/features/home/domain/entities/balance_entity.dart';
import 'package:flutter_template/features/home/domain/entities/home_data_entity.dart';
import 'package:flutter_template/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_template/features/home/domain/usecases/get_home_transaction_data_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository mockRepository;
  late GetHomeTransactionDataUseCase usecase;

  setUpAll(() {
    mockRepository = MockHomeRepository();
    usecase = GetHomeTransactionDataUseCase(repository: mockRepository);
  });

  group('GetHomeTransactionDataUseCase', () {
    test(
      'Deve retornar sucesso',
      () async {
        // Arrange
        const tBalance = BalanceEntity(
          available: 100,
          incomes: 200,
          expenses: 100,
        );
        const tHomeData = HomeDataEntity(balance: tBalance, transactionsList: []);

        when(
          () => mockRepository.getHomeTransactonsData(),
        ).thenAnswer((_) async => const Right(tHomeData));

        // Act
        final result = await usecase(NoParams());

        // Assert
        verify(
          () => mockRepository.getHomeTransactonsData(),
        ).called(1);

        result.fold(
          (leftFailure) => fail('Deveria ser Right'),
          (rightResult) {
            expect(rightResult, equals(tHomeData));
          },
        );
      },
    );

    test(
      'Deve retornar erro',
      () async {
        // Arrange
        when(
          () => mockRepository.getHomeTransactonsData(),
        ).thenAnswer((_) async => const Left(null));

        // Act
        final result = await usecase(NoParams());

        // Assert
        verify(
          () => mockRepository.getHomeTransactonsData(),
        ).called(1);

        result.fold(
          (leftFailure) => expect(leftFailure, isNull),
          (rightResult) => fail('Deveria ser Left'),
        );
      },
    );
  });
}

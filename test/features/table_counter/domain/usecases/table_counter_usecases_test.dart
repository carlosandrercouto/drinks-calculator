import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/core/usecases/usecase.dart';
import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:drinks_calculator/features/table_counter/domain/repositories/table_counter_repository.dart';
import 'package:drinks_calculator/features/table_counter/domain/usecases/usecases_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

class MockTableCounterRepository extends Mock implements TableCounterRepository {}

void main() {
  late MockTableCounterRepository repositoryMock;
  late LoadTableCounterUseCase loadUseCase;
  late SaveTableCounterUseCase saveUseCase;
  late ResetTableCounterUseCase resetUseCase;

  const validEntity = TableCounterEntity(
    count: 6,
    unitPrice: 10.0,
    peopleCount: 2,
    serviceFeePercent: 10.0,
  );

  setUp(() {
    repositoryMock = MockTableCounterRepository();
    loadUseCase = LoadTableCounterUseCase(repository: repositoryMock);
    saveUseCase = SaveTableCounterUseCase(repository: repositoryMock);
    resetUseCase = ResetTableCounterUseCase(repository: repositoryMock);
  });

  tearDown(() {
    reset(repositoryMock);
  });

  group('TableCounter UseCases', () {
    test('LoadTableCounterUseCase deve retornar sucesso (Right) e falha (Left)', () async {
      when(() => repositoryMock.loadTableCounter()).thenAnswer((_) async => const Right(validEntity));

      final ok = await loadUseCase(NoParams());
      expect(ok.isRight(), isTrue);
      verify(() => repositoryMock.loadTableCounter()).called(1);

      when(() => repositoryMock.loadTableCounter()).thenAnswer((_) async => const Left(null));

      final err = await loadUseCase(NoParams());
      expect(err.isLeft(), isTrue);
    });

    test('SaveTableCounterUseCase deve retornar sucesso (Right) e falha (Left)', () async {
      when(
        () => repositoryMock.saveTableCounter(entity: validEntity),
      ).thenAnswer((_) async => const Right(validEntity));

      final ok = await saveUseCase(const SaveTableCounterParams(entity: validEntity));
      expect(ok.isRight(), isTrue);
      verify(() => repositoryMock.saveTableCounter(entity: validEntity)).called(1);

      when(() => repositoryMock.saveTableCounter(entity: validEntity)).thenAnswer((_) async => const Left(null));

      final err = await saveUseCase(const SaveTableCounterParams(entity: validEntity));
      expect(err.isLeft(), isTrue);

      HelpersTestUtils.testObjectEquality<SaveTableCounterParams>(
        baseObject: const SaveTableCounterParams(entity: validEntity),
        equalObject: const SaveTableCounterParams(entity: validEntity),
        differentObject: const SaveTableCounterParams(entity: TableCounterEntity()),
      );
    });

    test('ResetTableCounterUseCase deve retornar sucesso (Right) e falha (Left)', () async {
      when(() => repositoryMock.resetTableCounter()).thenAnswer((_) async => const Right(TableCounterEntity()));

      final ok = await resetUseCase(NoParams());
      expect(ok.isRight(), isTrue);
      verify(() => repositoryMock.resetTableCounter()).called(1);

      when(() => repositoryMock.resetTableCounter()).thenAnswer((_) async => const Left(null));

      final err = await resetUseCase(NoParams());
      expect(err.isLeft(), isTrue);
    });
  });
}

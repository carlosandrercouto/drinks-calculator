import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:drinks_calculator/features/table_counter/domain/repositories/table_counter_repository.dart';
import 'package:drinks_calculator/features/table_counter/presentation/bloc/table_counter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

class MockTableCounterRepository extends Mock implements TableCounterRepository {}

void main() {
  late MockTableCounterRepository repositoryMock;

  setUpAll(() {
    registerFallbackValue(const TableCounterEntity());
  });

  setUp(() {
    repositoryMock = MockTableCounterRepository();
  });

  tearDown(() {
    reset(repositoryMock);
  });

  group('TableCounterBloc', () {
    blocTest<TableCounterBloc, TableCounterState>(
      'deve carregar conta, incrementar e decrementar pessoas com trava em 1, atualizar campos e resetar',
      build: () {
        when(() => repositoryMock.loadTableCounter()).thenAnswer((_) async => const Right(TableCounterEntity()));
        when(
          () => repositoryMock.saveTableCounter(entity: any(named: 'entity')),
        ).thenAnswer(
          (invocation) async => Right(
            invocation.namedArguments[#entity] as TableCounterEntity,
          ),
        );
        when(() => repositoryMock.resetTableCounter()).thenAnswer((_) async => const Right(TableCounterEntity()));
        return TableCounterBloc(repository: repositoryMock);
      },
      act: (bloc) async {
        bloc.add(const InitializeTableCounterEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const DecrementPeopleCountEvent()); // ignora pois peopleCount == 1
        bloc.add(const IncrementPeopleCountEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const IncrementPeopleCountEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const DecrementPeopleCountEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const UpdateBillTotalEvent(billTotal: 450.0));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const UpdateServiceFeePercentEvent(serviceFeePercent: 0.0));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ResetTableCounterEvent());
      },
      expect: () => [
        isA<TableCounterLoadingState>(),
        isA<TableCounterLoadedState>(),
        isA<TableCounterLoadedState>(),
        isA<TableCounterLoadedState>(),
        isA<TableCounterLoadedState>(),
        isA<TableCounterLoadedState>(),
        isA<TableCounterLoadedState>(),
        isA<TableCounterResetSuccessState>(),
        isA<TableCounterLoadedState>(),
      ],
      verify: (bloc) {
        final lastState = bloc.state as TableCounterLoadedState;
        expect(lastState.table.billTotal, 0.0);
        expect(lastState.table.peopleCount, 1);
        expect(lastState.table.serviceFeePercent, 10.0);
        verify(() => repositoryMock.loadTableCounter()).called(1);
        verify(() => repositoryMock.resetTableCounter()).called(1);
      },
    );

    blocTest<TableCounterBloc, TableCounterState>(
      'deve respeitar trava máxima de 99 pessoas ao incrementar',
      build: () {
        when(
          () => repositoryMock.loadTableCounter(),
        ).thenAnswer((_) async => const Right(TableCounterEntity(peopleCount: 99)));
        return TableCounterBloc(repository: repositoryMock);
      },
      act: (bloc) async {
        bloc.add(const InitializeTableCounterEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const IncrementPeopleCountEvent());
      },
      expect: () => [
        isA<TableCounterLoadingState>(),
        isA<TableCounterLoadedState>(),
      ],
      verify: (bloc) {
        final lastState = bloc.state as TableCounterLoadedState;
        expect(lastState.table.peopleCount, 99);
        verify(() => repositoryMock.loadTableCounter()).called(1);
        verifyNoMoreInteractions(repositoryMock);
      },
    );

    blocTest<TableCounterBloc, TableCounterState>(
      'deve emitir TableCounterErrorState quando load ou reset falhar',
      build: () {
        when(() => repositoryMock.loadTableCounter()).thenAnswer((_) async => const Left(null));
        when(() => repositoryMock.resetTableCounter()).thenAnswer((_) async => const Left(null));
        return TableCounterBloc(repository: repositoryMock);
      },
      act: (bloc) async {
        bloc.add(const InitializeTableCounterEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ResetTableCounterEvent());
      },
      expect: () => [
        isA<TableCounterLoadingState>(),
        isA<TableCounterErrorState>(),
        isA<TableCounterErrorState>(),
      ],
      verify: (bloc) {
        final lastState = bloc.state as TableCounterErrorState;
        expect(lastState.table.billTotal, 0.0);
        expect(lastState.table.peopleCount, 1);
      },
    );

    test('deve validar igualdade dos eventos do TableCounterBloc', () {
      HelpersTestUtils.testObjectEquality<UpdateBillTotalEvent>(
        baseObject: const UpdateBillTotalEvent(billTotal: 450.0),
        equalObject: const UpdateBillTotalEvent(billTotal: 450.0),
        differentObject: const UpdateBillTotalEvent(billTotal: 300.0),
      );
      HelpersTestUtils.testObjectEquality<UpdateServiceFeePercentEvent>(
        baseObject: const UpdateServiceFeePercentEvent(serviceFeePercent: 10),
        equalObject: const UpdateServiceFeePercentEvent(serviceFeePercent: 10),
        differentObject: const UpdateServiceFeePercentEvent(serviceFeePercent: 0),
      );
    });
  });
}

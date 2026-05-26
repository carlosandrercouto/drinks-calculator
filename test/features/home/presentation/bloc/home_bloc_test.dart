import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_template/core/enums/error_state_type_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/features/home/domain/entities/entities_export.dart';
import 'package:flutter_template/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_template/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository mockHomeRepository;

  setUp(() {
    mockHomeRepository = MockHomeRepository();
  });

  tearDown(() {
    reset(mockHomeRepository);
  });

  group('HomeBloc', () {
    const tBalance = BalanceEntity(
      available: 1000,
      incomes: 500,
      expenses: 200,
    );
    const tHomeData = HomeDataEntity(balance: tBalance, transactionsList: []);

    test('initial state is HomeInitialState', () {
      final bloc = HomeBloc(homeRepository: mockHomeRepository);
      expect(bloc.state, isA<HomeInitialState>());
      bloc.close();
    });

    blocTest<HomeBloc, HomeState>(
      'deve emitir [LoadingHomeTransactionsState, LoadedHomeTranactionsState] com sucesso',
      build: () {
        when(() => mockHomeRepository.getHomeTransactonsData())
            .thenAnswer((_) async => const Right(tHomeData));
        return HomeBloc(homeRepository: mockHomeRepository);
      },
      act: (bloc) => bloc.add(const LoadHomeTransactionsEvent()),
      expect: () => [
        isA<LoadingHomeTransactionsState>(),
        isA<LoadedHomeTranactionsState>(),
      ],
      verify: (bloc) {
        verify(() => mockHomeRepository.getHomeTransactonsData()).called(1);
        verifyNoMoreInteractions(mockHomeRepository);

        final lastState = bloc.state as LoadedHomeTranactionsState;
        expect(lastState.homeData, equals(tHomeData));
      },
    );

    blocTest<HomeBloc, HomeState>(
      'deve emitir [LoadingHomeTransactionsState, ErrorLoadHomeTransactionsState] ao receber TimeoutFailure',
      build: () {
        when(() => mockHomeRepository.getHomeTransactonsData())
            .thenAnswer((_) async => Left(TimeoutFailure()));
        return HomeBloc(homeRepository: mockHomeRepository);
      },
      act: (bloc) => bloc.add(const LoadHomeTransactionsEvent()),
      expect: () => [
        isA<LoadingHomeTransactionsState>(),
        isA<ErrorLoadHomeTransactionsState>(),
      ],
      verify: (bloc) {
        verify(() => mockHomeRepository.getHomeTransactonsData()).called(1);
        verifyNoMoreInteractions(mockHomeRepository);

        final lastState = bloc.state as ErrorLoadHomeTransactionsState;
        expect(lastState.errorStateType, equals(ErrorStateType.timeout));
      },
    );

    blocTest<HomeBloc, HomeState>(
      'deve emitir [LoadingHomeTransactionsState, ErrorLoadHomeTransactionsState] ao receber SessionExpiredFailure',
      build: () {
        when(() => mockHomeRepository.getHomeTransactonsData())
            .thenAnswer((_) async => Left(SessionExpiredFailure()));
        return HomeBloc(homeRepository: mockHomeRepository);
      },
      act: (bloc) => bloc.add(const LoadHomeTransactionsEvent()),
      expect: () => [
        isA<LoadingHomeTransactionsState>(),
        isA<ErrorLoadHomeTransactionsState>(),
      ],
      verify: (bloc) {
        verify(() => mockHomeRepository.getHomeTransactonsData()).called(1);
        verifyNoMoreInteractions(mockHomeRepository);

        final lastState = bloc.state as ErrorLoadHomeTransactionsState;
        expect(lastState.errorStateType, equals(ErrorStateType.sessionExpired));
      },
    );

    blocTest<HomeBloc, HomeState>(
      'deve emitir [LoadingHomeTransactionsState, ErrorLoadHomeTransactionsState] em falha genérica',
      build: () {
        when(() => mockHomeRepository.getHomeTransactonsData())
            .thenAnswer((_) async => const Left(null));
        return HomeBloc(homeRepository: mockHomeRepository);
      },
      act: (bloc) => bloc.add(const LoadHomeTransactionsEvent()),
      expect: () => [
        isA<LoadingHomeTransactionsState>(),
        isA<ErrorLoadHomeTransactionsState>(),
      ],
      verify: (bloc) {
        verify(() => mockHomeRepository.getHomeTransactonsData()).called(1);
        verifyNoMoreInteractions(mockHomeRepository);

        final lastState = bloc.state as ErrorLoadHomeTransactionsState;
        expect(lastState.errorStateType, equals(ErrorStateType.genericError));
      },
    );
  });
}

import 'package:flutter_template/core/enums/error_state_type_enum.dart';
import 'package:flutter_template/features/home/domain/entities/entities_export.dart';
import 'package:flutter_template/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeState', () {
    test('HomeInitialState Check type', () {
      final state = HomeInitialState();
      expect(state, allOf([isA<HomeInitialState>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('LoadingHomeTransactionsState Check type', () {
      final state = LoadingHomeTransactionsState();
      expect(state, allOf([isA<LoadingHomeTransactionsState>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('LoadedHomeTranactionsState Check type', () {
      const tBalance = BalanceEntity(available: 1, incomes: 1, expenses: 1);
      const tHomeData = HomeDataEntity(balance: tBalance, transactionsList: []);
      final state = LoadedHomeTranactionsState(homeData: tHomeData);
      
      expect(state, allOf([isA<LoadedHomeTranactionsState>()]));
      expect(state.homeData, allOf([isA<HomeDataEntity>()]));
      expect(state.props, allOf([isA<List>()]));
    });

    test('ErrorLoadHomeTransactionsState Check type', () {
      final state = ErrorLoadHomeTransactionsState(errorStateType: ErrorStateType.genericError);
      expect(state, allOf([isA<ErrorLoadHomeTransactionsState>()]));
      expect(state.errorStateType, allOf([isA<ErrorStateType>()]));
      expect(state.props, allOf([isA<List>()]));
    });
  });
}

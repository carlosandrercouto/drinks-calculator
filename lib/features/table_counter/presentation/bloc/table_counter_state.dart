part of 'table_counter_bloc.dart';

/// Estado base da feature Contador de Mesa.
abstract class TableCounterState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

/// Estado inicial antes de carregar dados persistidos.
class TableCounterInitialState extends TableCounterState {}

/// Estado de carregamento inicial da mesa.
class TableCounterLoadingState extends TableCounterState {}

/// Estado pronto com dados reativos da mesa.
class TableCounterLoadedState extends TableCounterState {
  final TableCounterEntity table;

  TableCounterLoadedState({required this.table});

  @override
  List<Object?> get props => [table, identityHashCode(this)];
}

/// Estado transitório de confirmação após resetar a mesa.
class TableCounterResetSuccessState extends TableCounterState {
  final TableCounterEntity table;

  TableCounterResetSuccessState({required this.table});

  @override
  List<Object?> get props => [table, identityHashCode(this)];
}

/// Estado de erro ao recuperar dados locais (mantendo entidade padrão utilizável).
class TableCounterErrorState extends TableCounterState {
  final TableCounterEntity table;

  TableCounterErrorState({required this.table});

  @override
  List<Object?> get props => [table, identityHashCode(this)];
}

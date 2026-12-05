part of 'calculator_bloc.dart';

/// Estado base da feature Calculadora de Bebidas.
abstract class CalculatorState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

/// Estado inicial antes do primeiro carregamento.
class CalculatorInitialState extends CalculatorState {}

/// Estado de carregamento inicial do índice de categorias.
class CalculatorLoadingState extends CalculatorState {}

/// Estado de erro ao carregar o índice de categorias SDUI.
class CalculatorIndexErrorState extends CalculatorState {
  final ErrorStateType errorStateType;

  CalculatorIndexErrorState({required this.errorStateType});

  @override
  List<Object?> get props => [errorStateType, identityHashCode(this)];
}

/// Estado principal com dados das abas e status independente de cada categoria.
class CalculatorLoadedState extends CalculatorState {
  final CalculatorViewData data;

  CalculatorLoadedState({required this.data});

  @override
  List<Object?> get props => [data];
}

/// Emitido quando o usuário tenta calcular sem nenhum item válido preenchido.
class CalculatorValidationWarningState extends CalculatorState {
  final CalculatorViewData data;
  final String messageKey;

  CalculatorValidationWarningState({
    required this.data,
    required this.messageKey,
  });

  @override
  List<Object?> get props => [data, messageKey, identityHashCode(this)];
}

/// Emitido após limpar os campos da categoria ativa para disparo de feedback visual.
class CalculatorFieldsClearedState extends CalculatorState {
  final CalculatorViewData data;

  CalculatorFieldsClearedState({required this.data});

  @override
  List<Object?> get props => [data, identityHashCode(this)];
}

/// Emitido quando o ranking de custo-benefício foi calculado com sucesso.
class CalculatorResultReadyState extends CalculatorState {
  final CalculatorViewData data;
  final String categoryTitleKey;
  final List<ComparisonResultItemEntity> ranking;

  CalculatorResultReadyState({
    required this.data,
    required this.categoryTitleKey,
    required this.ranking,
  });

  @override
  List<Object?> get props => [data, categoryTitleKey, ranking, identityHashCode(this)];
}

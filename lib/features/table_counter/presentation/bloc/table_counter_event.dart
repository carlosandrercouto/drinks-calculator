part of 'table_counter_bloc.dart';

/// Evento base do Contador de Mesa.
abstract class TableCounterEvent extends Equatable {
  const TableCounterEvent();

  @override
  List<Object?> get props => [];
}

/// Carrega o estado inicial salvo localmente.
class InitializeTableCounterEvent extends TableCounterEvent {
  const InitializeTableCounterEvent();
}

/// Incrementa o contador de consumo em `+1`.
class IncrementDrinkCountEvent extends TableCounterEvent {
  const IncrementDrinkCountEvent();
}

/// Decrementa o contador de consumo em `-1` (trava em `0`).
class DecrementDrinkCountEvent extends TableCounterEvent {
  const DecrementDrinkCountEvent();
}

/// Atualiza o valor unitário da bebida (`R$`).
class UpdateUnitPriceEvent extends TableCounterEvent {
  final double unitPrice;

  const UpdateUnitPriceEvent({required this.unitPrice});

  @override
  List<Object?> get props => [unitPrice];
}

/// Atualiza a quantidade de pessoas na mesa (`>= 1`).
class UpdatePeopleCountEvent extends TableCounterEvent {
  final int peopleCount;

  const UpdatePeopleCountEvent({required this.peopleCount});

  @override
  List<Object?> get props => [peopleCount];
}

/// Atualiza a taxa de serviço/garçom (`%`).
class UpdateServiceFeePercentEvent extends TableCounterEvent {
  final double serviceFeePercent;

  const UpdateServiceFeePercentEvent({required this.serviceFeePercent});

  @override
  List<Object?> get props => [serviceFeePercent];
}

/// Reseta a mesa para o estado padrão (`count: 0`, `people: 1`, `fee: 10%`).
class ResetTableCounterEvent extends TableCounterEvent {
  const ResetTableCounterEvent();
}

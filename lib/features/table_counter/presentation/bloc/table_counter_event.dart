part of 'table_counter_bloc.dart';

/// Evento base da feature Rachar Conta.
abstract class TableCounterEvent extends Equatable {
  const TableCounterEvent();

  @override
  List<Object?> get props => [];
}

/// Carrega o estado inicial salvo localmente.
class InitializeTableCounterEvent extends TableCounterEvent {
  const InitializeTableCounterEvent();
}

/// Incrementa a quantidade de pessoas na mesa em `+1` (trava em `99`).
class IncrementPeopleCountEvent extends TableCounterEvent {
  const IncrementPeopleCountEvent();
}

/// Decrementa a quantidade de pessoas na mesa em `-1` (trava em `1`).
class DecrementPeopleCountEvent extends TableCounterEvent {
  const DecrementPeopleCountEvent();
}

/// Atualiza o valor total da conta (`R$`).
class UpdateBillTotalEvent extends TableCounterEvent {
  final double billTotal;

  const UpdateBillTotalEvent({required this.billTotal});

  @override
  List<Object?> get props => [billTotal];
}

/// Atualiza a taxa de serviço/garçom (`%`).
class UpdateServiceFeePercentEvent extends TableCounterEvent {
  final double serviceFeePercent;

  const UpdateServiceFeePercentEvent({required this.serviceFeePercent});

  @override
  List<Object?> get props => [serviceFeePercent];
}

/// Reseta a conta para o estado padrão (`billTotal: 0.0`, `people: 1`, `fee: 10%`).
class ResetTableCounterEvent extends TableCounterEvent {
  const ResetTableCounterEvent();
}

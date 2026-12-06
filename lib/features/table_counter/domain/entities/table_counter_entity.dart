import 'package:equatable/equatable.dart';

/// Entidade de domínio da feature Rachar Conta.
class TableCounterEntity extends Equatable {
  /// Valor total da conta em reais antes da taxa de serviço (`>= 0`).
  final double billTotal;

  /// Quantidade de pessoas para dividir a conta (`>= 1` e `<= 99`).
  final int peopleCount;

  /// Percentual de taxa de serviço/garçom (`>= 0`, padrão `10.0`).
  final double serviceFeePercent;

  const TableCounterEntity({
    this.billTotal = 0.0,
    this.peopleCount = 1,
    this.serviceFeePercent = 10.0,
  });

  /// Subtotal da conta sem taxa de serviço (`billTotal`).
  double get subtotal => billTotal;

  /// Valor calculado da taxa do garçom (`billTotal * serviceFeePercent / 100`).
  double get serviceFeeAmount => billTotal * (serviceFeePercent / 100.0);

  /// Total geral acrescido da taxa de serviço (`billTotal + serviceFeeAmount`).
  double get totalAmount => billTotal + serviceFeeAmount;

  /// Valor individual dividido igualmente entre [peopleCount].
  double get amountPerPerson {
    final safePeople = peopleCount < 1 ? 1 : peopleCount;
    return totalAmount / safePeople;
  }

  /// Cria uma cópia atualizada desta entidade.
  TableCounterEntity copyWith({
    double? billTotal,
    int? peopleCount,
    double? serviceFeePercent,
  }) {
    return TableCounterEntity(
      billTotal: billTotal ?? this.billTotal,
      peopleCount: peopleCount ?? this.peopleCount,
      serviceFeePercent: serviceFeePercent ?? this.serviceFeePercent,
    );
  }

  @override
  List<Object?> get props => [billTotal, peopleCount, serviceFeePercent];
}

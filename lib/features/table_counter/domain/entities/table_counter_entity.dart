import 'package:equatable/equatable.dart';

/// Entidade de domínio do Contador de Mesa & Racha Conta.
class TableCounterEntity extends Equatable {
  /// Quantidade de bebidas consumidas (`>= 0`).
  final int count;

  /// Valor unitário da bebida em reais (`>= 0`).
  final double unitPrice;

  /// Quantidade de pessoas para dividir a conta (`>= 1`).
  final int peopleCount;

  /// Percentual de taxa de serviço/garçom (`>= 0`, padrão `10.0`).
  final double serviceFeePercent;

  const TableCounterEntity({
    this.count = 0,
    this.unitPrice = 0.0,
    this.peopleCount = 1,
    this.serviceFeePercent = 10.0,
  });

  /// Subtotal sem taxa de serviço (`count * unitPrice`).
  double get subtotal => count * unitPrice;

  /// Total geral acrescido da taxa de serviço (`subtotal * (1 + serviceFeePercent / 100)`).
  double get totalAmount => subtotal * (1.0 + (serviceFeePercent / 100.0));

  /// Valor individual dividido igualmente entre [peopleCount].
  double get amountPerPerson {
    final safePeople = peopleCount < 1 ? 1 : peopleCount;
    return totalAmount / safePeople;
  }

  /// Cria uma cópia atualizada desta entidade.
  TableCounterEntity copyWith({
    int? count,
    double? unitPrice,
    int? peopleCount,
    double? serviceFeePercent,
  }) {
    return TableCounterEntity(
      count: count ?? this.count,
      unitPrice: unitPrice ?? this.unitPrice,
      peopleCount: peopleCount ?? this.peopleCount,
      serviceFeePercent: serviceFeePercent ?? this.serviceFeePercent,
    );
  }

  @override
  List<Object?> get props => [count, unitPrice, peopleCount, serviceFeePercent];
}

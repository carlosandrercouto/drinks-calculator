import '../../domain/entities/table_counter_entity.dart';

/// Modelo de serialização JSON/Map da feature Rachar Conta.
class TableCounterModel extends TableCounterEntity {
  const TableCounterModel({
    super.billTotal = 0.0,
    super.peopleCount = 1,
    super.serviceFeePercent = 10.0,
  });

  /// Converte um [Map] em [TableCounterModel] com limites de segurança e
  /// retrocompatibilidade para registros legados sem a chave `billTotal`.
  factory TableCounterModel.fromMap({required Map<String, dynamic> map}) {
    final rawBillTotal = (map['billTotal'] as num?)?.toDouble() ?? 0.0;
    final rawPeople = (map['peopleCount'] as num?)?.toInt() ?? 1;
    final rawFee = (map['serviceFeePercent'] as num?)?.toDouble() ?? 10.0;

    return TableCounterModel(
      billTotal: rawBillTotal < 0 ? 0.0 : rawBillTotal,
      peopleCount: rawPeople.clamp(1, 99),
      serviceFeePercent: rawFee < 0 ? 0.0 : rawFee,
    );
  }

  /// Cria um [TableCounterModel] a partir da entidade de domínio.
  factory TableCounterModel.fromEntity(TableCounterEntity entity) {
    return TableCounterModel(
      billTotal: entity.billTotal < 0 ? 0.0 : entity.billTotal,
      peopleCount: entity.peopleCount.clamp(1, 99),
      serviceFeePercent: entity.serviceFeePercent < 0 ? 0.0 : entity.serviceFeePercent,
    );
  }

  /// Serializa os campos para gravação local.
  Map<String, dynamic> toMap() {
    return {
      'billTotal': billTotal,
      'peopleCount': peopleCount,
      'serviceFeePercent': serviceFeePercent,
    };
  }
}

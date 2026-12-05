import '../../domain/entities/table_counter_entity.dart';

/// Modelo de serialização JSON/Map do Contador de Mesa.
class TableCounterModel extends TableCounterEntity {
  const TableCounterModel({
    super.count = 0,
    super.unitPrice = 0.0,
    super.peopleCount = 1,
    super.serviceFeePercent = 10.0,
  });

  /// Converte um [Map] em [TableCounterModel] com limites de segurança.
  factory TableCounterModel.fromMap({required Map<String, dynamic> map}) {
    final rawCount = (map['count'] as num?)?.toInt() ?? 0;
    final rawPrice = (map['unitPrice'] as num?)?.toDouble() ?? 0.0;
    final rawPeople = (map['peopleCount'] as num?)?.toInt() ?? 1;
    final rawFee = (map['serviceFeePercent'] as num?)?.toDouble() ?? 10.0;

    return TableCounterModel(
      count: rawCount < 0 ? 0 : rawCount,
      unitPrice: rawPrice < 0 ? 0.0 : rawPrice,
      peopleCount: rawPeople < 1 ? 1 : rawPeople,
      serviceFeePercent: rawFee < 0 ? 0.0 : rawFee,
    );
  }

  /// Cria um [TableCounterModel] a partir da entidade de domínio.
  factory TableCounterModel.fromEntity(TableCounterEntity entity) {
    return TableCounterModel(
      count: entity.count < 0 ? 0 : entity.count,
      unitPrice: entity.unitPrice < 0 ? 0.0 : entity.unitPrice,
      peopleCount: entity.peopleCount < 1 ? 1 : entity.peopleCount,
      serviceFeePercent: entity.serviceFeePercent < 0 ? 0.0 : entity.serviceFeePercent,
    );
  }

  /// Serializa os campos para gravação local.
  Map<String, dynamic> toMap() {
    return {
      'count': count,
      'unitPrice': unitPrice,
      'peopleCount': peopleCount,
      'serviceFeePercent': serviceFeePercent,
    };
  }
}

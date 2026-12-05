import '../../domain/entities/beverage_package_entity.dart';

/// Modelo de serialização de uma embalagem de bebida vinda do contrato SDUI.
class BeveragePackageModel extends BeveragePackageEntity {
  const BeveragePackageModel({
    required super.id,
    required super.nameKey,
    required super.volumeMl,
    required super.iconKey,
    super.defaultMultiplier = 1,
    super.order = 0,
    super.isCustom = false,
  });

  /// Converte um [Map] JSON em [BeveragePackageModel].
  factory BeveragePackageModel.fromMap({required Map<String, dynamic> map}) {
    return BeveragePackageModel(
      id: map['id'] as String,
      nameKey: map['nameKey'] as String,
      volumeMl: (map['volumeMl'] as num).toInt(),
      iconKey: map['iconKey'] as String,
      defaultMultiplier: (map['defaultMultiplier'] as num).toInt(),
      order: (map['order'] as num).toInt(),
      isCustom: (map['isCustom'] as bool?) ?? false,
    );
  }

  /// Serializa esta embalagem para gravação em cache local.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nameKey': nameKey,
      'volumeMl': volumeMl,
      'iconKey': iconKey,
      'defaultMultiplier': defaultMultiplier,
      'order': order,
      'isCustom': isCustom,
    };
  }
}

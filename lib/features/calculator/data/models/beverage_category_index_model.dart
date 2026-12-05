import '../../domain/entities/beverage_category_index_entity.dart';

/// Modelo de serialização para um item do índice de categorias SDUI.
class BeverageCategoryIndexModel extends BeverageCategoryIndexEntity {
  const BeverageCategoryIndexModel({
    required super.categoryId,
    required super.titleKey,
    required super.endpoint,
    required super.order,
  });

  /// Converte um [Map] JSON em [BeverageCategoryIndexModel].
  factory BeverageCategoryIndexModel.fromMap({required Map<String, dynamic> map}) {
    return BeverageCategoryIndexModel(
      categoryId: map['categoryId'] as String,
      titleKey: map['titleKey'] as String,
      endpoint: map['endpoint'] as String,
      order: (map['order'] as num).toInt(),
    );
  }

  /// Converte o modelo em [Map] para persistência no cache local.
  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'titleKey': titleKey,
      'endpoint': endpoint,
      'order': order,
    };
  }
}

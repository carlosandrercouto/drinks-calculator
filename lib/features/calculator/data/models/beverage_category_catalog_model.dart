import '../../domain/entities/beverage_category_catalog_entity.dart';
import 'beverage_package_model.dart';

/// Modelo de serialização do catálogo SDUI completo de uma categoria.
class BeverageCategoryCatalogModel extends BeverageCategoryCatalogEntity {
  const BeverageCategoryCatalogModel({
    required super.categoryId,
    required super.titleKey,
    required super.order,
    required super.allowCustomPackages,
    required super.defaultCustomSlots,
    required super.packages,
  });

  /// Constrói um [BeverageCategoryCatalogModel] a partir do JSON retornado pela API.
  factory BeverageCategoryCatalogModel.fromMap({required Map<String, dynamic> map}) {
    final parsedPackages =
        (map['packages'] as List)
            .map((entry) => BeveragePackageModel.fromMap(map: entry as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    return BeverageCategoryCatalogModel(
      categoryId: map['categoryId'] as String,
      titleKey: map['titleKey'] as String,
      order: (map['order'] as num).toInt(),
      allowCustomPackages: map['allowCustomPackages'] as bool,
      defaultCustomSlots: (map['defaultCustomSlots'] as num).toInt(),
      packages: parsedPackages,
    );
  }

  /// Converte o catálogo para [Map] serializável no cache local.
  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'titleKey': titleKey,
      'order': order,
      'allowCustomPackages': allowCustomPackages,
      'defaultCustomSlots': defaultCustomSlots,
      'packages': packages
          .map(
            (pkg) => BeveragePackageModel(
              id: pkg.id,
              nameKey: pkg.nameKey,
              volumeMl: pkg.volumeMl,
              iconKey: pkg.iconKey,
              defaultMultiplier: pkg.defaultMultiplier,
              order: pkg.order,
              isCustom: pkg.isCustom,
            ).toMap(),
          )
          .toList(),
    };
  }
}

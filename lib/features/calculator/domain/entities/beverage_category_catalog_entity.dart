import 'package:equatable/equatable.dart';

import 'beverage_package_entity.dart';

/// Catálogo completo de embalagens SDUI de uma categoria específica.
class BeverageCategoryCatalogEntity extends Equatable {
  /// Identificador da categoria (`beer`, `soda`, `energy_drink`, `juice`).
  final String categoryId;

  /// Token de tradução do título da categoria.
  final String titleKey;

  /// Ordem da categoria.
  final int order;

  /// Whether a categoria permite slots de embalagem livre.
  final bool allowCustomPackages;

  /// Quantidade inicial de slots customizados fixos (`1` por padrão).
  final int defaultCustomSlots;

  /// Lista ordenada de embalagens pré-definidas da categoria.
  final List<BeveragePackageEntity> packages;

  const BeverageCategoryCatalogEntity({
    required this.categoryId,
    required this.titleKey,
    required this.order,
    required this.allowCustomPackages,
    required this.defaultCustomSlots,
    required this.packages,
  });

  @override
  List<Object?> get props => [
    categoryId,
    titleKey,
    order,
    allowCustomPackages,
    defaultCustomSlots,
    packages,
  ];
}

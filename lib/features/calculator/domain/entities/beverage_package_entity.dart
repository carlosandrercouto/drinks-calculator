import 'package:equatable/equatable.dart';

/// Representa uma embalagem de bebida retornada pelo catálogo SDUI.
class BeveragePackageEntity extends Equatable {
  /// Identificador único da embalagem.
  final String id;

  /// Token de tradução do nome em `assets/lang/`.
  final String nameKey;

  /// Volume unitário em mililitros (`> 0` para itens pré-definidos).
  final int volumeMl;

  /// Chave do ícone PNG em `assets/icons/beverages/{dark,light}/`.
  final String iconKey;

  /// Multiplicador inicial padrão (`>= 1`).
  final int defaultMultiplier;

  /// Posição de ordenação na lista da categoria.
  final int order;

  /// Whether esta embalagem representa um slot customizado pelo usuário.
  final bool isCustom;

  const BeveragePackageEntity({
    required this.id,
    required this.nameKey,
    required this.volumeMl,
    required this.iconKey,
    this.defaultMultiplier = 1,
    this.order = 0,
    this.isCustom = false,
  });

  @override
  List<Object?> get props => [
    id,
    nameKey,
    volumeMl,
    iconKey,
    defaultMultiplier,
    order,
    isCustom,
  ];
}

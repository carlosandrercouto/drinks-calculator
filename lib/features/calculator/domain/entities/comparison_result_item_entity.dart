import 'package:equatable/equatable.dart';

/// Item classificado no ranking de custo-benefício (`R$/ml` e `R$/L`).
class ComparisonResultItemEntity extends Equatable {
  /// Identificador do slot original.
  final String id;

  /// Token de tradução do nome da embalagem.
  final String nameKey;

  /// Chave do ícone PNG da bebida.
  final String iconKey;

  /// Volume unitário em mililitros.
  final int volumeMl;

  /// Quantidade de unidades no pack considerado.
  final int multiplier;

  /// Preço total informado pelo usuário.
  final double totalPrice;

  /// Volume total calculado (`volumeMl * multiplier`).
  final int totalVolumeMl;

  /// Preço por mililitro (`totalPrice / totalVolumeMl`).
  final double pricePerMl;

  /// Preço equivalente por litro (`pricePerMl * 1000`).
  final double pricePerLiter;

  /// Percentual a mais em relação à opção mais barata (`0.0` na 1ª colocada).
  final double percentageMore;

  /// Whether esta opção é a 1ª colocada (menor preço por ml).
  final bool isCheapest;

  /// Posição no ranking iniciando em `1`.
  final int rankPosition;

  /// Whether veio de um slot de embalagem customizada.
  final bool isCustom;

  const ComparisonResultItemEntity({
    required this.id,
    required this.nameKey,
    required this.iconKey,
    required this.volumeMl,
    required this.multiplier,
    required this.totalPrice,
    required this.totalVolumeMl,
    required this.pricePerMl,
    required this.pricePerLiter,
    required this.percentageMore,
    required this.isCheapest,
    required this.rankPosition,
    required this.isCustom,
  });

  @override
  List<Object?> get props => [
    id,
    nameKey,
    iconKey,
    volumeMl,
    multiplier,
    totalPrice,
    totalVolumeMl,
    pricePerMl,
    pricePerLiter,
    percentageMore,
    isCheapest,
    rankPosition,
    isCustom,
  ];
}

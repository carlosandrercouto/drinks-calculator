import 'package:equatable/equatable.dart';

/// Estado de entrada preenchido pelo usuário para uma embalagem na calculadora.
class PackageInputEntity extends Equatable {
  /// Identificador único do slot na lista.
  final String id;

  /// Token de tradução do nome da embalagem.
  final String nameKey;

  /// Chave do ícone PNG associado.
  final String iconKey;

  /// Volume unitário em mililitros.
  final int volumeMl;

  /// Preço informado em reais (`R$`) para a unidade ou fardo.
  final double price;

  /// Quantidade de unidades no pack (`>= 1`).
  final int multiplier;

  /// Whether este slot é customizado (permite editar volume em ml).
  final bool isCustom;

  /// Whether este slot customizado extra pode ser removido da lista.
  final bool isRemovable;

  const PackageInputEntity({
    required this.id,
    required this.nameKey,
    required this.iconKey,
    required this.volumeMl,
    this.price = 0.0,
    this.multiplier = 1,
    this.isCustom = false,
    this.isRemovable = false,
  });

  /// Whether o item possui preço, volume e multiplicador válidos para entrar no cálculo.
  bool get isValidForCalculation => price > 0 && volumeMl > 0 && multiplier >= 1;

  /// Retorna uma cópia atualizada desta entrada.
  PackageInputEntity copyWith({
    String? id,
    String? nameKey,
    String? iconKey,
    int? volumeMl,
    double? price,
    int? multiplier,
    bool? isCustom,
    bool? isRemovable,
  }) {
    return PackageInputEntity(
      id: id ?? this.id,
      nameKey: nameKey ?? this.nameKey,
      iconKey: iconKey ?? this.iconKey,
      volumeMl: volumeMl ?? this.volumeMl,
      price: price ?? this.price,
      multiplier: multiplier ?? this.multiplier,
      isCustom: isCustom ?? this.isCustom,
      isRemovable: isRemovable ?? this.isRemovable,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nameKey,
    iconKey,
    volumeMl,
    price,
    multiplier,
    isCustom,
    isRemovable,
  ];
}

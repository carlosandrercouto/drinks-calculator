import 'package:equatable/equatable.dart';

/// Metadados de uma categoria SDUI exibida nas abas horizontais da calculadora.
class BeverageCategoryIndexEntity extends Equatable {
  /// Identificador único da categoria (ex.: `beer`, `soda`).
  final String categoryId;

  /// Token de tradução do título em `assets/lang/`.
  final String titleKey;

  /// Endpoint relativo para buscar as embalagens desta categoria.
  final String endpoint;

  /// Ordem de exibição na barra de abas.
  final int order;

  const BeverageCategoryIndexEntity({
    required this.categoryId,
    required this.titleKey,
    required this.endpoint,
    required this.order,
  });

  @override
  List<Object?> get props => [categoryId, titleKey, endpoint, order];
}

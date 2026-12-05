part of 'calculator_bloc.dart';

/// Evento base da feature Calculadora de Bebidas.
abstract class CalculatorEvent extends Equatable {
  const CalculatorEvent();

  @override
  List<Object?> get props => [];
}

/// Inicializa as categorias SDUI e dispara o carregamento da aba inicial.
class InitializeCalculatorEvent extends CalculatorEvent {
  const InitializeCalculatorEvent();
}

/// Seleciona outra aba de categoria ([categoryId]) e carrega seu catálogo se necessário.
class SelectCategoryTabEvent extends CalculatorEvent {
  final String categoryId;

  const SelectCategoryTabEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Força nova tentativa de carregamento de uma categoria específica após erro.
class RetryLoadCategoryEvent extends CalculatorEvent {
  final String categoryId;

  const RetryLoadCategoryEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Atualiza o preço (`R$`) de uma embalagem na categoria informada.
class UpdatePackagePriceEvent extends CalculatorEvent {
  final String categoryId;
  final String itemId;
  final double price;

  const UpdatePackagePriceEvent({
    required this.categoryId,
    required this.itemId,
    required this.price,
  });

  @override
  List<Object?> get props => [categoryId, itemId, price];
}

/// Atualiza o multiplicador (`>= 1`) de uma embalagem na categoria informada.
class UpdatePackageMultiplierEvent extends CalculatorEvent {
  final String categoryId;
  final String itemId;
  final int multiplier;

  const UpdatePackageMultiplierEvent({
    required this.categoryId,
    required this.itemId,
    required this.multiplier,
  });

  @override
  List<Object?> get props => [categoryId, itemId, multiplier];
}

/// Atualiza o volume customizado (`ml`) de um slot de Embalagem Livre.
class UpdateCustomPackageVolumeEvent extends CalculatorEvent {
  final String categoryId;
  final String itemId;
  final int volumeMl;

  const UpdateCustomPackageVolumeEvent({
    required this.categoryId,
    required this.itemId,
    required this.volumeMl,
  });

  @override
  List<Object?> get props => [categoryId, itemId, volumeMl];
}

/// Adiciona um novo slot customizável extra na categoria atual.
class AddCustomPackageSlotEvent extends CalculatorEvent {
  final String categoryId;

  const AddCustomPackageSlotEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Remove um slot customizável extra da categoria atual.
class RemoveCustomPackageSlotEvent extends CalculatorEvent {
  final String categoryId;
  final String itemId;

  const RemoveCustomPackageSlotEvent({
    required this.categoryId,
    required this.itemId,
  });

  @override
  List<Object?> get props => [categoryId, itemId];
}

/// Limpa todos os preços/volumes digitados apenas na categoria atual.
class ClearCategoryInputsEvent extends CalculatorEvent {
  final String categoryId;

  const ClearCategoryInputsEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Executa o cálculo de ranking para a categoria ativa.
class CalculateCategoryBestValueEvent extends CalculatorEvent {
  final String categoryId;

  const CalculateCategoryBestValueEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

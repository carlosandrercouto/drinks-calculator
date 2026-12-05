part of 'calculator_bloc.dart';

/// Snapshot imutável da UI da calculadora preservando isolamento por categoria.
class CalculatorViewData extends Equatable {
  /// Categorias SDUI exibidas nas abas.
  final List<BeverageCategoryIndexEntity> categories;

  /// Categoria atualmente selecionada.
  final String selectedCategoryId;

  /// Conjunto de categorias com requisição em andamento.
  final Set<String> loadingCategories;

  /// Mapa de erros isolados por `categoryId`.
  final Map<String, ErrorStateType> categoryErrors;

  /// Mapa de entradas editáveis por `categoryId`.
  final Map<String, List<PackageInputEntity>> categoryInputs;

  const CalculatorViewData({
    required this.categories,
    required this.selectedCategoryId,
    this.loadingCategories = const {},
    this.categoryErrors = const {},
    this.categoryInputs = const {},
  });

  /// Whether a categoria ativa está carregando.
  bool get isSelectedCategoryLoading => loadingCategories.contains(selectedCategoryId);

  /// Erro atual da categoria ativa, quando houver.
  ErrorStateType? get selectedCategoryError => categoryErrors[selectedCategoryId];

  /// Entradas da categoria ativa.
  List<PackageInputEntity> get selectedInputs => categoryInputs[selectedCategoryId] ?? const [];

  /// Token de título da categoria ativa.
  String get selectedCategoryTitleKey {
    for (final cat in categories) {
      if (cat.categoryId == selectedCategoryId) {
        return cat.titleKey;
      }
    }
    return 'category_$selectedCategoryId';
  }

  /// Cria uma cópia atualizada do snapshot.
  CalculatorViewData copyWith({
    List<BeverageCategoryIndexEntity>? categories,
    String? selectedCategoryId,
    Set<String>? loadingCategories,
    Map<String, ErrorStateType>? categoryErrors,
    Map<String, List<PackageInputEntity>>? categoryInputs,
  }) {
    return CalculatorViewData(
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      loadingCategories: loadingCategories ?? this.loadingCategories,
      categoryErrors: categoryErrors ?? this.categoryErrors,
      categoryInputs: categoryInputs ?? this.categoryInputs,
    );
  }

  @override
  List<Object?> get props => [
    categories,
    selectedCategoryId,
    loadingCategories,
    categoryErrors,
    categoryInputs,
  ];
}

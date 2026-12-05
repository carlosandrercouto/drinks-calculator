import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/error_state_type_enum.dart';
import '../../../../core/errors/errors_export.dart';
import '../../data/datasources/calculator_datasource.dart';
import '../../domain/entities/entities_export.dart';
import '../../domain/repositories/calculator_repository.dart';
import '../../domain/usecases/usecases_export.dart';

part 'calculator_event.dart';
part 'calculator_state.dart';
part 'calculator_view_data.dart';

/// Gerencia o estado SDUI da Calculadora de Bebidas com isolamento por categoria.
class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  final CalculatorRepository _repository;
  final CalculateBestValueUseCase _calculateBestValueUseCase;
  CalculatorViewData _viewData;
  int _customCounter = 1;

  CalculatorBloc({
    CalculatorRepository? repository,
    CalculateBestValueUseCase? calculateBestValueUseCase,
  }) : _repository = repository ?? CalculatorDatasource(),
       _calculateBestValueUseCase = calculateBestValueUseCase ?? CalculateBestValueUseCase(),
       _viewData = const CalculatorViewData(
         categories: [],
         selectedCategoryId: '',
       ),
       super(CalculatorInitialState()) {
    on<InitializeCalculatorEvent>(_onInitialize);
    on<SelectCategoryTabEvent>(_onSelectCategoryTab);
    on<RetryLoadCategoryEvent>(_onRetryLoadCategory);
    on<UpdatePackagePriceEvent>(_onUpdatePackagePrice);
    on<UpdatePackageMultiplierEvent>(_onUpdatePackageMultiplier);
    on<UpdateCustomPackageVolumeEvent>(_onUpdateCustomPackageVolume);
    on<AddCustomPackageSlotEvent>(_onAddCustomPackageSlot);
    on<RemoveCustomPackageSlotEvent>(_onRemoveCustomPackageSlot);
    on<ClearCategoryInputsEvent>(_onClearCategoryInputs);
    on<CalculateCategoryBestValueEvent>(_onCalculateCategoryBestValue);
  }

  Future<void> _onInitialize(
    InitializeCalculatorEvent event,
    Emitter<CalculatorState> emit,
  ) async {
    emit(CalculatorLoadingState());

    final getIndexUseCase = GetCategoriesIndexUseCase(repository: _repository);
    final indexResult = await getIndexUseCase(const GetCategoriesIndexParams());

    await indexResult.fold<Future<void>>(
      (failure) async {
        emit(
          CalculatorIndexErrorState(
            errorStateType: _mapFailureToErrorStateType(failure),
          ),
        );
      },
      (categories) async {
        if (categories.isEmpty) {
          _viewData = _viewData.copyWith(
            categories: const [],
            selectedCategoryId: '',
          );
          emit(CalculatorLoadedState(data: _viewData));
          return;
        }

        final firstCategory = categories.first;
        _viewData = _viewData.copyWith(
          categories: categories,
          selectedCategoryId: firstCategory.categoryId,
        );
        await _loadCategoryIfNeeded(
          categoryId: firstCategory.categoryId,
          forceRefresh: false,
          emit: emit,
        );
      },
    );
  }

  Future<void> _onSelectCategoryTab(
    SelectCategoryTabEvent event,
    Emitter<CalculatorState> emit,
  ) async {
    _viewData = _viewData.copyWith(selectedCategoryId: event.categoryId);
    emit(CalculatorLoadedState(data: _viewData));

    final hasInputs = _viewData.categoryInputs.containsKey(event.categoryId);
    if (!hasInputs) {
      await _loadCategoryIfNeeded(
        categoryId: event.categoryId,
        forceRefresh: false,
        emit: emit,
      );
    }
  }

  Future<void> _onRetryLoadCategory(
    RetryLoadCategoryEvent event,
    Emitter<CalculatorState> emit,
  ) async {
    if (event.categoryId.isEmpty || _viewData.categories.isEmpty) {
      await _onInitialize(const InitializeCalculatorEvent(), emit);
      return;
    }

    await _loadCategoryIfNeeded(
      categoryId: event.categoryId,
      forceRefresh: true,
      emit: emit,
    );
  }

  Future<void> _loadCategoryIfNeeded({
    required String categoryId,
    required bool forceRefresh,
    required Emitter<CalculatorState> emit,
  }) async {
    final nextLoading = Set<String>.from(_viewData.loadingCategories)..add(categoryId);
    final nextErrors = Map<String, ErrorStateType>.from(_viewData.categoryErrors)..remove(categoryId);

    _viewData = _viewData.copyWith(
      loadingCategories: nextLoading,
      categoryErrors: nextErrors,
    );
    emit(CalculatorLoadedState(data: _viewData));

    final getCatalogUseCase = GetCategoryCatalogUseCase(repository: _repository);
    final result = await getCatalogUseCase(
      GetCategoryCatalogParams(categoryId: categoryId, forceRefresh: forceRefresh),
    );

    final afterLoading = Set<String>.from(_viewData.loadingCategories)..remove(categoryId);

    result.fold(
      (failure) {
        final errorType = _mapFailureToErrorStateType(failure);
        final updatedErrors = Map<String, ErrorStateType>.from(_viewData.categoryErrors)..[categoryId] = errorType;
        _viewData = _viewData.copyWith(
          loadingCategories: afterLoading,
          categoryErrors: updatedErrors,
        );
        emit(CalculatorLoadedState(data: _viewData));
      },
      (catalog) {
        final inputs = <PackageInputEntity>[
          ...catalog.packages.map(
            (pkg) => PackageInputEntity(
              id: pkg.id,
              nameKey: pkg.nameKey,
              iconKey: pkg.iconKey,
              volumeMl: pkg.volumeMl,
              multiplier: pkg.defaultMultiplier < 1 ? 1 : pkg.defaultMultiplier,
            ),
          ),
        ];

        if (catalog.allowCustomPackages) {
          final slotsCount = catalog.defaultCustomSlots < 1 ? 1 : catalog.defaultCustomSlots;
          for (var i = 0; i < slotsCount; i++) {
            inputs.add(
              PackageInputEntity(
                id: '${categoryId}_custom_fixed_$i',
                nameKey: 'custom_package_title',
                iconKey: 'custom_livre',
                volumeMl: 0,
                multiplier: 1,
                isCustom: true,
                isRemovable: false,
              ),
            );
          }
        }

        final updatedInputs = Map<String, List<PackageInputEntity>>.from(_viewData.categoryInputs)
          ..[categoryId] = inputs;
        final updatedErrors = Map<String, ErrorStateType>.from(_viewData.categoryErrors)..remove(categoryId);

        _viewData = _viewData.copyWith(
          loadingCategories: afterLoading,
          categoryErrors: updatedErrors,
          categoryInputs: updatedInputs,
        );
        emit(CalculatorLoadedState(data: _viewData));
      },
    );
  }

  void _onUpdatePackagePrice(
    UpdatePackagePriceEvent event,
    Emitter<CalculatorState> emit,
  ) {
    _mutateItem(
      categoryId: event.categoryId,
      itemId: event.itemId,
      transform: (item) => item.copyWith(price: event.price < 0 ? 0.0 : event.price),
    );
    emit(CalculatorLoadedState(data: _viewData));
  }

  void _onUpdatePackageMultiplier(
    UpdatePackageMultiplierEvent event,
    Emitter<CalculatorState> emit,
  ) {
    final safeMultiplier = event.multiplier < 1 ? 1 : event.multiplier;
    _mutateItem(
      categoryId: event.categoryId,
      itemId: event.itemId,
      transform: (item) => item.copyWith(multiplier: safeMultiplier),
    );
    emit(CalculatorLoadedState(data: _viewData));
  }

  void _onUpdateCustomPackageVolume(
    UpdateCustomPackageVolumeEvent event,
    Emitter<CalculatorState> emit,
  ) {
    final safeVolume = event.volumeMl < 0 ? 0 : event.volumeMl;
    _mutateItem(
      categoryId: event.categoryId,
      itemId: event.itemId,
      transform: (item) => item.isCustom ? item.copyWith(volumeMl: safeVolume) : item,
    );
    emit(CalculatorLoadedState(data: _viewData));
  }

  void _onAddCustomPackageSlot(
    AddCustomPackageSlotEvent event,
    Emitter<CalculatorState> emit,
  ) {
    final current = List<PackageInputEntity>.from(
      _viewData.categoryInputs[event.categoryId] ?? const [],
    );
    _customCounter += 1;
    current.add(
      PackageInputEntity(
        id: '${event.categoryId}_custom_extra_$_customCounter',
        nameKey: 'custom_package_title',
        iconKey: 'custom_livre',
        volumeMl: 0,
        multiplier: 1,
        isCustom: true,
        isRemovable: true,
      ),
    );

    final updatedInputs = Map<String, List<PackageInputEntity>>.from(_viewData.categoryInputs)
      ..[event.categoryId] = current;
    _viewData = _viewData.copyWith(categoryInputs: updatedInputs);
    emit(CalculatorLoadedState(data: _viewData));
  }

  void _onRemoveCustomPackageSlot(
    RemoveCustomPackageSlotEvent event,
    Emitter<CalculatorState> emit,
  ) {
    final current = _viewData.categoryInputs[event.categoryId];
    if (current == null) return;

    final filtered = current.where((item) => !(item.id == event.itemId && item.isCustom && item.isRemovable)).toList();

    final updatedInputs = Map<String, List<PackageInputEntity>>.from(_viewData.categoryInputs)
      ..[event.categoryId] = filtered;
    _viewData = _viewData.copyWith(categoryInputs: updatedInputs);
    emit(CalculatorLoadedState(data: _viewData));
  }

  void _onClearCategoryInputs(
    ClearCategoryInputsEvent event,
    Emitter<CalculatorState> emit,
  ) {
    final current = _viewData.categoryInputs[event.categoryId];
    if (current == null) return;

    final resetList = current
        .where((item) => !item.isRemovable)
        .map(
          (item) => item.copyWith(
            price: 0.0,
            multiplier: 1,
            volumeMl: item.isCustom ? 0 : item.volumeMl,
          ),
        )
        .toList();

    final updatedInputs = Map<String, List<PackageInputEntity>>.from(_viewData.categoryInputs)
      ..[event.categoryId] = resetList;
    _viewData = _viewData.copyWith(categoryInputs: updatedInputs);
    emit(CalculatorFieldsClearedState(data: _viewData));
    emit(CalculatorLoadedState(data: _viewData));
  }

  Future<void> _onCalculateCategoryBestValue(
    CalculateCategoryBestValueEvent event,
    Emitter<CalculatorState> emit,
  ) async {
    final inputs = _viewData.categoryInputs[event.categoryId] ?? const [];
    final result = await _calculateBestValueUseCase(
      CalculateBestValueParams(inputs: inputs),
    );

    result.fold(
      (_) {
        emit(
          CalculatorValidationWarningState(
            data: _viewData,
            messageKey: 'error_generic',
          ),
        );
      },
      (ranking) {
        if (ranking.isEmpty) {
          emit(
            CalculatorValidationWarningState(
              data: _viewData,
              messageKey: 'fill_at_least_one_item',
            ),
          );
          return;
        }

        emit(
          CalculatorResultReadyState(
            data: _viewData,
            categoryTitleKey: _viewData.selectedCategoryTitleKey,
            ranking: ranking,
          ),
        );
      },
    );
  }

  void _mutateItem({
    required String categoryId,
    required String itemId,
    required PackageInputEntity Function(PackageInputEntity) transform,
  }) {
    final current = _viewData.categoryInputs[categoryId];
    if (current == null) return;

    final updatedList = current.map((item) => item.id == itemId ? transform(item) : item).toList();

    final updatedInputs = Map<String, List<PackageInputEntity>>.from(_viewData.categoryInputs)
      ..[categoryId] = updatedList;
    _viewData = _viewData.copyWith(categoryInputs: updatedInputs);
  }

  ErrorStateType _mapFailureToErrorStateType(Failure? failure) {
    if (failure is TimeoutFailure) {
      return ErrorStateType.timeout;
    }
    if (failure is SessionExpiredFailure) {
      return ErrorStateType.sessionExpired;
    }
    return ErrorStateType.genericError;
  }
}

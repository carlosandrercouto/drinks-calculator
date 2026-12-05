import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/routes/routes_list.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_async_error_widget.dart';
import 'package:drinks_calculator/core/ui/widgets/app_ghost_button.dart';
import 'package:drinks_calculator/core/ui/widgets/app_primary_button.dart';
import 'package:drinks_calculator/core/ui/widgets/app_secondary_button.dart';
import 'package:drinks_calculator/core/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/package_input_entity.dart';
import '../../bloc/calculator_bloc.dart';
import '../widgets/widgets_export.dart';
import 'comparison_result_screen.dart';

/// Tela principal da Calculadora de Custo-Benefício dirigida por SDUI.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late CalculatorBloc _calculatorBloc;

  @override
  void initState() {
    super.initState();
    _calculatorBloc = BlocProvider.of<CalculatorBloc>(context);
    if (_calculatorBloc.state is CalculatorInitialState) {
      _calculatorBloc.add(const InitializeCalculatorEvent());
    }
  }

  CalculatorViewData? _extractViewData(CalculatorState state) {
    if (state is CalculatorLoadedState) return state.data;
    if (state is CalculatorValidationWarningState) return state.data;
    if (state is CalculatorFieldsClearedState) return state.data;
    if (state is CalculatorResultReadyState) return state.data;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            context.translate('app_title'),
            style: AppStyles.bold20().copyWith(color: textColors?.general),
          ),
          actions: [
            IconButton(
              tooltip: context.translate('settings'),
              icon: const Icon(Icons.menu_rounded, size: 26),
              onPressed: () {
                Navigator.of(context).pushNamed(RoutesList.SettingsScreen.routeName);
              },
            ),
          ],
        ),
        body: SafeArea(
          child: BlocConsumer<CalculatorBloc, CalculatorState>(
            bloc: _calculatorBloc,
            listenWhen: (_, current) {
              return current is CalculatorValidationWarningState ||
                  current is CalculatorFieldsClearedState ||
                  current is CalculatorResultReadyState;
            },
            listener: (context, state) {
              if (state is CalculatorValidationWarningState) {
                SnackBarUtils.showSnackBarBlack(
                  context: context,
                  message: context.translate(state.messageKey, listen: false),
                );
              } else if (state is CalculatorFieldsClearedState) {
                SnackBarUtils.showSnackBarBlack(
                  context: context,
                  message: context.translate('fields_cleared', listen: false),
                );
              } else if (state is CalculatorResultReadyState) {
                Navigator.of(context).pushNamed(
                  RoutesList.ComparisonResultScreen.routeName,
                  arguments: ComparisonResultArgs(
                    categoryTitleKey: state.categoryTitleKey,
                    ranking: state.ranking,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is CalculatorIndexErrorState) {
                return AppAsyncErrorWidget(
                  message: context.translate(state.errorStateType.message),
                  onRetry: () => _calculatorBloc.add(const InitializeCalculatorEvent()),
                );
              }

              final viewData = _extractViewData(state);
              if (viewData == null || state is CalculatorLoadingState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (viewData.categories.isEmpty) {
                return AppAsyncErrorWidget(
                  message: context.translate('error_generic'),
                  onRetry: () => _calculatorBloc.add(const InitializeCalculatorEvent()),
                );
              }

              return Column(
                children: [
                  CategoryTabBarWidget(
                    categories: viewData.categories,
                    selectedCategoryId: viewData.selectedCategoryId,
                    onSelectCategory: (categoryId) {
                      FocusScope.of(context).unfocus();
                      _calculatorBloc.add(SelectCategoryTabEvent(categoryId: categoryId));
                    },
                  ),
                  Expanded(
                    child: _CategoryBodyContent(
                      viewData: viewData,
                      bloc: _calculatorBloc,
                    ),
                  ),
                  if (!viewData.isSelectedCategoryLoading && viewData.selectedCategoryError == null)
                    _CalculatorBottomActions(
                      categoryId: viewData.selectedCategoryId,
                      bloc: _calculatorBloc,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryBodyContent extends StatelessWidget {
  final CalculatorViewData viewData;
  final CalculatorBloc bloc;

  const _CategoryBodyContent({
    required this.viewData,
    required this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final categoryId = viewData.selectedCategoryId;

    if (viewData.isSelectedCategoryLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final errorType = viewData.selectedCategoryError;
    if (errorType != null) {
      return AppAsyncErrorWidget(
        message: context.translate(errorType.message),
        onRetry: () => bloc.add(RetryLoadCategoryEvent(categoryId: categoryId)),
      );
    }

    final inputs = viewData.selectedInputs;
    final predefined = inputs.where((item) => !item.isCustom).toList();
    final customSlots = inputs.where((item) => item.isCustom).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      children: [
        if (predefined.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              context.translate('empty_category_packages'),
              textAlign: TextAlign.center,
              style: AppStyles.regular14().copyWith(color: textColors?.secondary),
            ),
          )
        else
          ...predefined.map(
            (input) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BeveragePackageCardWidget(
                key: ValueKey(input.id),
                input: input,
                onPriceChanged: (price) => bloc.add(
                  UpdatePackagePriceEvent(
                    categoryId: categoryId,
                    itemId: input.id,
                    price: price,
                  ),
                ),
                onMultiplierChanged: (multiplier) => bloc.add(
                  UpdatePackageMultiplierEvent(
                    categoryId: categoryId,
                    itemId: input.id,
                    multiplier: multiplier,
                  ),
                ),
              ),
            ),
          ),
        ..._buildCustomCards(customSlots, categoryId),
        const SizedBox(height: 6),
        AppGhostButton(
          label: context.translate('add_custom_package'),
          icon: Icons.add_rounded,
          onPressed: () => bloc.add(AddCustomPackageSlotEvent(categoryId: categoryId)),
        ),
      ],
    );
  }

  List<Widget> _buildCustomCards(
    List<PackageInputEntity> customSlots,
    String categoryId,
  ) {
    final widgets = <Widget>[];
    for (var i = 0; i < customSlots.length; i++) {
      final slot = customSlots[i];
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CustomPackageCardWidget(
            key: ValueKey(slot.id),
            input: slot,
            customIndex: i + 1,
            onVolumeChanged: (volume) => bloc.add(
              UpdateCustomPackageVolumeEvent(
                categoryId: categoryId,
                itemId: slot.id,
                volumeMl: volume,
              ),
            ),
            onPriceChanged: (price) => bloc.add(
              UpdatePackagePriceEvent(
                categoryId: categoryId,
                itemId: slot.id,
                price: price,
              ),
            ),
            onMultiplierChanged: (multiplier) => bloc.add(
              UpdatePackageMultiplierEvent(
                categoryId: categoryId,
                itemId: slot.id,
                multiplier: multiplier,
              ),
            ),
            onRemove: slot.isRemovable
                ? () => bloc.add(
                    RemoveCustomPackageSlotEvent(
                      categoryId: categoryId,
                      itemId: slot.id,
                    ),
                  )
                : null,
          ),
        ),
      );
    }
    return widgets;
  }
}

class _CalculatorBottomActions extends StatelessWidget {
  final String categoryId;
  final CalculatorBloc bloc;

  const _CalculatorBottomActions({
    required this.categoryId,
    required this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: AppSecondaryButton(
              label: context.translate('clear'),
              onPressed: () {
                FocusScope.of(context).unfocus();
                bloc.add(ClearCategoryInputsEvent(categoryId: categoryId));
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: AppPrimaryButton(
              label: context.translate('calculate'),
              onPressed: () {
                FocusScope.of(context).unfocus();
                bloc.add(CalculateCategoryBestValueEvent(categoryId: categoryId));
              },
            ),
          ),
        ],
      ),
    );
  }
}

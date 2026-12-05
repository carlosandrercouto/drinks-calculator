import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_currency_text_field.dart';
import 'package:drinks_calculator/core/ui/widgets/app_quantity_stepper.dart';
import 'package:drinks_calculator/core/ui/widgets/beverage_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/entities/package_input_entity.dart';

/// Card de entrada para um slot de Embalagem Livre (`? ml` + `R$` + multiplicador).
class CustomPackageCardWidget extends StatefulWidget {
  /// Dados atuais do slot customizado.
  final PackageInputEntity input;

  /// Índice visual do slot customizado (`1`, `2`, ...).
  final int customIndex;

  /// Callback acionado ao alterar o volume em `ml`.
  final ValueChanged<int> onVolumeChanged;

  /// Callback acionado ao alterar o preço em `R$`.
  final ValueChanged<double> onPriceChanged;

  /// Callback acionado ao alterar o multiplicador.
  final ValueChanged<int> onMultiplierChanged;

  /// Callback opcional para remover slots extras adicionados pelo usuário.
  final VoidCallback? onRemove;

  const CustomPackageCardWidget({
    super.key,
    required this.input,
    required this.customIndex,
    required this.onVolumeChanged,
    required this.onPriceChanged,
    required this.onMultiplierChanged,
    this.onRemove,
  });

  @override
  State<CustomPackageCardWidget> createState() => _CustomPackageCardWidgetState();
}

class _CustomPackageCardWidgetState extends State<CustomPackageCardWidget> {
  late final TextEditingController _volumeController;

  @override
  void initState() {
    super.initState();
    _volumeController = TextEditingController(
      text: widget.input.volumeMl > 0 ? widget.input.volumeMl.toString() : '',
    );
  }

  @override
  void didUpdateWidget(covariant CustomPackageCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final parsed = int.tryParse(_volumeController.text) ?? 0;
    if (parsed != widget.input.volumeMl) {
      final nextText = widget.input.volumeMl > 0 ? widget.input.volumeMl.toString() : '';
      _volumeController.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
  }

  @override
  void dispose() {
    _volumeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final isFilled = widget.input.isValidForCalculation;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final titleSuffix = widget.customIndex > 1 ? ' #${widget.customIndex}' : '';

    return AnimatedContainer(
      duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isFilled
            ? (drinksColors?.activeCardTint ?? Theme.of(context).cardTheme.color)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFilled ? AppColors.primary : (bgColors?.onSurface ?? Theme.of(context).dividerColor),
          width: isFilled ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const BeverageIconWidget(iconKey: 'custom_livre'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${context.translate('custom_package_title')}$titleSuffix',
                        style: AppStyles.semiBold16().copyWith(color: textColors?.general),
                      ),
                    ),
                    if (widget.input.isRemovable && widget.onRemove != null)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: context.translate('remove_custom_package'),
                        onPressed: widget.onRemove,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.alertRed,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: TextField(
                        controller: _volumeController,
                        keyboardType: TextInputType.number,
                        textCapitalization: TextCapitalization.none,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(5),
                        ],
                        style: AppStyles.semiBold14().copyWith(color: textColors?.general),
                        decoration: InputDecoration(
                          hintText: context.translate('volume_ml_hint'),
                          hintStyle: AppStyles.regular14().copyWith(color: textColors?.secondary),
                          suffixText: 'ml',
                          suffixStyle: AppStyles.regular12().copyWith(color: textColors?.secondary),
                        ),
                        onChanged: (raw) {
                          widget.onVolumeChanged(int.tryParse(raw) ?? 0);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppCurrencyTextField(
                        value: widget.input.price,
                        currencyPrefix: context.translate('currency_symbol'),
                        hintText: context.translate('price_hint'),
                        onChanged: widget.onPriceChanged,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppQuantityStepper(
                      value: widget.input.multiplier,
                      onChanged: widget.onMultiplierChanged,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

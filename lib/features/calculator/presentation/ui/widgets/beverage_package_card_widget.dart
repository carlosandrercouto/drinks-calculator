import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_currency_text_field.dart';
import 'package:drinks_calculator/core/ui/widgets/app_quantity_stepper.dart';
import 'package:drinks_calculator/core/ui/widgets/beverage_icon_widget.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/package_input_entity.dart';

/// Card de entrada para uma embalagem pré-definida no catálogo SDUI.
class BeveragePackageCardWidget extends StatelessWidget {
  /// Dados atuais do slot de embalagem.
  final PackageInputEntity input;

  /// Callback acionado ao alterar o preço (`R$`).
  final ValueChanged<double> onPriceChanged;

  /// Callback acionado ao alterar o multiplicador (`>= 1`).
  final ValueChanged<int> onMultiplierChanged;

  const BeveragePackageCardWidget({
    super.key,
    required this.input,
    required this.onPriceChanged,
    required this.onMultiplierChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final isFilled = input.price > 0;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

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
          color: isFilled
              ? (drinksColors?.activeCardBorder ?? Theme.of(context).colorScheme.primary)
              : (bgColors?.onSurface ?? Theme.of(context).dividerColor),
          width: isFilled ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BeverageIconWidget(iconKey: input.iconKey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.translate(input.nameKey)} ${input.volumeMl} ml',
                  style: AppStyles.semiBold16().copyWith(color: textColors?.general),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppCurrencyTextField(
                        value: input.price,
                        currencyPrefix: context.translate('currency_symbol'),
                        hintText: context.translate('price_hint'),
                        onChanged: onPriceChanged,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppQuantityStepper(
                      value: input.multiplier,
                      onChanged: onMultiplierChanged,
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

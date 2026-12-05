import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/utils/brl_currency_formatter.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/table_counter_entity.dart';

/// Card destacado exibindo o Total Geral e o Valor por Pessoa em tempo real.
class TableSummaryCardWidget extends StatelessWidget {
  /// Estado atual da mesa.
  final TableCounterEntity table;

  const TableSummaryCardWidget({
    super.key,
    required this.table,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: drinksColors?.activeCardTint ?? AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: drinksColors?.activeCardBorder ?? AppColors.primary,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${context.translate('grand_total_label')} ',
                  style: AppStyles.bold18().copyWith(color: textColors?.general),
                ),
                TextSpan(
                  text: CurrencyFormatUtils.formatBrl(table.totalAmount),
                  style: AppStyles.extraBold20().copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${context.translate('amount_per_person_label')} ',
                  style: AppStyles.semiBold16().copyWith(color: textColors?.general),
                ),
                TextSpan(
                  text: CurrencyFormatUtils.formatBrl(table.amountPerPerson),
                  style: AppStyles.bold18().copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          if (table.count == 0) ...[
            const SizedBox(height: 12),
            const _ZeroCountHintBanner(),
          ],
        ],
      ),
    );
  }
}

class _ZeroCountHintBanner extends StatelessWidget {
  const _ZeroCountHintBanner();

  @override
  Widget build(BuildContext context) {
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final textColors = Theme.of(context).extension<TextColors>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColors?.surface.withValues(alpha: 0.7) ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (drinksColors?.activeCardBorder ?? AppColors.primary).withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: textColors?.withLink ?? AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.translate('table_counter_zero_hint'),
              textAlign: TextAlign.start,
              style: AppStyles.medium12().copyWith(color: textColors?.general),
            ),
          ),
        ],
      ),
    );
  }
}

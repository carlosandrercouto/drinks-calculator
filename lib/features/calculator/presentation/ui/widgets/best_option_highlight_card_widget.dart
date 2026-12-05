import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_status_badge.dart';
import 'package:drinks_calculator/core/ui/widgets/beverage_icon_widget.dart';
import 'package:drinks_calculator/core/utils/brl_currency_formatter.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/comparison_result_item_entity.dart';

/// Card principal de destaque para a 1ª colocada no ranking (`Mais barato`).
class BestOptionHighlightCardWidget extends StatelessWidget {
  /// Item vencedor (menor custo por ml).
  final ComparisonResultItemEntity winner;

  const BestOptionHighlightCardWidget({
    super.key,
    required this.winner,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final title = '${context.translate(winner.nameKey)} - ${winner.volumeMl} ml';
    final packSuffix = winner.multiplier > 1
        ? ' (${winner.multiplier}x = ${winner.totalVolumeMl} ml • ${CurrencyFormatUtils.formatBrl(winner.totalPrice)})'
        : ' (${CurrencyFormatUtils.formatBrl(winner.totalPrice)})';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: drinksColors?.activeCardBorder ?? AppColors.primary,
          width: 1.8,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: BoxDecoration(
              color: drinksColors?.activeCardTint ?? AppColors.primary.withValues(alpha: 0.14),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Center(
              child: AppStatusBadge(
                label: context.translate('cheapest_badge'),
                variant: StatusBadgeVariant.cheapest,
                icon: Icons.emoji_events_rounded,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  size: 52,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppStyles.bold18().copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        packSuffix.trim(),
                        style: AppStyles.regular12().copyWith(color: textColors?.secondary),
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${CurrencyFormatUtils.formatPricePerMl(winner.pricePerMl)} ',
                              style: AppStyles.extraBold20().copyWith(color: textColors?.general),
                            ),
                            TextSpan(
                              text: context.translate('per_ml'),
                              style: AppStyles.regular14().copyWith(color: textColors?.secondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${CurrencyFormatUtils.formatBrl(winner.pricePerLiter)} ${context.translate('per_liter')}',
                        style: AppStyles.semiBold14().copyWith(color: textColors?.secondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                BeverageIconWidget(
                  iconKey: winner.iconKey,
                  width: 40,
                  height: 56,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_status_badge.dart';
import 'package:drinks_calculator/core/utils/brl_currency_formatter.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/comparison_result_item_entity.dart';

/// Card das posições `2ª` em diante no ranking comparativo.
class RankedOptionTileWidget extends StatelessWidget {
  /// Item ranqueado.
  final ComparisonResultItemEntity item;

  const RankedOptionTileWidget({
    super.key,
    required this.item,
  });

  Color _badgeCircleColor(int position) {
    if (position == 2) return AppColors.iconDark;
    if (position == 3) return AppColors.secondaryDark;
    return AppColors.textTertiaryLight;
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final badgeVariant = item.percentageMore > 25 ? StatusBadgeVariant.diffHigh : StatusBadgeVariant.diffMild;
    final packDetail = item.multiplier > 1 ? ' (${item.multiplier}x)' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: bgColors?.onSurface ?? Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _badgeCircleColor(item.rankPosition),
              shape: BoxShape.circle,
            ),
            child: Text(
              '${item.rankPosition}ª',
              style: AppStyles.bold14().copyWith(color: AppColors.navyPrimary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.translate(item.nameKey)} - ${item.volumeMl} ml$packDetail',
                  style: AppStyles.semiBold16().copyWith(color: textColors?.general),
                ),
                const SizedBox(height: 4),
                Text(
                  '${CurrencyFormatUtils.formatBrl(item.pricePerLiter)} ${context.translate('per_liter')} • ${CurrencyFormatUtils.formatPricePerMl(item.pricePerMl)} ${context.translate('per_ml')}',
                  style: AppStyles.regular12().copyWith(color: textColors?.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppStatusBadge(
            label: CurrencyFormatUtils.formatPercentageMore(item.percentageMore),
            variant: badgeVariant,
          ),
        ],
      ),
    );
  }
}

import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:flutter/material.dart';

/// Variantes semânticas dos badges do Style Guide.
enum StatusBadgeVariant {
  /// Destaque da opção mais barata (`Mais barato`).
  cheapest,

  /// Diferença percentual moderada (`<= 25%`).
  diffMild,

  /// Diferença percentual elevada (`> 25%`).
  diffHigh,
}

/// Pill/Badge semântico utilizado no ranking de resultados e no Style Guide.
class AppStatusBadge extends StatelessWidget {
  /// Texto exibido dentro do badge.
  final String label;

  /// Variante visual do badge.
  final StatusBadgeVariant variant;

  /// Ícone opcional exibido antes do texto.
  final IconData? icon;

  const AppStatusBadge({
    super.key,
    required this.label,
    required this.variant,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();

    late final Color bgColor;
    late final Color fgColor;
    Border? border;

    switch (variant) {
      case StatusBadgeVariant.cheapest:
        bgColor = drinksColors?.cheapestBadgeBg ?? AppColors.primary.withValues(alpha: 0.18);
        fgColor = drinksColors?.cheapestBadgeFg ?? AppColors.white;
        border = Border.all(color: AppColors.primary, width: 1.2);
      case StatusBadgeVariant.diffMild:
        bgColor = drinksColors?.diffBadgeMildBg ?? AppColors.warning;
        fgColor = drinksColors?.diffBadgeFg ?? AppColors.navyPrimary;
      case StatusBadgeVariant.diffHigh:
        bgColor = drinksColors?.diffBadgeHighBg ?? AppColors.diffCoral;
        fgColor = drinksColors?.diffBadgeFg ?? AppColors.navyPrimary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: variant == StatusBadgeVariant.cheapest ? AppColors.secondary : fgColor,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppStyles.bold12().copyWith(color: fgColor),
          ),
        ],
      ),
    );
  }
}

import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:flutter/material.dart';

/// Botão secundário pill do Style Guide (`#5B3A29` no Dark, `#F2A900` no Light).
class AppSecondaryButton extends StatelessWidget {
  /// Rótulo exibido no botão.
  final String label;

  /// Callback acionado ao tocar no botão.
  final VoidCallback? onPressed;

  /// Ícone opcional exibido à esquerda.
  final IconData? icon;

  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final bgColor = drinksColors?.secondaryButtonBg ?? AppColors.supportBrown;
    final fgColor = drinksColors?.secondaryButtonFg ?? AppColors.white;

    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: fgColor),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.bold16().copyWith(color: fgColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

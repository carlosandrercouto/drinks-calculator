import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:flutter/material.dart';

/// Botão vazado (Ghost) do Style Guide para ações terciárias (`Refazer Cálculo`, `Resetar Mesa`).
class AppGhostButton extends StatelessWidget {
  /// Texto exibido no botão.
  final String label;

  /// Callback acionado ao tocar no botão.
  final VoidCallback? onPressed;

  /// Ícone opcional exibido à esquerda.
  final IconData? icon;

  const AppGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final fgColor = textColors?.general ?? Theme.of(context).colorScheme.onSurface;
    final borderColor = bgColors?.onSurface ?? Theme.of(context).dividerColor;

    return SizedBox(
      height: 48,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fgColor,
          side: BorderSide(color: borderColor, width: 1.4),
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
                style: AppStyles.semiBold16().copyWith(color: fgColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

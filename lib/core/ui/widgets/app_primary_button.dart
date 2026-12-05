import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:flutter/material.dart';

/// Botão primário em formato pill do Style Guide (`#10B981`).
class AppPrimaryButton extends StatelessWidget {
  /// Texto exibido no botão.
  final String label;

  /// Callback acionado ao tocar no botão.
  final VoidCallback? onPressed;

  /// Ícone opcional exibido à esquerda do texto.
  final IconData? icon;

  /// Whether o botão está em estado de carregamento.
  final bool isLoading;

  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
          disabledForegroundColor: AppColors.white.withValues(alpha: 0.8),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: AppColors.white),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.bold16().copyWith(color: AppColors.white),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

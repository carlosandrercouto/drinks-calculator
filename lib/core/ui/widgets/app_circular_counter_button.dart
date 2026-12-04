import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Variante visual do botão circular de contagem (`-1` ou `+1`).
enum CounterButtonVariant {
  /// Decremento em vermelho (`#F44336`).
  decrement,

  /// Incremento em verde (`#10B981`).
  increment,
}

/// Botão circular grande com feedback háptico para o Contador de Mesa.
class AppCircularCounterButton extends StatelessWidget {
  /// Texto exibido no centro (`-1` ou `+1`).
  final String label;

  /// Variante visual que define a cor semântica.
  final CounterButtonVariant variant;

  /// Callback acionado no toque.
  final VoidCallback? onPressed;

  /// Diâmetro do botão circular (mínimo recomendado `>= 64px`).
  final double size;

  const AppCircularCounterButton({
    super.key,
    required this.label,
    required this.variant,
    required this.onPressed,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = variant == CounterButtonVariant.increment ? AppColors.primary : AppColors.alertRed;

    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: onPressed == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onPressed!();
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: baseColor,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: baseColor.withValues(alpha: 0.35),
          disabledForegroundColor: AppColors.white.withValues(alpha: 0.6),
          elevation: 2,
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
        child: Text(
          label,
          style: AppStyles.extraBold24().copyWith(color: AppColors.white),
        ),
      ),
    );
  }
}

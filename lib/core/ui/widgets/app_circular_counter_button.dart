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
class AppCircularCounterButton extends StatefulWidget {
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
  State<AppCircularCounterButton> createState() => _AppCircularCounterButtonState();
}

class _AppCircularCounterButtonState extends State<AppCircularCounterButton> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed == pressed) return;
    setState(() => _isPressed = pressed);
  }

  @override
  void didUpdateWidget(covariant AppCircularCounterButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onPressed == null && _isPressed) {
      _isPressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.variant == CounterButtonVariant.increment ? AppColors.primary : AppColors.alertRed;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isEnabled = widget.onPressed != null;

    return Listener(
      onPointerDown: isEnabled ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed && isEnabled ? 0.92 : 1.0,
        duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: ElevatedButton(
            onPressed: widget.onPressed == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    widget.onPressed!();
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
              widget.label,
              style: AppStyles.extraBold24().copyWith(color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}

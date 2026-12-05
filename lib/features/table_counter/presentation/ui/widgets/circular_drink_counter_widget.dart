import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_circular_counter_button.dart';
import 'package:flutter/material.dart';

/// Display circular central com anel de progresso e botões `-1` e `+1`.
class CircularDrinkCounterWidget extends StatelessWidget {
  /// Quantidade atual consumida na mesa.
  final int count;

  /// Callback acionado ao incrementar `+1`.
  final VoidCallback onIncrement;

  /// Callback acionado ao decrementar `-1`.
  final VoidCallback onDecrement;

  const CircularDrinkCounterWidget({
    super.key,
    required this.count,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final progress = count == 0 ? 0.0 : ((count % 12) == 0 ? 1.0 : (count % 12) / 12.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 170,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress),
                duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                builder: (context, animatedProgress, _) {
                  return SizedBox(
                    width: 170,
                    height: 170,
                    child: CircularProgressIndicator(
                      value: animatedProgress,
                      strokeWidth: 10,
                      backgroundColor: bgColors?.onSurface ?? AppColors.borderDark,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      strokeCap: StrokeCap.round,
                    ),
                  );
                },
              ),
              AnimatedSwitcher(
                duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 160),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  if (disableAnimations) {
                    return child;
                  }
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.86, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  count.toString(),
                  key: ValueKey<int>(count),
                  style: AppStyles.extraBold32().copyWith(
                    fontSize: 46,
                    color: textColors?.general,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppCircularCounterButton(
              label: '-1',
              variant: CounterButtonVariant.decrement,
              onPressed: count > 0 ? onDecrement : null,
            ),
            const SizedBox(width: 28),
            AppCircularCounterButton(
              label: '+1',
              variant: CounterButtonVariant.increment,
              onPressed: onIncrement,
            ),
          ],
        ),
      ],
    );
  }
}

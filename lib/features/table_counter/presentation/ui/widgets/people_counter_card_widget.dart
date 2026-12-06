import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_circular_counter_button.dart';
import 'package:flutter/material.dart';

/// Card visual principal para selecionar a quantidade de pessoas na mesa (`1` a `99`).
class PeopleCounterCardWidget extends StatelessWidget {
  /// Quantidade atual de pessoas na mesa (`>= 1`).
  final int peopleCount;

  /// Callback acionado ao incrementar `+1` pessoa.
  final VoidCallback onIncrement;

  /// Callback acionado ao decrementar `-1` pessoa.
  final VoidCallback onDecrement;

  static const int maxVisibleIcons = 10;
  static const int maxPeopleCount = 99;

  const PeopleCounterCardWidget({
    super.key,
    required this.peopleCount,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final textColors = Theme.of(context).extension<TextColors>();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final safePeople = peopleCount.clamp(1, maxPeopleCount);
    final visibleIcons = safePeople.clamp(1, maxVisibleIcons);
    final extraPeople = safePeople - maxVisibleIcons;
    final peopleLabel = safePeople == 1 ? context.translate('person_singular') : context.translate('person_plural');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColors?.surface ?? Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: bgColors?.onSurface ?? Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  context.translate('people_at_table_label'),
                  style: AppStyles.semiBold14().copyWith(color: textColors?.secondary),
                ),
              ),
              AnimatedSwitcher(
                duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 160),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                child: Row(
                  key: ValueKey<int>(safePeople),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$safePeople',
                      style: AppStyles.extraBold28().copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      peopleLabel,
                      style: AppStyles.medium12().copyWith(color: textColors?.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int index = 0; index < visibleIcons; index++)
                _AnimatedPersonBadge(
                  key: ValueKey<int>(index),
                  disableAnimations: disableAnimations,
                ),
              if (extraPeople > 0) _OverflowPeopleBadge(extraCount: extraPeople),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Semantics(
                label: context.translate('remove_person_semantics'),
                button: true,
                enabled: safePeople > 1,
                child: AppCircularCounterButton(
                  label: '-1',
                  variant: CounterButtonVariant.decrement,
                  size: 64,
                  onPressed: safePeople > 1 ? onDecrement : null,
                ),
              ),
              const SizedBox(width: 28),
              Semantics(
                label: context.translate('add_person_semantics'),
                button: true,
                enabled: safePeople < maxPeopleCount,
                child: AppCircularCounterButton(
                  label: '+1',
                  variant: CounterButtonVariant.increment,
                  size: 64,
                  onPressed: safePeople < maxPeopleCount ? onIncrement : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedPersonBadge extends StatelessWidget {
  final bool disableAnimations;

  const _AnimatedPersonBadge({
    super.key,
    required this.disableAnimations,
  });

  @override
  Widget build(BuildContext context) {
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final badge = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: drinksColors?.activeCardTint ?? AppColors.primary.withValues(alpha: 0.14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      child: const Icon(
        Icons.person_rounded,
        size: 20,
        color: AppColors.primary,
      ),
    );

    if (disableAnimations) {
      return badge;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.75, end: 1.0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: badge,
    );
  }
}

class _OverflowPeopleBadge extends StatelessWidget {
  final int extraCount;

  const _OverflowPeopleBadge({required this.extraCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '+$extraCount',
        style: AppStyles.bold12().copyWith(color: AppColors.white),
      ),
    );
  }
}

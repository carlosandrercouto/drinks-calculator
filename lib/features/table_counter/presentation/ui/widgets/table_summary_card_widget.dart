import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/utils/brl_currency_formatter.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/table_counter_entity.dart';

/// Card destacado exibindo o Valor por Pessoa em destaque, Subtotal, Taxa do Garçom e Total Geral.
class TableSummaryCardWidget extends StatelessWidget {
  /// Estado atual da conta na mesa.
  final TableCounterEntity table;

  const TableSummaryCardWidget({
    super.key,
    required this.table,
  });

  String _formatPercent(double percent) {
    final isInt = (percent - percent.roundToDouble()).abs() < 0.01;
    return isInt ? percent.round().toString() : percent.toStringAsFixed(1).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isZeroBill = table.billTotal <= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: drinksColors?.activeCardTint ?? AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: drinksColors?.activeCardBorder ?? AppColors.primary,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            context.translate('amount_per_person_label'),
            textAlign: TextAlign.center,
            style: AppStyles.semiBold14().copyWith(color: textColors?.secondary),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatUtils.formatBrl(table.amountPerPerson),
            textAlign: TextAlign.center,
            style: AppStyles.extraBold28().copyWith(color: AppColors.primary),
          ),
          const Divider(height: 24),
          _SummaryBreakdownRow(
            label: context.translate('subtotal_label'),
            value: CurrencyFormatUtils.formatBrl(table.subtotal),
          ),
          const SizedBox(height: 6),
          _SummaryBreakdownRow(
            label: '${context.translate('service_fee_summary_label')} (${_formatPercent(table.serviceFeePercent)}%)',
            value: CurrencyFormatUtils.formatBrl(table.serviceFeeAmount),
          ),
          const SizedBox(height: 6),
          _SummaryBreakdownRow(
            label: context.translate('grand_total_label'),
            value: CurrencyFormatUtils.formatBrl(table.totalAmount),
            isEmphasis: true,
          ),
          if (disableAnimations)
            isZeroBill
                ? const _ZeroBillHintSection(key: ValueKey<String>('zero_hint'))
                : const SizedBox.shrink(key: ValueKey<String>('empty_hint'))
          else
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                child: isZeroBill
                    ? const _ZeroBillHintSection(key: ValueKey<String>('zero_hint'))
                    : const SizedBox.shrink(key: ValueKey<String>('empty_hint')),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryBreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isEmphasis;

  const _SummaryBreakdownRow({
    required this.label,
    required this.value,
    this.isEmphasis = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: (isEmphasis ? AppStyles.bold16() : AppStyles.regular14()).copyWith(
              color: isEmphasis ? textColors?.general : textColors?.secondary,
            ),
          ),
        ),
        Text(
          value,
          style: (isEmphasis ? AppStyles.bold16() : AppStyles.semiBold14()).copyWith(
            color: textColors?.general,
          ),
        ),
      ],
    );
  }
}

class _ZeroBillHintSection extends StatelessWidget {
  const _ZeroBillHintSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 12),
        _ZeroBillHintBanner(),
      ],
    );
  }
}

class _ZeroBillHintBanner extends StatelessWidget {
  const _ZeroBillHintBanner();

  @override
  Widget build(BuildContext context) {
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();
    final textColors = Theme.of(context).extension<TextColors>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColors?.surface.withValues(alpha: 0.7) ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (drinksColors?.activeCardBorder ?? AppColors.primary).withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: textColors?.withLink ?? AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.translate('split_bill_zero_hint'),
              textAlign: TextAlign.start,
              style: AppStyles.medium12().copyWith(color: textColors?.general),
            ),
          ),
        ],
      ),
    );
  }
}

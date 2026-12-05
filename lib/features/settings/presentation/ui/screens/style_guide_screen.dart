import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/ui_export.dart';
import 'package:flutter/material.dart';

/// Vitrine interativa do Design System & Style Guide em `lib/core/ui/widgets/`.
class StyleGuideScreen extends StatefulWidget {
  const StyleGuideScreen({super.key});

  @override
  State<StyleGuideScreen> createState() => _StyleGuideScreenState();
}

class _StyleGuideScreenState extends State<StyleGuideScreen> {
  double _samplePrice = 12.50;
  int _sampleQty = 6;
  int _sampleCounter = 4;

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.translate('style_guide_title'),
          style: AppStyles.bold20().copyWith(color: textColors?.general),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionHeader(title: context.translate('style_guide_colors')),
            const Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ColorSwatchTile(label: 'Navy #0A192F', color: AppColors.navyPrimary),
                _ColorSwatchTile(label: 'Primary #10B981', color: AppColors.primary),
                _ColorSwatchTile(label: 'Secondary #F2A900', color: AppColors.secondary),
                _ColorSwatchTile(label: 'Alert #F44336', color: AppColors.alertRed),
                _ColorSwatchTile(label: 'Support #5B3A29', color: AppColors.supportBrown),
                _ColorSwatchTile(label: 'Neutral #FFFFF1', color: AppColors.neutralOffWhite),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: context.translate('style_guide_buttons')),
            AppPrimaryButton(
              label: context.translate('calculate'),
              onPressed: () {},
            ),
            const SizedBox(height: 10),
            AppSecondaryButton(
              label: context.translate('clear'),
              onPressed: () {},
            ),
            const SizedBox(height: 10),
            AppGhostButton(
              label: context.translate('recalculate'),
              onPressed: () {},
            ),
            const SizedBox(height: 10),
            AppPrimaryButton(
              label: context.translate('share_result'),
              icon: Icons.share_rounded,
              onPressed: () {},
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppCircularCounterButton(
                  label: '-1',
                  variant: CounterButtonVariant.decrement,
                  onPressed: _sampleCounter > 0 ? () => setState(() => _sampleCounter -= 1) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    '$_sampleCounter',
                    style: AppStyles.extraBold28().copyWith(color: textColors?.general),
                  ),
                ),
                AppCircularCounterButton(
                  label: '+1',
                  variant: CounterButtonVariant.increment,
                  onPressed: () => setState(() => _sampleCounter += 1),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: context.translate('style_guide_badges')),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppStatusBadge(
                  label: context.translate('cheapest_badge'),
                  variant: StatusBadgeVariant.cheapest,
                  icon: Icons.emoji_events_rounded,
                ),
                const AppStatusBadge(
                  label: '+13,33%',
                  variant: StatusBadgeVariant.diffMild,
                ),
                const AppStatusBadge(
                  label: '+38,09%',
                  variant: StatusBadgeVariant.diffHigh,
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: context.translate('style_guide_inputs')),
            Row(
              children: [
                Expanded(
                  child: AppCurrencyTextField(
                    value: _samplePrice,
                    onChanged: (val) => setState(() => _samplePrice = val),
                  ),
                ),
                const SizedBox(width: 12),
                AppQuantityStepper(
                  value: _sampleQty,
                  onChanged: (val) => setState(() => _sampleQty = val),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: context.translate('style_guide_icons')),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: BeverageIconWidget.validIconKeys
                  .map(
                    (key) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BeverageIconWidget(iconKey: key, width: 42, height: 56),
                        const SizedBox(height: 4),
                        Text(
                          key.replaceAll('_', ' '),
                          style: AppStyles.regular10().copyWith(color: textColors?.secondary),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: AppStyles.bold18().copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  final String label;
  final Color color;

  const _ColorSwatchTile({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppStyles.regular10().copyWith(color: textColors?.secondary),
        ),
      ],
    );
  }
}

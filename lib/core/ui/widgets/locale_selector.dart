import 'package:drinks_calculator/core/providers/locale_provider.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Widget global para seleção do idioma da aplicação (`pt_BR` ou `en_US`).
class LocaleSelector extends StatelessWidget {
  const LocaleSelector({super.key});

  static const _supportedLocales = [
    Locale('pt', 'BR'),
    Locale('en', 'US'),
  ];

  static const _localeLabels = {
    'pt': '🇧🇷  Português (BR)',
    'en': '🇺🇸  English (US)',
  };

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();

    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, _) {
        final selected = _supportedLocales.firstWhere(
          (item) => item.languageCode == localeProvider.locale.languageCode,
          orElse: () => _supportedLocales.first,
        );

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: bgColors?.surface ?? Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: bgColors?.onSurface ?? Theme.of(context).dividerColor,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Locale>(
              isExpanded: true,
              value: selected,
              dropdownColor: bgColors?.surface ?? Theme.of(context).colorScheme.surface,
              icon: const Icon(
                Icons.language_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              style: AppStyles.medium14().copyWith(color: textColors?.general),
              items: _supportedLocales.map((locale) {
                return DropdownMenuItem<Locale>(
                  value: locale,
                  child: Text(
                    _localeLabels[locale.languageCode] ?? locale.languageCode,
                    style: AppStyles.medium14().copyWith(color: textColors?.general),
                  ),
                );
              }).toList(),
              onChanged: (Locale? newLocale) async {
                if (newLocale != null) {
                  await localeProvider.setLocale(newLocale);
                }
              },
            ),
          ),
        );
      },
    );
  }
}

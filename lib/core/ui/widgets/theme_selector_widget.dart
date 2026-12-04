import 'package:drinks_calculator/core/enums/app_theme_type_enum.dart';
import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/providers/theme_provider.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Widget reutilizável para seleção de tema (`System`, `MonLight`, `MonDark`).
class ThemeSelectorWidget extends StatelessWidget {
  const ThemeSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        final currentTheme = themeProvider.currentTheme;
        final isAutomatic = currentTheme == AppThemeType.System;
        final isDarkMode =
            currentTheme == AppThemeType.MonDark ||
            (isAutomatic && MediaQuery.platformBrightnessOf(context) == Brightness.dark);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                context.translate('theme'),
                style: AppStyles.bold18().copyWith(color: AppColors.primary),
              ),
            ),
            SwitchListTile.adaptive(
              title: Text(
                context.translate('automatic'),
                style: AppStyles.semiBold16().copyWith(color: textColors?.general),
              ),
              subtitle: Text(
                context.translate('use_system_default'),
                style: AppStyles.regular14().copyWith(color: textColors?.secondary),
              ),
              value: isAutomatic,
              activeThumbColor: AppColors.primary,
              onChanged: (bool value) {
                if (value) {
                  themeProvider.setTheme(AppThemeType.System);
                } else {
                  final brightness = MediaQuery.platformBrightnessOf(context);
                  themeProvider.setTheme(
                    brightness == Brightness.dark ? AppThemeType.MonDark : AppThemeType.MonLight,
                  );
                }
              },
            ),
            SwitchListTile.adaptive(
              title: Text(
                context.translate('dark_mode'),
                style: AppStyles.semiBold16().copyWith(color: textColors?.general),
              ),
              value: isDarkMode,
              activeThumbColor: AppColors.primary,
              onChanged: (bool value) {
                themeProvider.setTheme(
                  value ? AppThemeType.MonDark : AppThemeType.MonLight,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

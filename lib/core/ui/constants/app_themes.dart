import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:flutter/material.dart';

import '../../enums/app_theme_type_enum.dart';
import 'app_colors.dart';

/// Mapa de temas configurados da aplicação (`MonLight` e `MonDark`).
final Map<AppThemeType, ThemeData> appThemeData = {
  AppThemeType.MonLight: _buildLightTheme(),
  AppThemeType.MonDark: _buildDarkTheme(),
  AppThemeType.System: _buildDarkTheme(),
};

/// Constrói o [ThemeData] para o modo claro seguindo o Style Guide Light.
ThemeData _buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'OpenSans',
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      secondary: AppColors.secondary,
      onSecondary: AppColors.navyPrimary,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
      error: AppColors.error,
      onError: AppColors.white,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundLight,
      foregroundColor: AppColors.textPrimaryLight,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderLight),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceLight,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondaryLight,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputFillLight,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.dividerLight,
      thickness: 1,
    ),
    iconTheme: const IconThemeData(
      color: AppColors.iconLight,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      TextColors(
        withLink: AppColors.primaryDark,
        general: AppColors.textPrimaryLight,
        secondary: AppColors.textSecondaryLight,
        blackedOut: AppColors.textBlackedOutLight,
      ),
      BackgroundExtensionColors(
        background: AppColors.backgroundLight,
        onBackground: AppColors.borderLight,
        surface: AppColors.surfaceLight,
        onSurface: AppColors.borderLight,
      ),
      DrinksThemeColors(
        secondaryButtonBg: AppColors.secondary,
        secondaryButtonFg: AppColors.navyPrimary,
        inputFill: AppColors.inputFillLight,
        activeCardBorder: AppColors.primary,
        activeCardTint: Color(0x1A10B981),
        cheapestBadgeBg: Color(0xFFE6F9F1),
        cheapestBadgeFg: AppColors.primaryDark,
        diffBadgeMildBg: Color(0xFFFED7AA),
        diffBadgeHighBg: Color(0xFFFECACA),
        diffBadgeFg: AppColors.navyPrimary,
      ),
    ],
  );
}

/// Constrói o [ThemeData] para o modo escuro seguindo o Style Guide Dark (`#0A192F`).
ThemeData _buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'OpenSans',
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      secondary: AppColors.secondary,
      onSecondary: AppColors.navyPrimary,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textDark,
      error: AppColors.error,
      onError: AppColors.white,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundDark,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderDark),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceDark,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondaryDark,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputFillDark,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.dividerDark,
      thickness: 1,
    ),
    iconTheme: const IconThemeData(
      color: AppColors.iconDark,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      TextColors(
        withLink: AppColors.primaryLight,
        general: AppColors.textDark,
        secondary: AppColors.textSecondaryDark,
        blackedOut: AppColors.textBlackedOutDark,
      ),
      BackgroundExtensionColors(
        background: AppColors.backgroundDark,
        onBackground: AppColors.borderDark,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.borderDark,
      ),
      DrinksThemeColors(
        secondaryButtonBg: AppColors.supportBrown,
        secondaryButtonFg: AppColors.white,
        inputFill: AppColors.inputFillDark,
        activeCardBorder: AppColors.primary,
        activeCardTint: Color(0x2210B981),
        cheapestBadgeBg: Color(0xFF163B3A),
        cheapestBadgeFg: AppColors.white,
        diffBadgeMildBg: AppColors.warning,
        diffBadgeHighBg: AppColors.diffCoral,
        diffBadgeFg: AppColors.navyPrimary,
      ),
    ],
  );
}

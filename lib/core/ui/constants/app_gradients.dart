import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gradientes reutilizáveis alinhados ao Design System.
class AppGradients {
  AppGradients._();

  /// Gradiente primário esmeralda.
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente secundário âmbar.
  static const LinearGradient secondary = LinearGradient(
    colors: [AppColors.secondaryDark, AppColors.secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente de fundo para modo claro.
  static const LinearGradient backgroundLight = LinearGradient(
    colors: [AppColors.backgroundLight, AppColors.surfaceLight],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Gradiente de fundo para modo escuro.
  static const LinearGradient backgroundDark = LinearGradient(
    colors: [AppColors.backgroundDark, AppColors.surfaceDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Gradiente de acento.
  static const LinearGradient accent = LinearGradient(
    colors: [AppColors.primaryDark, AppColors.accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

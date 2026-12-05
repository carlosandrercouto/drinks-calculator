import 'package:flutter/material.dart';

/// Paleta oficial de cores da Calculadora de Bebidas (Style Guide Dark e Light).
class AppColors {
  AppColors._();

  // region: Identidade & Ações (Style Guide)
  // ===========================================================================

  /// Cor principal navy escura do Style Guide (`#0A192F`).
  static const Color navyPrimary = Color(0xFF0A192F);

  /// Cor de destaque / CTA primário esmeralda (`#10B981`).
  static const Color primary = Color(0xFF10B981);

  /// Variação clara do destaque esmeralda.
  static const Color primaryLight = Color(0xFF34D399);

  /// Variação escura do destaque esmeralda.
  static const Color primaryDark = Color(0xFF059669);

  /// Cor secundária âmbar/ouro (`#F2A900`).
  static const Color secondary = Color(0xFFF2A900);

  /// Variação clara da cor secundária.
  static const Color secondaryLight = Color(0xFFFBBF24);

  /// Variação escura da cor secundária.
  static const Color secondaryDark = Color(0xFFD97706);

  /// Cor de acento esmeralda.
  static const Color accent = Color(0xFF10B981);

  /// Cor de apoio/alerta vermelha (`#F44336`).
  static const Color alertRed = Color(0xFFF44336);

  /// Cor de suporte marrom (`#5B3A29`).
  static const Color supportBrown = Color(0xFF5B3A29);

  /// Cor neutra off-white (`#FFFFF1`).
  static const Color neutralOffWhite = Color(0xFFFFFFF1);

  /// Branco puro.
  static const Color white = Color(0xFFFFFFFF);

  /// Preto profundo azulado para textos em modo claro.
  static const Color black = Color(0xFF0A192F);

  // region: Backgrounds & Superfícies
  // ===========================================================================

  /// Fundo principal em modo claro.
  static const Color backgroundLight = Color(0xFFF4F7FB);

  /// Fundo principal em modo escuro (`#0A192F`).
  static const Color backgroundDark = Color(0xFF0A192F);

  /// Superfície elevada em modo claro.
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Superfície elevada em modo escuro.
  static const Color surfaceDark = Color(0xFF112240);

  /// Fundo de cards em modo claro.
  static const Color cardLight = Color(0xFFFFFFFF);

  /// Fundo de cards em modo escuro.
  static const Color cardDark = Color(0xFF13294B);

  /// Preenchimento interno de inputs em modo claro.
  static const Color inputFillLight = Color(0xFFE8EEF5);

  /// Preenchimento interno de inputs em modo escuro.
  static const Color inputFillDark = Color(0xFF0D213A);

  // region: Estados & Badges
  // ===========================================================================

  /// Sucesso / economia máxima.
  static const Color success = Color(0xFF10B981);

  /// Atenção / diferença intermediária.
  static const Color warning = Color(0xFFFB923C);

  /// Erro / diferença alta.
  static const Color error = Color(0xFFF44336);

  /// Badge coral de diferença percentual suave.
  static const Color diffCoral = Color(0xFFF87171);

  /// Badge âmbar de diferença percentual moderada.
  static const Color diffAmber = Color(0xFFFBBF24);

  /// Informação.
  static const Color info = Color(0xFF38BDF8);

  // region: Bordas & Divisores
  // ===========================================================================

  /// Borda neutra em modo claro.
  static const Color borderLight = Color(0xFFCBD5E1);

  /// Borda neutra em modo escuro.
  static const Color borderDark = Color(0xFF233B5C);

  /// Divisor em modo claro.
  static const Color dividerLight = Color(0xFFE2E8F0);

  /// Divisor em modo escuro.
  static const Color dividerDark = Color(0xFF1E3452);

  // region: Textos & Ícones
  // ===========================================================================

  /// Texto primário em modo claro.
  static const Color textPrimaryLight = Color(0xFF0A192F);

  /// Texto secundário em modo claro.
  static const Color textSecondaryLight = Color(0xFF475569);

  /// Texto terciário em modo claro.
  static const Color textTertiaryLight = Color(0xFF64748B);

  /// Texto de máximo contraste em modo claro.
  static const Color textBlackedOutLight = Color(0xFF0A192F);

  /// Texto primário em modo escuro.
  static const Color textDark = Color(0xFFFFFFF1);

  /// Texto secundário em modo escuro.
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  /// Texto de máximo contraste em modo escuro.
  static const Color textBlackedOutDark = Color(0xFFFFFFFF);

  /// Ícones em modo claro.
  static const Color iconLight = Color(0xFF334155);

  /// Ícones em modo escuro.
  static const Color iconDark = Color(0xFFCBD5E1);

  // region: Overlays
  // ===========================================================================

  /// Scrim escuro padrão.
  static const Color overlay = Color(0x80000000);

  /// Scrim leve.
  static const Color overlayLight = Color(0x1F10B981);
}

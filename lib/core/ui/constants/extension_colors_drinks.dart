import 'package:flutter/material.dart';

/// Extensão de tema com tokens semânticos específicos da Calculadora de Bebidas.
class DrinksThemeColors extends ThemeExtension<DrinksThemeColors> {
  /// Fundo do botão secundário (`#5B3A29` no Dark, `#F2A900` no Light).
  final Color secondaryButtonBg;

  /// Texto do botão secundário.
  final Color secondaryButtonFg;

  /// Fundo de preenchimento dos campos de entrada.
  final Color inputFill;

  /// Borda de card ativo/preenchido.
  final Color activeCardBorder;

  /// Fundo sutil de card ativo ou resumo de destaque.
  final Color activeCardTint;

  /// Fundo do badge "Mais barato".
  final Color cheapestBadgeBg;

  /// Texto do badge "Mais barato".
  final Color cheapestBadgeFg;

  /// Fundo do pill de diferença percentual moderada.
  final Color diffBadgeMildBg;

  /// Fundo do pill de diferença percentual alta.
  final Color diffBadgeHighBg;

  /// Texto sobre os pills de diferença percentual.
  final Color diffBadgeFg;

  const DrinksThemeColors({
    required this.secondaryButtonBg,
    required this.secondaryButtonFg,
    required this.inputFill,
    required this.activeCardBorder,
    required this.activeCardTint,
    required this.cheapestBadgeBg,
    required this.cheapestBadgeFg,
    required this.diffBadgeMildBg,
    required this.diffBadgeHighBg,
    required this.diffBadgeFg,
  });

  @override
  DrinksThemeColors copyWith({
    Color? secondaryButtonBg,
    Color? secondaryButtonFg,
    Color? inputFill,
    Color? activeCardBorder,
    Color? activeCardTint,
    Color? cheapestBadgeBg,
    Color? cheapestBadgeFg,
    Color? diffBadgeMildBg,
    Color? diffBadgeHighBg,
    Color? diffBadgeFg,
  }) {
    return DrinksThemeColors(
      secondaryButtonBg: secondaryButtonBg ?? this.secondaryButtonBg,
      secondaryButtonFg: secondaryButtonFg ?? this.secondaryButtonFg,
      inputFill: inputFill ?? this.inputFill,
      activeCardBorder: activeCardBorder ?? this.activeCardBorder,
      activeCardTint: activeCardTint ?? this.activeCardTint,
      cheapestBadgeBg: cheapestBadgeBg ?? this.cheapestBadgeBg,
      cheapestBadgeFg: cheapestBadgeFg ?? this.cheapestBadgeFg,
      diffBadgeMildBg: diffBadgeMildBg ?? this.diffBadgeMildBg,
      diffBadgeHighBg: diffBadgeHighBg ?? this.diffBadgeHighBg,
      diffBadgeFg: diffBadgeFg ?? this.diffBadgeFg,
    );
  }

  @override
  DrinksThemeColors lerp(ThemeExtension<DrinksThemeColors>? other, double t) {
    if (other is! DrinksThemeColors) {
      return this;
    }

    return DrinksThemeColors(
      secondaryButtonBg: Color.lerp(secondaryButtonBg, other.secondaryButtonBg, t)!,
      secondaryButtonFg: Color.lerp(secondaryButtonFg, other.secondaryButtonFg, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      activeCardBorder: Color.lerp(activeCardBorder, other.activeCardBorder, t)!,
      activeCardTint: Color.lerp(activeCardTint, other.activeCardTint, t)!,
      cheapestBadgeBg: Color.lerp(cheapestBadgeBg, other.cheapestBadgeBg, t)!,
      cheapestBadgeFg: Color.lerp(cheapestBadgeFg, other.cheapestBadgeFg, t)!,
      diffBadgeMildBg: Color.lerp(diffBadgeMildBg, other.diffBadgeMildBg, t)!,
      diffBadgeHighBg: Color.lerp(diffBadgeHighBg, other.diffBadgeHighBg, t)!,
      diffBadgeFg: Color.lerp(diffBadgeFg, other.diffBadgeFg, t)!,
    );
  }
}

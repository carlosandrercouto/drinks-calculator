import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Utilitário de formatação e parsing de valores monetários em BRL (`R$`).
class CurrencyFormatUtils {
  CurrencyFormatUtils._();

  static final NumberFormat _brlTwoDecimals = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  static final NumberFormat _brlPlainTwoDecimals = NumberFormat.decimalPatternDigits(
    locale: 'pt_BR',
    decimalDigits: 2,
  );

  static final NumberFormat _brlThreeDecimals = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 3,
  );

  static final NumberFormat _brlFourDecimals = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 4,
  );

  static final NumberFormat _percentFormat = NumberFormat.decimalPatternDigits(
    locale: 'pt_BR',
    decimalDigits: 2,
  );

  /// Formata [value] como moeda BRL padrão (`R$ 12,34`).
  static String formatBrl(double value) => _brlTwoDecimals.format(value);

  /// Formata [value] sem símbolo para preenchimento de input (`12,34`).
  static String formatInputDigits(double value) {
    if (value <= 0) return '';
    return _brlPlainTwoDecimals.format(value);
  }

  /// Formata o custo por mililitro com precisão adequada (`R$ 0,008` ou `R$ 0,0085`).
  static String formatPricePerMl(double value) {
    final scaledThree = (value * 1000).roundToDouble() / 1000;
    if ((value - scaledThree).abs() < 0.00005) {
      return _brlThreeDecimals.format(value);
    }
    return _brlFourDecimals.format(value);
  }

  /// Formata um percentual de acréscimo (`+13,33%`).
  static String formatPercentageMore(double value) {
    return '+${_percentFormat.format(value)}%';
  }

  /// Converte qualquer texto com dígitos em valor decimal em reais (dividindo centavos por 100).
  static double parseCentsText(String rawText) {
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0.0;
    final cents = int.tryParse(digitsOnly) ?? 0;
    return cents / 100.0;
  }
}

/// Formatter de entrada monetária BRL baseado em centavos (ex.: digitar `850` gera `8,50`).
class BrlCurrencyInputFormatter extends TextInputFormatter {
  /// Quantidade máxima de dígitos permitida no campo.
  final int maxDigits;

  const BrlCurrencyInputFormatter({this.maxDigits = 9});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final clipped = digitsOnly.length > maxDigits ? digitsOnly.substring(0, maxDigits) : digitsOnly;
    final cents = int.tryParse(clipped) ?? 0;
    if (cents == 0) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final formatted = CurrencyFormatUtils.formatInputDigits(cents / 100.0);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

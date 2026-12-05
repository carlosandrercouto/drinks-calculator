import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/utils/brl_currency_formatter.dart';
import 'package:flutter/material.dart';

/// Campo de texto monetário padronizado com máscara de centavos BRL (`R$`).
class AppCurrencyTextField extends StatefulWidget {
  /// Valor atual em reais (`double`).
  final double value;

  /// Callback disparado sempre que o valor numérico muda.
  final ValueChanged<double> onChanged;

  /// Prefixo monetário exibido no campo (ex.: `R$`).
  final String currencyPrefix;

  /// Texto de placeholder quando vazio (`0,00`).
  final String hintText;

  /// Ação do teclado ao submeter.
  final TextInputAction textInputAction;

  const AppCurrencyTextField({
    super.key,
    required this.value,
    required this.onChanged,
    this.currencyPrefix = 'R\$',
    this.hintText = '0,00',
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<AppCurrencyTextField> createState() => _AppCurrencyTextFieldState();
}

class _AppCurrencyTextFieldState extends State<AppCurrencyTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: CurrencyFormatUtils.formatInputDigits(widget.value),
    );
  }

  @override
  void didUpdateWidget(covariant AppCurrencyTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentParsed = CurrencyFormatUtils.parseCentsText(_controller.text);
    if ((currentParsed - widget.value).abs() > 0.001) {
      final formatted = CurrencyFormatUtils.formatInputDigits(widget.value);
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return TextField(
      controller: _controller,
      keyboardType: TextInputType.number,
      textCapitalization: TextCapitalization.none,
      textInputAction: widget.textInputAction,
      inputFormatters: const [BrlCurrencyInputFormatter()],
      style: AppStyles.semiBold14().copyWith(color: textColors?.general),
      decoration: InputDecoration(
        prefixText: '${widget.currencyPrefix} ',
        prefixStyle: AppStyles.semiBold14().copyWith(color: textColors?.secondary),
        hintText: widget.hintText,
        hintStyle: AppStyles.regular14().copyWith(color: textColors?.secondary),
      ),
      onChanged: (text) {
        widget.onChanged(CurrencyFormatUtils.parseCentsText(text));
      },
    );
  }
}

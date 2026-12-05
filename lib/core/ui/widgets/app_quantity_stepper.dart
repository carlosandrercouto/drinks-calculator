import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_drinks.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Controle de multiplicador livre com botões `-` e `+` e edição numérica direta (padrão `1`).
class AppQuantityStepper extends StatefulWidget {
  /// Quantidade atual (`>= 1`).
  final int value;

  /// Callback acionado quando a quantidade é alterada.
  final ValueChanged<int> onChanged;

  /// Quantidade mínima permitida.
  final int minValue;

  /// Quantidade máxima permitida.
  final int maxValue;

  const AppQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.minValue = 1,
    this.maxValue = 999,
  });

  @override
  State<AppQuantityStepper> createState() => _AppQuantityStepperState();
}

class _AppQuantityStepperState extends State<AppQuantityStepper> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(covariant AppQuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    final parsed = int.tryParse(_controller.text);
    if (parsed != widget.value) {
      final text = widget.value.toString();
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _step(int delta) {
    final next = (widget.value + delta).clamp(widget.minValue, widget.maxValue);
    if (next != widget.value) {
      HapticFeedback.selectionClick();
      widget.onChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final drinksColors = Theme.of(context).extension<DrinksThemeColors>();

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: drinksColors?.inputFill ?? bgColors?.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: bgColors?.onSurface ?? AppColors.borderDark,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepIconButton(
            icon: Icons.remove_rounded,
            enabled: widget.value > widget.minValue,
            onTap: () => _step(-1),
          ),
          SizedBox(
            width: 38,
            child: TextField(
              controller: _controller,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              style: AppStyles.bold14().copyWith(color: textColors?.general),
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (raw) {
                final parsed = int.tryParse(raw);
                if (parsed != null && parsed >= widget.minValue) {
                  widget.onChanged(parsed.clamp(widget.minValue, widget.maxValue));
                }
              },
              onSubmitted: (raw) {
                final parsed = int.tryParse(raw) ?? widget.minValue;
                final clamped = parsed.clamp(widget.minValue, widget.maxValue);
                _controller.text = clamped.toString();
                widget.onChanged(clamped);
              },
            ),
          ),
          _StepIconButton(
            icon: Icons.add_rounded,
            enabled: widget.value < widget.maxValue,
            onTap: () => _step(1),
          ),
        ],
      ),
    );
  }
}

class _StepIconButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 36,
        height: 44,
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.primary : (textColors?.secondary.withValues(alpha: 0.4) ?? AppColors.iconDark),
        ),
      ),
    );
  }
}

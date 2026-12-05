import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_currency_text_field.dart';
import 'package:drinks_calculator/core/ui/widgets/app_ghost_button.dart';
import 'package:drinks_calculator/core/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/table_counter_entity.dart';
import '../../bloc/table_counter_bloc.dart';
import '../widgets/widgets_export.dart';

/// Tela do Contador de Mesa & Racha Conta (Aba 2 da BottomNavigationBar).
class TableCounterScreen extends StatefulWidget {
  const TableCounterScreen({super.key});

  @override
  State<TableCounterScreen> createState() => _TableCounterScreenState();
}

class _TableCounterScreenState extends State<TableCounterScreen> {
  late TableCounterBloc _bloc;
  late final TextEditingController _peopleController;
  late final TextEditingController _feeController;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<TableCounterBloc>(context);
    _peopleController = TextEditingController(text: '1');
    _feeController = TextEditingController(text: '10');
    if (_bloc.state is TableCounterInitialState) {
      _bloc.add(const InitializeTableCounterEvent());
    }
  }

  @override
  void dispose() {
    _peopleController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  TableCounterEntity? _extractEntity(TableCounterState state) {
    if (state is TableCounterLoadedState) return state.table;
    if (state is TableCounterResetSuccessState) return state.table;
    if (state is TableCounterErrorState) return state.table;
    return null;
  }

  void _syncControllers(TableCounterEntity table) {
    final currentPeople = int.tryParse(_peopleController.text);
    if (currentPeople != table.peopleCount) {
      final text = table.peopleCount.toString();
      _peopleController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    final currentFee = double.tryParse(_feeController.text.replaceAll(',', '.'));
    if (currentFee == null || (currentFee - table.serviceFeePercent).abs() > 0.01) {
      final isInt = (table.serviceFeePercent - table.serviceFeePercent.roundToDouble()).abs() < 0.01;
      final text = isInt ? table.serviceFeePercent.round().toString() : table.serviceFeePercent.toStringAsFixed(1);
      _feeController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            context.translate('table_counter_title'),
            style: AppStyles.bold20().copyWith(color: textColors?.general),
          ),
        ),
        body: SafeArea(
          child: BlocConsumer<TableCounterBloc, TableCounterState>(
            bloc: _bloc,
            listenWhen: (_, current) => current is TableCounterResetSuccessState,
            listener: (context, state) {
              SnackBarUtils.showSnackBarBlack(
                context: context,
                message: context.translate('table_reset_success', listen: false),
              );
            },
            builder: (context, state) {
              if (state is TableCounterLoadingState || state is TableCounterInitialState) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              final table = _extractEntity(state) ?? const TableCounterEntity();
              _syncControllers(table);

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  children: [
                    CircularDrinkCounterWidget(
                      count: table.count,
                      onIncrement: () => _bloc.add(const IncrementDrinkCountEvent()),
                      onDecrement: () => _bloc.add(const DecrementDrinkCountEvent()),
                    ),
                    const SizedBox(height: 24),
                    _TableInputsRow(
                      table: table,
                      peopleController: _peopleController,
                      feeController: _feeController,
                      bloc: _bloc,
                    ),
                    const SizedBox(height: 10),
                    _QuickFeeChipsRow(
                      currentFee: table.serviceFeePercent,
                      onSelectFee: (fee) => _bloc.add(
                        UpdateServiceFeePercentEvent(serviceFeePercent: fee),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TableSummaryCardWidget(table: table),
                    const SizedBox(height: 16),
                    AppGhostButton(
                      label: context.translate('reset_table'),
                      icon: Icons.restart_alt_rounded,
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        _bloc.add(const ResetTableCounterEvent());
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TableInputsRow extends StatelessWidget {
  final TableCounterEntity table;
  final TextEditingController peopleController;
  final TextEditingController feeController;
  final TableCounterBloc bloc;

  const _TableInputsRow({
    required this.table,
    required this.peopleController,
    required this.feeController,
    required this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _LabeledInputColumn(
            label: context.translate('unit_price_label'),
            child: AppCurrencyTextField(
              value: table.unitPrice,
              currencyPrefix: context.translate('currency_symbol'),
              hintText: context.translate('price_hint'),
              onChanged: (price) => bloc.add(UpdateUnitPriceEvent(unitPrice: price)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _LabeledInputColumn(
            label: context.translate('people_to_split_label'),
            child: TextField(
              controller: peopleController,
              keyboardType: TextInputType.number,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              style: AppStyles.semiBold14().copyWith(color: textColors?.general),
              onChanged: (raw) {
                final parsed = int.tryParse(raw);
                if (parsed != null && parsed >= 1) {
                  bloc.add(UpdatePeopleCountEvent(peopleCount: parsed));
                }
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _LabeledInputColumn(
            label: context.translate('service_fee_label'),
            child: TextField(
              controller: feeController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(5),
              ],
              style: AppStyles.semiBold14().copyWith(color: textColors?.general),
              decoration: InputDecoration(
                suffixText: '%',
                suffixStyle: AppStyles.regular12().copyWith(color: textColors?.secondary),
              ),
              onChanged: (raw) {
                final normalized = raw.replaceAll(',', '.');
                final parsed = double.tryParse(normalized) ?? 0.0;
                bloc.add(UpdateServiceFeePercentEvent(serviceFeePercent: parsed));
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _LabeledInputColumn extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledInputColumn({
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppStyles.medium12().copyWith(color: textColors?.secondary),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _QuickFeeChipsRow extends StatelessWidget {
  final double currentFee;
  final ValueChanged<double> onSelectFee;

  const _QuickFeeChipsRow({
    required this.currentFee,
    required this.onSelectFee,
  });

  @override
  Widget build(BuildContext context) {
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final textColors = Theme.of(context).extension<TextColors>();
    const options = [0.0, 10.0];

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: options.map((fee) {
        final selected = (currentFee - fee).abs() < 0.01;
        return Padding(
          padding: const EdgeInsets.only(left: 8),
          child: ChoiceChip(
            label: Text('${fee.toInt()}%'),
            selected: selected,
            selectedColor: AppColors.primary.withValues(alpha: 0.22),
            backgroundColor: bgColors?.surface,
            labelStyle: AppStyles.semiBold12().copyWith(
              color: selected ? AppColors.primary : textColors?.secondary,
            ),
            side: BorderSide(
              color: selected ? AppColors.primary : (bgColors?.onSurface ?? Theme.of(context).dividerColor),
            ),
            onSelected: (_) => onSelectFee(fee),
          ),
        );
      }).toList(),
    );
  }
}

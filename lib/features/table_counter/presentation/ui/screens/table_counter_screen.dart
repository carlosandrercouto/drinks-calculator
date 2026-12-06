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

/// Tela Rachar Conta (Aba 2 da BottomNavigationBar).
class TableCounterScreen extends StatefulWidget {
  const TableCounterScreen({super.key});

  @override
  State<TableCounterScreen> createState() => _TableCounterScreenState();
}

class _TableCounterScreenState extends State<TableCounterScreen> {
  late TableCounterBloc _bloc;
  late final TextEditingController _feeController;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<TableCounterBloc>(context);
    _feeController = TextEditingController(text: '10');
    if (_bloc.state is TableCounterInitialState) {
      _bloc.add(const InitializeTableCounterEvent());
    }
  }

  @override
  void dispose() {
    _feeController.dispose();
    super.dispose();
  }

  TableCounterEntity? _extractEntity(TableCounterState state) {
    if (state is TableCounterLoadedState) return state.table;
    if (state is TableCounterResetSuccessState) return state.table;
    if (state is TableCounterErrorState) return state.table;
    return null;
  }

  void _syncFeeController(TableCounterEntity table) {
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
              _syncFeeController(table);

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  children: [
                    PeopleCounterCardWidget(
                      peopleCount: table.peopleCount,
                      onIncrement: () => _bloc.add(const IncrementPeopleCountEvent()),
                      onDecrement: () => _bloc.add(const DecrementPeopleCountEvent()),
                    ),
                    const SizedBox(height: 16),
                    _BillInputsSection(
                      table: table,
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
                    const SizedBox(height: 16),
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

class _BillInputsSection extends StatelessWidget {
  final TableCounterEntity table;
  final TextEditingController feeController;
  final TableCounterBloc bloc;

  const _BillInputsSection({
    required this.table,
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
          flex: 3,
          child: _LabeledInputColumn(
            label: context.translate('bill_total_label'),
            child: AppCurrencyTextField(
              value: table.billTotal,
              currencyPrefix: context.translate('currency_symbol'),
              hintText: context.translate('price_hint'),
              textInputAction: TextInputAction.next,
              onChanged: (bill) => bloc.add(UpdateBillTotalEvent(billTotal: bill)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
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
    const options = [0.0, 10.0, 12.0, 15.0];

    return Align(
      alignment: Alignment.centerRight,
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: options.map((fee) {
          final selected = (currentFee - fee).abs() < 0.01;
          return ChoiceChip(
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
          );
        }).toList(),
      ),
    );
  }
}

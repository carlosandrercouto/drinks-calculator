import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/table_counter_datasource.dart';
import '../../domain/entities/table_counter_entity.dart';
import '../../domain/repositories/table_counter_repository.dart';
import '../../domain/usecases/usecases_export.dart';

part 'table_counter_event.dart';
part 'table_counter_state.dart';

/// BLoC que controla o Contador de Mesa & Racha Conta com persistência automática.
class TableCounterBloc extends Bloc<TableCounterEvent, TableCounterState> {
  final TableCounterRepository _repository;
  TableCounterEntity _current = const TableCounterEntity();

  TableCounterBloc({TableCounterRepository? repository})
    : _repository = repository ?? TableCounterDatasource(),
      super(TableCounterInitialState()) {
    on<InitializeTableCounterEvent>(_onInitialize);
    on<IncrementDrinkCountEvent>(_onIncrement);
    on<DecrementDrinkCountEvent>(_onDecrement);
    on<UpdateUnitPriceEvent>(_onUpdateUnitPrice);
    on<UpdatePeopleCountEvent>(_onUpdatePeopleCount);
    on<UpdateServiceFeePercentEvent>(_onUpdateServiceFee);
    on<ResetTableCounterEvent>(_onReset);
  }

  Future<void> _onInitialize(
    InitializeTableCounterEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    emit(TableCounterLoadingState());

    final loadUseCase = LoadTableCounterUseCase(repository: _repository);
    final result = await loadUseCase(NoParams());

    result.fold(
      (_) {
        _current = const TableCounterEntity();
        emit(TableCounterErrorState(table: _current));
      },
      (entity) {
        _current = entity;
        emit(TableCounterLoadedState(table: _current));
      },
    );
  }

  Future<void> _onIncrement(
    IncrementDrinkCountEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    await _persistAndEmit(
      next: _current.copyWith(count: _current.count + 1),
      emit: emit,
    );
  }

  Future<void> _onDecrement(
    DecrementDrinkCountEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    if (_current.count <= 0) return;
    await _persistAndEmit(
      next: _current.copyWith(count: _current.count - 1),
      emit: emit,
    );
  }

  Future<void> _onUpdateUnitPrice(
    UpdateUnitPriceEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    final safePrice = event.unitPrice < 0 ? 0.0 : event.unitPrice;
    await _persistAndEmit(
      next: _current.copyWith(unitPrice: safePrice),
      emit: emit,
    );
  }

  Future<void> _onUpdatePeopleCount(
    UpdatePeopleCountEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    final safePeople = event.peopleCount < 1 ? 1 : event.peopleCount;
    await _persistAndEmit(
      next: _current.copyWith(peopleCount: safePeople),
      emit: emit,
    );
  }

  Future<void> _onUpdateServiceFee(
    UpdateServiceFeePercentEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    final safeFee = event.serviceFeePercent < 0 ? 0.0 : event.serviceFeePercent;
    await _persistAndEmit(
      next: _current.copyWith(serviceFeePercent: safeFee),
      emit: emit,
    );
  }

  Future<void> _onReset(
    ResetTableCounterEvent event,
    Emitter<TableCounterState> emit,
  ) async {
    final resetUseCase = ResetTableCounterUseCase(repository: _repository);
    final result = await resetUseCase(NoParams());

    result.fold(
      (_) {
        _current = const TableCounterEntity();
        emit(TableCounterErrorState(table: _current));
      },
      (entity) {
        _current = entity;
        emit(TableCounterResetSuccessState(table: _current));
        emit(TableCounterLoadedState(table: _current));
      },
    );
  }

  Future<void> _persistAndEmit({
    required TableCounterEntity next,
    required Emitter<TableCounterState> emit,
  }) async {
    _current = next;
    emit(TableCounterLoadedState(table: _current));

    final saveUseCase = SaveTableCounterUseCase(repository: _repository);
    await saveUseCase(SaveTableCounterParams(entity: _current));
  }
}

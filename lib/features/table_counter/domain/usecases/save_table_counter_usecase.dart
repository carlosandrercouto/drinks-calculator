import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/table_counter_entity.dart';
import '../repositories/table_counter_repository.dart';

/// Parâmetros para persistir o estado do Contador de Mesa.
class SaveTableCounterParams extends Equatable {
  final TableCounterEntity entity;

  const SaveTableCounterParams({required this.entity});

  @override
  List<Object?> get props => [entity];
}

/// Persiste o estado corrente do Contador de Mesa.
class SaveTableCounterUseCase extends UseCase<TableCounterEntity, SaveTableCounterParams> {
  final TableCounterRepository _repository;

  SaveTableCounterUseCase({required TableCounterRepository repository}) : _repository = repository;

  @override
  Future<Either<Failure?, TableCounterEntity>> call(SaveTableCounterParams params) async {
    return await _repository.saveTableCounter(entity: params.entity);
  }
}

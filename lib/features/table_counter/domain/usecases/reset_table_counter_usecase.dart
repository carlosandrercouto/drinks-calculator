import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/table_counter_entity.dart';
import '../repositories/table_counter_repository.dart';

/// Reseta a mesa para o estado padrão (`count: 0`, `peopleCount: 1`, `serviceFeePercent: 10.0`).
class ResetTableCounterUseCase extends UseCase<TableCounterEntity, NoParams> {
  final TableCounterRepository _repository;

  ResetTableCounterUseCase({required TableCounterRepository repository}) : _repository = repository;

  @override
  Future<Either<Failure?, TableCounterEntity>> call(NoParams params) async {
    return await _repository.resetTableCounter();
  }
}

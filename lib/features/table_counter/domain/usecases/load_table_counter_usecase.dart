import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/table_counter_entity.dart';
import '../repositories/table_counter_repository.dart';

/// Carrega o estado salvo do Contador de Mesa.
class LoadTableCounterUseCase extends UseCase<TableCounterEntity, NoParams> {
  final TableCounterRepository _repository;

  LoadTableCounterUseCase({required TableCounterRepository repository}) : _repository = repository;

  @override
  Future<Either<Failure?, TableCounterEntity>> call(NoParams params) async {
    return await _repository.loadTableCounter();
  }
}

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/table_counter_entity.dart';

/// Repositório responsável pela leitura e persistência local do Contador de Mesa.
abstract class TableCounterRepository {
  /// Recupera o estado persistido da mesa ou o estado inicial padrão (`10%` serviço).
  Future<Either<Failure?, TableCounterEntity>> loadTableCounter();

  /// Salva o estado atualizado da mesa localmente.
  Future<Either<Failure?, TableCounterEntity>> saveTableCounter({
    required TableCounterEntity entity,
  });

  /// Reseta o contador de mesa para os valores iniciais padrão.
  Future<Either<Failure?, TableCounterEntity>> resetTableCounter();
}

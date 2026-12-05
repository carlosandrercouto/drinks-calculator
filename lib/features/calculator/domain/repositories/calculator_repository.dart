import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/entities_export.dart';

/// Contrato do repositório para obtenção do catálogo SDUI da calculadora.
abstract class CalculatorRepository {
  /// Obtém a lista ordenada de categorias SDUI disponíveis.
  ///
  /// Retorna [Right] com a lista de [BeverageCategoryIndexEntity] ou [Left] com [Failure].
  Future<Either<Failure?, List<BeverageCategoryIndexEntity>>> getCategoriesIndex({
    bool forceRefresh = false,
  });

  /// Obtém de forma independente o catálogo SDUI de uma única categoria ([categoryId]).
  ///
  /// Respeita o cache local de 24 horas e usa o cache salvo como fallback em falhas de rede.
  Future<Either<Failure?, BeverageCategoryCatalogEntity>> getCategoryCatalog({
    required String categoryId,
    bool forceRefresh = false,
  });
}

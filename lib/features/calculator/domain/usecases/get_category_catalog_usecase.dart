import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/beverage_category_catalog_entity.dart';
import '../repositories/calculator_repository.dart';

/// Parâmetros para carregar o catálogo independente de uma categoria.
class GetCategoryCatalogParams extends Equatable {
  /// Identificador da categoria (`beer`, `soda`, `energy_drink`, `juice`).
  final String categoryId;

  /// Whether deve forçar atualização na API mesmo com cache dentro do TTL.
  final bool forceRefresh;

  const GetCategoryCatalogParams({
    required this.categoryId,
    this.forceRefresh = false,
  });

  @override
  List<Object?> get props => [categoryId, forceRefresh];
}

/// Caso de uso que carrega de forma isolada o catálogo SDUI de uma categoria.
class GetCategoryCatalogUseCase extends UseCase<BeverageCategoryCatalogEntity, GetCategoryCatalogParams> {
  final CalculatorRepository _repository;

  GetCategoryCatalogUseCase({required CalculatorRepository repository}) : _repository = repository;

  @override
  Future<Either<Failure?, BeverageCategoryCatalogEntity>> call(
    GetCategoryCatalogParams params,
  ) async {
    return await _repository.getCategoryCatalog(
      categoryId: params.categoryId,
      forceRefresh: params.forceRefresh,
    );
  }
}

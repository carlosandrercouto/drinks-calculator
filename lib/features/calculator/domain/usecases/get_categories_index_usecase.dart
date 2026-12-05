import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/beverage_category_index_entity.dart';
import '../repositories/calculator_repository.dart';

/// Parâmetros para busca do índice de categorias SDUI.
class GetCategoriesIndexParams extends Equatable {
  /// Whether deve ignorar o TTL de 24h e forçar nova requisição HTTP.
  final bool forceRefresh;

  const GetCategoriesIndexParams({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Caso de uso que recupera o índice ordenado de categorias SDUI.
class GetCategoriesIndexUseCase extends UseCase<List<BeverageCategoryIndexEntity>, GetCategoriesIndexParams> {
  final CalculatorRepository _repository;

  GetCategoriesIndexUseCase({required CalculatorRepository repository}) : _repository = repository;

  @override
  Future<Either<Failure?, List<BeverageCategoryIndexEntity>>> call(
    GetCategoriesIndexParams params,
  ) async {
    return await _repository.getCategoriesIndex(
      forceRefresh: params.forceRefresh,
    );
  }
}

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/comparison_result_item_entity.dart';
import '../entities/package_input_entity.dart';

/// Parâmetros para o cálculo de ranking de custo-benefício.
class CalculateBestValueParams extends Equatable {
  /// Entradas da categoria atual preenchidas pelo usuário.
  final List<PackageInputEntity> inputs;

  const CalculateBestValueParams({required this.inputs});

  @override
  List<Object?> get props => [inputs];
}

/// Calcula e ordena as bebidas da opção mais barata (`R$/ml`) para a mais cara.
class CalculateBestValueUseCase extends UseCase<List<ComparisonResultItemEntity>, CalculateBestValueParams> {
  @override
  Future<Either<Failure?, List<ComparisonResultItemEntity>>> call(
    CalculateBestValueParams params,
  ) async {
    final validInputs = params.inputs.where((item) => item.isValidForCalculation).toList();

    if (validInputs.isEmpty) {
      return const Right([]);
    }

    final rawComputed = validInputs.map((item) {
      final totalVolumeMl = item.volumeMl * item.multiplier;
      final pricePerMl = item.price / totalVolumeMl;
      final pricePerLiter = pricePerMl * 1000.0;
      return (
        input: item,
        totalVolumeMl: totalVolumeMl,
        pricePerMl: pricePerMl,
        pricePerLiter: pricePerLiter,
      );
    }).toList();

    rawComputed.sort((a, b) {
      final diff = a.pricePerMl.compareTo(b.pricePerMl);
      if (diff != 0) return diff;
      return b.totalVolumeMl.compareTo(a.totalVolumeMl);
    });

    final bestPricePerMl = rawComputed.first.pricePerMl;

    final ranked = <ComparisonResultItemEntity>[];
    for (var i = 0; i < rawComputed.length; i++) {
      final current = rawComputed[i];
      final percentageMore = i == 0 || bestPricePerMl <= 0
          ? 0.0
          : ((current.pricePerMl - bestPricePerMl) / bestPricePerMl) * 100.0;

      ranked.add(
        ComparisonResultItemEntity(
          id: current.input.id,
          nameKey: current.input.nameKey,
          iconKey: current.input.iconKey,
          volumeMl: current.input.volumeMl,
          multiplier: current.input.multiplier,
          totalPrice: current.input.price,
          totalVolumeMl: current.totalVolumeMl,
          pricePerMl: current.pricePerMl,
          pricePerLiter: current.pricePerLiter,
          percentageMore: percentageMore,
          isCheapest: i == 0,
          rankPosition: i + 1,
          isCustom: current.input.isCustom,
        ),
      );
    }

    return Right(ranked);
  }
}

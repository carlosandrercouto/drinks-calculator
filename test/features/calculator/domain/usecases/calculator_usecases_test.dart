import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/core/errors/timeout_failure.dart';
import 'package:drinks_calculator/features/calculator/domain/entities/entities_export.dart';
import 'package:drinks_calculator/features/calculator/domain/repositories/calculator_repository.dart';
import 'package:drinks_calculator/features/calculator/domain/usecases/usecases_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

class MockCalculatorRepository extends Mock implements CalculatorRepository {}

void main() {
  late MockCalculatorRepository repositoryMock;
  late GetCategoriesIndexUseCase getIndexUseCase;
  late GetCategoryCatalogUseCase getCatalogUseCase;
  late CalculateBestValueUseCase calculateBestValueUseCase;

  setUp(() {
    repositoryMock = MockCalculatorRepository();
    getIndexUseCase = GetCategoriesIndexUseCase(repository: repositoryMock);
    getCatalogUseCase = GetCategoryCatalogUseCase(repository: repositoryMock);
    calculateBestValueUseCase = CalculateBestValueUseCase();
  });

  tearDown(() {
    reset(repositoryMock);
  });

  group('GetCategoriesIndexUseCase', () {
    const validIndex = [
      BeverageCategoryIndexEntity(
        categoryId: 'beer',
        titleKey: 'category_beer',
        endpoint: '/v1/beverages/categories/beer',
        order: 1,
      ),
    ];

    test('deve retornar sucesso (Right) ao obter índice de categorias', () async {
      when(
        () => repositoryMock.getCategoriesIndex(forceRefresh: false),
      ).thenAnswer((_) async => const Right(validIndex));

      final result = await getIndexUseCase(const GetCategoriesIndexParams());

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Esperava Right'),
        (data) => expect(data, validIndex),
      );
      verify(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).called(1);
      verifyNoMoreInteractions(repositoryMock);
    });

    test('deve retornar erro (Left) quando repositório falhar', () async {
      when(() => repositoryMock.getCategoriesIndex(forceRefresh: true)).thenAnswer((_) async => Left(TimeoutFailure()));

      final result = await getIndexUseCase(
        const GetCategoriesIndexParams(forceRefresh: true),
      );

      expect(result.isLeft(), isTrue);
      verify(() => repositoryMock.getCategoriesIndex(forceRefresh: true)).called(1);
      verifyNoMoreInteractions(repositoryMock);
    });

    test('deve validar igualdade de GetCategoriesIndexParams', () {
      HelpersTestUtils.testObjectEquality<GetCategoriesIndexParams>(
        baseObject: const GetCategoriesIndexParams(forceRefresh: false),
        equalObject: const GetCategoriesIndexParams(forceRefresh: false),
        differentObject: const GetCategoriesIndexParams(forceRefresh: true),
      );
    });
  });

  group('GetCategoryCatalogUseCase', () {
    const validCatalog = BeverageCategoryCatalogEntity(
      categoryId: 'beer',
      titleKey: 'category_beer',
      order: 1,
      allowCustomPackages: true,
      defaultCustomSlots: 1,
      packages: [
        BeveragePackageEntity(
          id: 'beer_litrao_1000',
          nameKey: 'pkg_beer_litrao',
          volumeMl: 1000,
          iconKey: 'beer_litrao',
        ),
      ],
    );

    test('deve retornar sucesso (Right) para a categoria solicitada', () async {
      when(
        () => repositoryMock.getCategoryCatalog(
          categoryId: 'beer',
          forceRefresh: false,
        ),
      ).thenAnswer((_) async => const Right(validCatalog));

      final result = await getCatalogUseCase(
        const GetCategoryCatalogParams(categoryId: 'beer'),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Esperava Right'),
        (catalog) => expect(catalog.categoryId, 'beer'),
      );
      verify(
        () => repositoryMock.getCategoryCatalog(
          categoryId: 'beer',
          forceRefresh: false,
        ),
      ).called(1);
      verifyNoMoreInteractions(repositoryMock);
    });

    test('deve retornar falha (Left) quando repositório retornar erro', () async {
      when(
        () => repositoryMock.getCategoryCatalog(
          categoryId: 'soda',
          forceRefresh: true,
        ),
      ).thenAnswer((_) async => const Left(null));

      final result = await getCatalogUseCase(
        const GetCategoryCatalogParams(categoryId: 'soda', forceRefresh: true),
      );

      expect(result.isLeft(), isTrue);
      verify(
        () => repositoryMock.getCategoryCatalog(
          categoryId: 'soda',
          forceRefresh: true,
        ),
      ).called(1);
      verifyNoMoreInteractions(repositoryMock);
    });

    test('deve validar igualdade de GetCategoryCatalogParams', () {
      HelpersTestUtils.testObjectEquality<GetCategoryCatalogParams>(
        baseObject: const GetCategoryCatalogParams(categoryId: 'beer'),
        equalObject: const GetCategoryCatalogParams(categoryId: 'beer'),
        differentObject: const GetCategoryCatalogParams(
          categoryId: 'juice',
          forceRefresh: true,
        ),
      );
    });
  });

  group('CalculateBestValueUseCase', () {
    test('deve ordenar corretamente por menor R\$/ml, calcular fardos e ignorar vazios', () async {
      const inputs = [
        PackageInputEntity(
          id: 'garrafa_600',
          nameKey: 'pkg_beer_garrafa',
          iconKey: 'beer_garrafa',
          volumeMl: 600,
          price: 5.44, // R$ 9,066/L -> +13,33% sobre R$ 8,00/L
          multiplier: 1,
        ),
        PackageInputEntity(
          id: 'fardo_lata_350',
          nameKey: 'pkg_beer_lata',
          iconKey: 'beer_lata',
          volumeMl: 350,
          price: 33.60, // 12 * 350 = 4200 ml -> R$ 0,008/ml (R$ 8,00/L)
          multiplier: 12,
        ),
        PackageInputEntity(
          id: 'vazio',
          nameKey: 'pkg_beer_shot',
          iconKey: 'beer_latinha',
          volumeMl: 250,
          price: 0.0,
          multiplier: 1,
        ),
        PackageInputEntity(
          id: 'custom_sem_volume',
          nameKey: 'custom_package_title',
          iconKey: 'custom_livre',
          volumeMl: 0,
          price: 10.0,
          multiplier: 1,
          isCustom: true,
        ),
      ];

      final result = await calculateBestValueUseCase(
        const CalculateBestValueParams(inputs: inputs),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Esperava Right'),
        (ranking) {
          expect(ranking.length, 2);

          final winner = ranking[0];
          expect(winner.id, 'fardo_lata_350');
          expect(winner.isCheapest, isTrue);
          expect(winner.rankPosition, 1);
          expect(winner.totalVolumeMl, 4200);
          expect(winner.pricePerMl, closeTo(0.008, 0.00001));
          expect(winner.pricePerLiter, closeTo(8.0, 0.01));
          expect(winner.percentageMore, 0.0);

          final second = ranking[1];
          expect(second.id, 'garrafa_600');
          expect(second.isCheapest, isFalse);
          expect(second.rankPosition, 2);
          expect(second.percentageMore, closeTo(13.33, 0.05));
        },
      );
    });

    test('deve desempatar pelo maior volume total quando R\$/ml for idêntico e retornar vazio sem válidos', () async {
      const tieInputs = [
        PackageInputEntity(
          id: 'small',
          nameKey: 'pkg_beer_lata',
          iconKey: 'beer_lata',
          volumeMl: 500,
          price: 5.0,
        ),
        PackageInputEntity(
          id: 'large',
          nameKey: 'pkg_beer_litrao',
          iconKey: 'beer_litrao',
          volumeMl: 1000,
          price: 10.0,
        ),
      ];

      final tieResult = await calculateBestValueUseCase(
        const CalculateBestValueParams(inputs: tieInputs),
      );
      tieResult.fold(
        (_) => fail('Esperava Right'),
        (ranking) {
          expect(ranking.first.id, 'large');
          expect(ranking[1].percentageMore, 0.0);
        },
      );

      final emptyResult = await calculateBestValueUseCase(
        const CalculateBestValueParams(inputs: []),
      );
      emptyResult.fold(
        (_) => fail('Esperava Right'),
        (ranking) => expect(ranking, isEmpty),
      );

      HelpersTestUtils.testObjectEquality<CalculateBestValueParams>(
        baseObject: const CalculateBestValueParams(inputs: tieInputs),
        equalObject: const CalculateBestValueParams(inputs: tieInputs),
        differentObject: const CalculateBestValueParams(inputs: []),
      );
    });
  });
}

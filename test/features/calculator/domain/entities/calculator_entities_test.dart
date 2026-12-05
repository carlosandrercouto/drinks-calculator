import 'package:drinks_calculator/features/calculator/domain/entities/entities_export.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  late BeverageCategoryIndexEntity indexEntity;
  late BeveragePackageEntity packageEntity;
  late BeverageCategoryCatalogEntity catalogEntity;
  late PackageInputEntity inputEntity;
  late ComparisonResultItemEntity resultEntity;

  setUpAll(() {
    indexEntity = const BeverageCategoryIndexEntity(
      categoryId: 'beer',
      titleKey: 'category_beer',
      endpoint: '/v1/beverages/categories/beer',
      order: 1,
    );

    packageEntity = const BeveragePackageEntity(
      id: 'beer_litrao_1000',
      nameKey: 'pkg_beer_litrao',
      volumeMl: 1000,
      iconKey: 'beer_litrao',
      defaultMultiplier: 1,
      order: 1,
    );

    catalogEntity = BeverageCategoryCatalogEntity(
      categoryId: 'beer',
      titleKey: 'category_beer',
      order: 1,
      allowCustomPackages: true,
      defaultCustomSlots: 1,
      packages: [packageEntity],
    );

    inputEntity = const PackageInputEntity(
      id: 'beer_litrao_1000',
      nameKey: 'pkg_beer_litrao',
      iconKey: 'beer_litrao',
      volumeMl: 1000,
      price: 8.0,
      multiplier: 1,
    );

    resultEntity = const ComparisonResultItemEntity(
      id: 'beer_litrao_1000',
      nameKey: 'pkg_beer_litrao',
      iconKey: 'beer_litrao',
      volumeMl: 1000,
      multiplier: 1,
      totalPrice: 8.0,
      totalVolumeMl: 1000,
      pricePerMl: 0.008,
      pricePerLiter: 8.0,
      percentageMore: 0.0,
      isCheapest: true,
      rankPosition: 1,
      isCustom: false,
    );
  });

  group('Calculator Entities — Check type & Equatable', () {
    test('Check type em todas as entidades do módulo calculator', () {
      expect(indexEntity, allOf([isA<BeverageCategoryIndexEntity>()]));
      expect(indexEntity.categoryId, isA<String>());
      expect(indexEntity.order, isA<int>());
      expect(indexEntity.props, isA<List>());

      expect(packageEntity, allOf([isA<BeveragePackageEntity>()]));
      expect(packageEntity.volumeMl, isA<int>());
      expect(packageEntity.props, isA<List>());

      expect(catalogEntity, allOf([isA<BeverageCategoryCatalogEntity>()]));
      expect(catalogEntity.packages, isA<List<BeveragePackageEntity>>());
      expect(catalogEntity.props, isA<List>());

      expect(inputEntity, allOf([isA<PackageInputEntity>()]));
      expect(inputEntity.isValidForCalculation, isTrue);
      expect(inputEntity.copyWith(price: 0.0).isValidForCalculation, isFalse);
      expect(inputEntity.props, isA<List>());

      expect(resultEntity, allOf([isA<ComparisonResultItemEntity>()]));
      expect(resultEntity.isCheapest, isTrue);
      expect(resultEntity.props, isA<List>());
    });

    test('deve validar igualdade de valor nas entidades via Equatable', () {
      HelpersTestUtils.testObjectEquality<BeverageCategoryIndexEntity>(
        baseObject: indexEntity,
        equalObject: const BeverageCategoryIndexEntity(
          categoryId: 'beer',
          titleKey: 'category_beer',
          endpoint: '/v1/beverages/categories/beer',
          order: 1,
        ),
        differentObject: const BeverageCategoryIndexEntity(
          categoryId: 'soda',
          titleKey: 'category_soda',
          endpoint: '/v1/beverages/categories/soda',
          order: 2,
        ),
      );

      HelpersTestUtils.testObjectEquality<PackageInputEntity>(
        baseObject: inputEntity,
        equalObject: inputEntity.copyWith(),
        differentObject: inputEntity.copyWith(price: 9.5, multiplier: 6),
      );

      HelpersTestUtils.testObjectEquality<ComparisonResultItemEntity>(
        baseObject: resultEntity,
        equalObject: const ComparisonResultItemEntity(
          id: 'beer_litrao_1000',
          nameKey: 'pkg_beer_litrao',
          iconKey: 'beer_litrao',
          volumeMl: 1000,
          multiplier: 1,
          totalPrice: 8.0,
          totalVolumeMl: 1000,
          pricePerMl: 0.008,
          pricePerLiter: 8.0,
          percentageMore: 0.0,
          isCheapest: true,
          rankPosition: 1,
          isCustom: false,
        ),
        differentObject: const ComparisonResultItemEntity(
          id: 'beer_garrafa_600',
          nameKey: 'pkg_beer_garrafa',
          iconKey: 'beer_garrafa',
          volumeMl: 600,
          multiplier: 1,
          totalPrice: 6.0,
          totalVolumeMl: 600,
          pricePerMl: 0.01,
          pricePerLiter: 10.0,
          percentageMore: 25.0,
          isCheapest: false,
          rankPosition: 2,
          isCustom: false,
        ),
      );
    });
  });
}

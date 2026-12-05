import 'package:drinks_calculator/features/calculator/data/models/models_export.dart';
import 'package:drinks_calculator/features/calculator/domain/entities/entities_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const Map<String, dynamic> validIndexMap = {
    'categoryId': 'beer',
    'titleKey': 'category_beer',
    'endpoint': '/v1/beverages/categories/beer',
    'order': 1,
  };

  const Map<String, dynamic> validCatalogMap = {
    'categoryId': 'beer',
    'titleKey': 'category_beer',
    'order': 1,
    'allowCustomPackages': true,
    'defaultCustomSlots': 1,
    'packages': [
      {
        'id': 'beer_garrafa_600',
        'nameKey': 'pkg_beer_garrafa',
        'volumeMl': 600,
        'iconKey': 'beer_garrafa',
        'defaultMultiplier': 1,
        'order': 2,
      },
      {
        'id': 'beer_litrao_1000',
        'nameKey': 'pkg_beer_litrao',
        'volumeMl': 1000,
        'iconKey': 'beer_litrao',
        'defaultMultiplier': 1,
        'order': 1,
      },
    ],
  };

  group('Calculator Models — fromMap & toMap', () {
    test('Check type and if not null para Index, Package e Catalog Models', () {
      final indexModel = BeverageCategoryIndexModel.fromMap(map: validIndexMap);
      final catalogModel = BeverageCategoryCatalogModel.fromMap(map: validCatalogMap);

      expect(indexModel, isA<BeverageCategoryIndexEntity>());
      expect(indexModel.props, isNotEmpty);

      expect(catalogModel, isA<BeverageCategoryCatalogEntity>());
      expect(catalogModel.packages.first, isA<BeveragePackageEntity>());
      expect(catalogModel.props, isNotEmpty);
    });

    test('Check returned data, ordenação por order e toMap', () {
      final indexModel = BeverageCategoryIndexModel.fromMap(map: validIndexMap);
      expect(indexModel.toMap(), validIndexMap);

      final catalogModel = BeverageCategoryCatalogModel.fromMap(map: validCatalogMap);
      expect(catalogModel.categoryId, 'beer');
      expect(catalogModel.packages.length, 2);
      expect(catalogModel.packages.first.id, 'beer_litrao_1000');
      expect(catalogModel.packages.last.id, 'beer_garrafa_600');

      final roundTrip = BeverageCategoryCatalogModel.fromMap(map: catalogModel.toMap());
      expect(roundTrip, catalogModel);
    });
  });
}

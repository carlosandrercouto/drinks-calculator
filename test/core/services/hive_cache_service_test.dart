import 'dart:io';

import 'package:drinks_calculator/core/services/hive_cache_service/hive_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;
  late HiveCacheService hiveCacheService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_cache_test_');
    hiveCacheService = HiveCacheService();
    await hiveCacheService.init(storagePath: tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('HiveCacheService & HiveCacheServiceKeys', () {
    test('deve gravar, ler, remover e limpar valores JSON com chaves tipadas e sufixo', () async {
      expect(hiveCacheService.getValue(key: HiveCacheServiceKeys.sduiBeerCatalog), isNull);

      await hiveCacheService.saveValue(
        key: HiveCacheServiceKeys.sduiBeerCatalog,
        value: '{"categoryId":"beer"}',
      );
      expect(
        hiveCacheService.getValue(key: HiveCacheServiceKeys.sduiBeerCatalog),
        '{"categoryId":"beer"}',
      );

      await hiveCacheService.saveValue(
        key: HiveCacheServiceKeys.sduiCategoryCatalog,
        suffix: 'wine',
        value: '{"categoryId":"wine"}',
      );
      expect(
        hiveCacheService.getValue(
          key: HiveCacheServiceKeys.sduiCategoryCatalog,
          suffix: 'wine',
        ),
        '{"categoryId":"wine"}',
      );

      await hiveCacheService.deleteValue(key: HiveCacheServiceKeys.sduiBeerCatalog);
      expect(hiveCacheService.getValue(key: HiveCacheServiceKeys.sduiBeerCatalog), isNull);

      await hiveCacheService.clear();
      expect(
        hiveCacheService.getValue(
          key: HiveCacheServiceKeys.sduiCategoryCatalog,
          suffix: 'wine',
        ),
        isNull,
      );
    });

    test('fromCategoryId deve resolver as 4 categorias e retornar null para desconhecida', () {
      expect(HiveCacheServiceKeys.fromCategoryId('beer'), HiveCacheServiceKeys.sduiBeerCatalog);
      expect(HiveCacheServiceKeys.fromCategoryId('soda'), HiveCacheServiceKeys.sduiSodaCatalog);
      expect(
        HiveCacheServiceKeys.fromCategoryId('energy_drink'),
        HiveCacheServiceKeys.sduiEnergyDrinkCatalog,
      );
      expect(HiveCacheServiceKeys.fromCategoryId('juice'), HiveCacheServiceKeys.sduiJuiceCatalog);
      expect(HiveCacheServiceKeys.fromCategoryId('custom'), isNull);
    });
  });
}

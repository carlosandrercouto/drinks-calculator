part of 'hive_cache_service.dart';

/// Define as chaves tipadas de cache para o [HiveCacheService].
enum HiveCacheServiceKeys {
  /// Índice ordenado das categorias SDUI.
  sduiCategoriesIndex('sdui_categories_index'),

  /// Catálogo SDUI da categoria Cerveja.
  sduiBeerCatalog('sdui_category_cache_beer'),

  /// Catálogo SDUI da categoria Refrigerante.
  sduiSodaCatalog('sdui_category_cache_soda'),

  /// Catálogo SDUI da categoria Energético.
  sduiEnergyDrinkCatalog('sdui_category_cache_energy_drink'),

  /// Catálogo SDUI da categoria Suco.
  sduiJuiceCatalog('sdui_category_cache_juice'),

  /// Prefixo genérico para categorias SDUI dinâmicas futuras.
  sduiCategoryCatalog('sdui_category_cache');

  /// Nome real da chave persistida na box Hive.
  final String keyName;

  const HiveCacheServiceKeys(this.keyName);

  /// Resolve a chave tipada correspondente ao [categoryId] informado.
  static HiveCacheServiceKeys? fromCategoryId(String categoryId) {
    switch (categoryId) {
      case 'beer':
        return HiveCacheServiceKeys.sduiBeerCatalog;
      case 'soda':
        return HiveCacheServiceKeys.sduiSodaCatalog;
      case 'energy_drink':
        return HiveCacheServiceKeys.sduiEnergyDrinkCatalog;
      case 'juice':
        return HiveCacheServiceKeys.sduiJuiceCatalog;
      default:
        return null;
    }
  }
}

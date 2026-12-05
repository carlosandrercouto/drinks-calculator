// ignore_for_file: camel_case_types

import '../../../core/enums/api_request_type_enum.dart';

/// Centralização de todos os endpoints da API da Calculadora de Bebidas.
///
/// Cada valor do enum carrega o [ApiRequestType] e a [url] do endpoint,
/// mantendo o método HTTP e a rota acoplados em um único ponto.
enum ApiEndpoints {
  // Feature Calculator : SDUI Catálogo de Bebidas
  // ===========================================================================

  /// Índice ordenado das categorias SDUI disponíveis.
  getBeverageCategories(ApiRequestType.GET, '/v1/beverages/categories'),

  /// Catálogo SDUI independente para Cerveja.
  getBeerCatalog(ApiRequestType.GET, '/v1/beverages/categories/beer'),

  /// Catálogo SDUI independente para Refrigerante.
  getSodaCatalog(ApiRequestType.GET, '/v1/beverages/categories/soda'),

  /// Catálogo SDUI independente para Energético.
  getEnergyDrinkCatalog(ApiRequestType.GET, '/v1/beverages/categories/energy_drink'),

  /// Catálogo SDUI independente para Suco.
  getJuiceCatalog(ApiRequestType.GET, '/v1/beverages/categories/juice');

  /// Tipo de requisição HTTP associada ao endpoint.
  final ApiRequestType requestType;

  /// Caminho relativo da rota na API.
  final String url;

  const ApiEndpoints(this.requestType, this.url);

  /// Resolve o [ApiEndpoints] correspondente ao identificador de categoria SDUI.
  static ApiEndpoints? fromCategoryId(String categoryId) {
    switch (categoryId) {
      case 'beer':
        return ApiEndpoints.getBeerCatalog;
      case 'soda':
        return ApiEndpoints.getSodaCatalog;
      case 'energy_drink':
        return ApiEndpoints.getEnergyDrinkCatalog;
      case 'juice':
        return ApiEndpoints.getJuiceCatalog;
      default:
        return null;
    }
  }
}

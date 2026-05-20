// ignore_for_file: camel_case_types

import '../../../core/enums/api_request_type_enum.dart';

/// Centralização de todos os endpoints da API do template.
///
/// Repositório de endereços e endpoints da API.
/// cada valor do enum carrega o [ApiRequestType] e a [url] do endpoint,
/// evitando que o método HTTP fique espalhado pelo código.
///
/// Exemplo de uso:
/// ```dart
/// final endpoint = ApiEndpoints.postLogin;
/// print(endpoint.requestType); // ApiRequestType.POST
/// print(endpoint.url);         // /auth/login
/// ```
enum ApiEndpoints {
  // Feature login : Login
  // ===================================================================================================================
  postLogin(ApiRequestType.POST, '/auth/login'),
  postResetPassword(ApiRequestType.POST, '/auth/reset-password'),

  // Feature home : Transações
  // ===================================================================================================================
  getTransactions(ApiRequestType.GET, '/home/transactions'),
  // Feature Clients : Mass Data
  // ===================================================================================================================
  getMassData(ApiRequestType.GET, '/mass-data');

  // Não altere os parâmetros
  final ApiRequestType requestType;
  final String url;

  const ApiEndpoints(this.requestType, this.url);
}

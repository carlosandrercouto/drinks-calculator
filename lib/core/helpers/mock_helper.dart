import 'dart:developer';

import '../enums/api_response_status_enum.dart';
import '../entities/api_response.dart';

/// Helper centralizado de respostas mockadas.
///
/// Simula o comportamento do [ApiService] retornando [ApiResponse]
/// baseado na [url] do endpoint acessado.
///
/// Cada entrada do mapa [_mocks] corresponde a uma URL definida
/// em [ApiEndpoints], mapeando para uma função que recebe o [body]
/// e retorna o resultado mockado.
///
/// Para adicionar um novo mock basta incluir uma entrada em [_mocks]
/// com a URL do endpoint como chave.
class MockHelper {
  static final MockHelper _instance = MockHelper();
  static MockHelper get instance => _instance;

  /// Simula a latência de rede.
  static const Duration _mockDelay = Duration(milliseconds: 800);

  /// Mapa de mocks indexado pela URL do endpoint.
  ///
  /// Chave: [ApiEndpoints.url]
  /// Valor: função que recebe o body da requisição e retorna o resultado
  final Map<String, _MockHandler> _mocks = {
    // ── Login ──────────────────────────────────────────────────────────────
    '/auth/login': _handleLogin,
    '/auth/reset-password': _handleResetPassword,

    // ── Home ───────────────────────────────────────────────────────────────
    '/home/transactions': _handleGetTransactions,

    // ── Clients ────────────────────────────────────────────────────────────
    '/mass-data': _handleGetMassData,
  };

  /// Verifica se a rota especificada possui um mock cadastrado.
  bool shouldMockRoute(String endpoint) => _mocks.containsKey(endpoint);

  /// Retorna a [ApiResponse] mockada para o [endpoint] informado.
  ///
  /// Se não houver mock cadastrado para o endpoint, retorna erro genérico.
  Future<ApiResponse> call({
    required String endpoint,
    Map<String, dynamic>? body,
  }) async {
    log('Mock called for endpoint: $endpoint', name: 'MockHelper');
    await Future.delayed(_mockDelay);

    final handler = _mocks[endpoint];

    if (handler == null) {
      log('Mock not found for endpoint: $endpoint', name: 'MockHelper');
      return ApiResponse(status: ApiResponseStatus.errorGeneric);
    }

    return handler(body ?? {});
  }

  // ── Handlers ───────────────────────────────────────────────────────────────

  static const List<Map<String, dynamic>> _users = [
    {
      'token': 'mock-token-abc123',
      'userId': 'user-001',
      'name': 'Usuário Teste',
      'email': 'user@test.com',
      'password': '123456',
    },
    {
      'token': 'mock-token-def456',
      'userId': 'user-002',
      'name': 'Admin Template',
      'email': 'admin@template.com',
      'password': 'admin123',
    },
  ];

  static ApiResponse _handleLogin(Map<String, dynamic> body) {
    final user = _users.cast<Map<String, dynamic>?>().firstWhere(
      (u) => u!['email'] == body['email'] && u['password'] == body['password'],
      orElse: () => null,
    );

    if (user == null) {
      return ApiResponse(
        status: ApiResponseStatus.success,
        result: {
          'token': '',
          'userId': '',
          'name': '',
          'email': body['email'] ?? '',
          'error': 'Usuário ou Senha Inválidos',
        },
      );
    }

    return ApiResponse(
      status: ApiResponseStatus.success,
      result: {
        'token': user['token'],
        'userId': user['userId'],
        'name': user['name'],
        'email': user['email'],
      },
    );
  }

  static ApiResponse _handleResetPassword(Map<String, dynamic> body) {
    return ApiResponse(
      status: ApiResponseStatus.success,
      result: {'message': 'E-mail de recuperação enviado com sucesso.'},
    );
  }

  static ApiResponse _handleGetTransactions(Map<String, dynamic> body) {
    return ApiResponse(
      status: ApiResponseStatus.success,
      result: {
        'balance': {
          'available': 4820.00,
          'incomes': 6200.00,
          'expenses': 1380.00,
        },
        'transactions': [
          {
            'id': 'txn-001',
            'name': 'Supermercado Extra',
            'amount': 347.80,
            'date': '2024-03-15T10:30:00Z',
          },
          {
            'id': 'txn-002',
            'name': 'Netflix',
            'amount': 55.90,
            'date': '2024-03-14T08:00:00Z',
          },
          {
            'id': 'txn-003',
            'name': 'Posto Shell',
            'amount': 210.00,
            'date': '2024-03-13T17:45:00Z',
          },
          {
            'id': 'txn-004',
            'name': 'Farmácia Pacheco',
            'amount': 89.50,
            'date': '2024-03-12T11:20:00Z',
          },
          {
            'id': 'txn-005',
            'name': 'iFood',
            'amount': 63.40,
            'date': '2024-03-11T20:15:00Z',
          },
          {
            'id': 'txn-006',
            'name': 'Spotify',
            'amount': 21.90,
            'date': '2024-03-10T08:00:00Z',
          },
          {
            'id': 'txn-007',
            'name': 'Amazon',
            'amount': 189.99,
            'date': '2024-03-09T14:32:00Z',
          },
        ],
      },
    );
  }

  static ApiResponse _handleGetMassData(Map<String, dynamic> body) {
    return ApiResponse(
      status: ApiResponseStatus.success,
      result: {
        'data': [
          {
            "_id": "mock-001",
            "index": 0,
            "guid": "mock-guid",
            "isActive": true,
            "balance": "\$1,000.00",
            "name": "Mock Client 1",
            "picture": "https://picsum.photos/200",
            "age": 30,
            "about": "Mock description",
            "registered": "Sat Mar 22 2014",
            "tags": ["mock", "tag"],
          },
          {
            "_id": "mock-002",
            "index": 1,
            "guid": "mock-guid-2",
            "isActive": false,
            "balance": "\$500.00",
            "name": "Mock Client 2",
            "picture": "",
            "age": 25,
            "about": "Mock description 2",
            "registered": "Sun Mar 23 2014",
            "tags": ["mock"],
          },
        ],
      },
    );
  }
}

/// Tipo da função handler de mock.
typedef _MockHandler = ApiResponse Function(Map<String, dynamic> body);

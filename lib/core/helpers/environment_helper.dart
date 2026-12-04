import 'dart:developer' as dev;

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Helper responsável pela leitura e disponibilização das variáveis de ambiente.
///
/// Arquivo de configuração: `.env` na raiz do projeto.
class EnvironmentHelper {
  final DotEnv _dotEnv;

  EnvironmentHelper({DotEnv? dotEnv}) : _dotEnv = dotEnv ?? dotenv;

  late String _apiBaseUrl;

  /// Inicializa o helper carregando o arquivo [envFile] (padrão: `.env`).
  Future<void> init({String? envFile, DotEnv? flutterDotEnv}) async {
    try {
      await _dotEnv.load(fileName: envFile ?? '.env');
      _apiBaseUrl = _getEnvData(fromKey: 'API_BASE_URL');
      dev.log('Successful', name: 'EnvironmentHelper: init');
    } catch (error, stackTrace) {
      dev.log('Error: ${error.toString()}', name: 'EnvironmentHelper: init');
      dev.log(stackTrace.toString(), name: 'EnvironmentHelper: init');
    }
  }

  /// URL base da API principal (Mockoon local ou backend Express/Firebase).
  String get apiBaseUrl => _apiBaseUrl;

  /// Whether o ambiente é de desenvolvimento (`localhost`, `10.0.2.2`, `127.0.0.1` ou `dev`).
  bool get isDevEnvironment =>
      _apiBaseUrl.contains('dev') ||
      _apiBaseUrl.contains('localhost') ||
      _apiBaseUrl.contains('10.0.2.2') ||
      _apiBaseUrl.contains('127.0.0.1');

  String _getEnvData({required String fromKey}) {
    String? result;

    try {
      result = _dotEnv.maybeGet(fromKey, fallback: null);

      if (result == null) {
        throw Exception('Env key not found: $fromKey');
      }
    } catch (error, stackTrace) {
      dev.log(
        'Error: ${error.toString()}',
        name: 'EnvironmentHelper: _getEnvData',
      );
      dev.log(stackTrace.toString(), name: 'EnvironmentHelper: _getEnvData');
    }

    return result ?? '';
  }
}

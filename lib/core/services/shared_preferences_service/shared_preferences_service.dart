import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_service_keys.dart';

/// Serviço para gerenciar preferências e cache local simples do usuário.
///
/// Encapsula [SharedPreferences] tanto para chaves tipadas em
/// [SharedPreferencesServiceKeys] quanto para chaves dinâmicas de cache SDUI.
class SharedPreferencesService {
  late final SharedPreferences _sharedPreferences;

  /// Inicializa o [SharedPreferencesService].
  ///
  /// Permite injetar uma instância de [SharedPreferences] em testes unitários.
  Future<void> init({SharedPreferences? sharedPreferences}) async {
    _sharedPreferences = sharedPreferences ?? await SharedPreferences.getInstance();
  }

  // Métodos de Gravação (Save)
  // ===========================================================================

  /// Salva um valor booleano associado a uma [key].
  Future<bool> saveBoolValue({
    required SharedPreferencesServiceKeys key,
    required bool value,
  }) async {
    return await _sharedPreferences.setBool(key.keyName, value);
  }

  /// Salva um valor em ponto flutuante associado a uma [key].
  Future<bool> saveDoubleValue({
    required SharedPreferencesServiceKeys key,
    required double value,
  }) async {
    return await _sharedPreferences.setDouble(key.keyName, value);
  }

  /// Salva um valor inteiro associado a uma [key].
  Future<bool> saveIntValue({
    required SharedPreferencesServiceKeys key,
    required int value,
  }) async {
    return await _sharedPreferences.setInt(key.keyName, value);
  }

  /// Salva uma lista de strings associada a uma [key].
  Future<bool> saveListStringValue({
    required SharedPreferencesServiceKeys key,
    required List<String> value,
  }) async {
    return await _sharedPreferences.setStringList(key.keyName, value);
  }

  /// Salva uma string associada a uma [key].
  Future<bool> saveStringValue({
    required SharedPreferencesServiceKeys key,
    required String value,
  }) async {
    return await _sharedPreferences.setString(key.keyName, value);
  }

  /// Salva uma string em uma chave dinâmica (ex.: cache SDUI por categoria).
  Future<bool> saveRawStringValue({
    required String key,
    required String value,
  }) async {
    return await _sharedPreferences.setString(key, value);
  }

  // Métodos de Leitura (Get)
  // ===========================================================================

  /// Obtém o valor booleano para a [key].
  bool? getBoolValue({required SharedPreferencesServiceKeys key}) {
    return _sharedPreferences.getBool(key.keyName);
  }

  /// Obtém o valor em ponto flutuante para a [key].
  double? getDoubleValue({required SharedPreferencesServiceKeys key}) {
    return _sharedPreferences.getDouble(key.keyName);
  }

  /// Obtém o valor inteiro para a [key].
  int? getIntValue({required SharedPreferencesServiceKeys key}) {
    return _sharedPreferences.getInt(key.keyName);
  }

  /// Obtém a lista de strings para a [key].
  List<String>? getListStringValue({
    required SharedPreferencesServiceKeys key,
  }) {
    return _sharedPreferences.getStringList(key.keyName);
  }

  /// Obtém a string para a [key].
  String? getStringValue({required SharedPreferencesServiceKeys key}) {
    return _sharedPreferences.getString(key.keyName);
  }

  /// Obtém a string armazenada em uma chave dinâmica.
  String? getRawStringValue({required String key}) {
    return _sharedPreferences.getString(key);
  }

  // Métodos de Remoção e Limpeza
  // ===========================================================================

  /// Remove o valor e a [key] do armazenamento.
  Future<bool> removeKeyAndValue({
    required SharedPreferencesServiceKeys key,
  }) async {
    return await _sharedPreferences.remove(key.keyName);
  }

  /// Remove o valor associado a uma chave dinâmica.
  Future<bool> removeRawKey({required String key}) async {
    return await _sharedPreferences.remove(key);
  }

  /// Remove todas as chaves e valores armazenados no SharedPreferences.
  Future<bool> cleanValues() async {
    return await _sharedPreferences.clear();
  }
}

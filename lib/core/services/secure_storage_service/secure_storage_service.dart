import 'package:flutter_secure_storage/flutter_secure_storage.dart';

part 'secure_storage_service_keys.dart';

/// Serviço para encapsular o armazenamento seguro local.
///
/// Utiliza a biblioteca [FlutterSecureStorage] para persistir chaves e valores
/// de forma criptografada no dispositivo do usuário.
class SecureStorageService {
  final FlutterSecureStorage _secureStorage;

  /// Inicializa o [SecureStorageService].
  ///
  /// É possível injetar um mock de [FlutterSecureStorage] para testes.
  SecureStorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  /// Grava uma string de forma criptografada associada a uma [key].
  Future<void> saveData({
    required SecureStorageServiceKeys key,
    required String value,
  }) async {
    await _secureStorage.write(key: key.keyName, value: value);
  }

  /// Lê uma string criptografada associada a uma [key].
  ///
  /// Retorna `null` caso a chave não exista.
  Future<String?> getData({required SecureStorageServiceKeys key}) async {
    return await _secureStorage.read(key: key.keyName);
  }

  /// Exclui o dado associado a uma [key].
  Future<void> deleteData({required SecureStorageServiceKeys key}) async {
    await _secureStorage.delete(key: key.keyName);
  }
}

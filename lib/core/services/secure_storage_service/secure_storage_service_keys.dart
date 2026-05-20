part of 'secure_storage_service.dart';

/// Define as chaves para armazenamento seguro do [SecureStorageService].
enum SecureStorageServiceKeys {
  /// O Token de acesso da sessão.
  accessToken('accessToken'),

  /// O Token para atualização da sessão.
  refreshToken('refreshToken'),

  /// O Token geral do usuário.
  userToken('token'),

  /// O Identificador único do usuário.
  userId('userId'),
  ;

  /// O nome real da chave física persistida.
  final String keyName;

  const SecureStorageServiceKeys(this.keyName);
}

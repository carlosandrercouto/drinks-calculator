part of 'shared_preferences_service.dart';

/// Define as chaves de preferências para o [SharedPreferencesService].
enum SharedPreferencesServiceKeys {
  /// O idioma corrente selecionado na aplicação.
  currentLanguage('currentLanguage'),

  /// O tema corrente selecionado na aplicação.
  currentTheme('currentTheme'),
  ;

  /// O nome real da chave física persistida.
  final String keyName;

  const SharedPreferencesServiceKeys(this.keyName);
}

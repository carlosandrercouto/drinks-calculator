part of 'shared_preferences_service.dart';

/// Define as chaves de preferências fixas para o [SharedPreferencesService].
enum SharedPreferencesServiceKeys {
  /// O idioma corrente selecionado na aplicação.
  currentLanguage('currentLanguage'),

  /// O tema corrente selecionado na aplicação.
  currentTheme('currentTheme'),

  /// Cache do índice de categorias SDUI.
  sduiCategoriesIndex('sdui_categories_index'),

  /// Estado persistido do Contador de Mesa.
  tableCounterState('table_counter_state');

  /// O nome real da chave física persistida.
  final String keyName;

  const SharedPreferencesServiceKeys(this.keyName);
}

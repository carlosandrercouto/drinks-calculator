// ignore_for_file: constant_identifier_names

/// Enumeração centralizada das rotas nomeadas do aplicativo.
enum RoutesList {
  /// Shell principal com BottomNavigationBar (Calculadora + Contador de Mesa).
  MainShellScreen('MainShellScreen'),

  /// Tela de ranking de custo-benefício.
  ComparisonResultScreen('ComparisonResultScreen'),

  /// Tela de ajustes e contato do desenvolvedor.
  SettingsScreen('SettingsScreen'),

  /// Vitrine interativa do Style Guide & Design System.
  StyleGuideScreen('StyleGuideScreen');

  final String routeName;

  const RoutesList(this.routeName);
}

import 'package:drinks_calculator/core/enums/app_theme_type_enum.dart';
import 'package:drinks_calculator/core/localization/app_localizations.dart';
import 'package:drinks_calculator/core/providers/locale_provider.dart';
import 'package:drinks_calculator/core/providers/theme_provider.dart';
import 'package:drinks_calculator/core/routes/routes.dart';
import 'package:drinks_calculator/core/services/shared_preferences_service/shared_preferences_service.dart';
import 'package:drinks_calculator/core/ui/constants/app_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/helpers/helpers_test_utils.dart';

/// Mock do [SharedPreferencesService] para testes unitários de DataSource.
class SharedPreferencesServiceMock extends Mock implements SharedPreferencesService {}

/// Utilitário para inicializar [GetIt], i18n e temas reais em Widget Tests.
class WidgetTestPump {
  WidgetTestPump._();

  /// Inicializa dependências globais reais em memória para testes de tela.
  static Future<void> setupGlobalTestDependencies({
    Map<String, Object> initialPrefs = const {},
    AppThemeType initialTheme = AppThemeType.MonDark,
  }) async {
    await HelpersTestUtils.setupFirebaseMocks();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (_) async => <String, dynamic>{
        'appName': 'Calculadora de Bebidas',
        'packageName': 'drinks_calculator',
        'version': '1.0.0',
        'buildNumber': '1',
        'buildSignature': '',
      },
    );
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues(initialPrefs);

    final prefsService = SharedPreferencesService();
    await prefsService.init();
    GetIt.I.registerSingleton<SharedPreferencesService>(prefsService);

    final localizations = AppLocalizations();
    await localizations.load(locale: const Locale('pt', 'BR'));
    GetIt.I.registerSingleton<AppLocalizations>(localizations);

    final localeProvider = LocaleProvider(initialLocale: const Locale('pt', 'BR'));
    GetIt.I.registerSingleton<LocaleProvider>(localeProvider);

    final themeProvider = ThemeProvider(initialTheme: initialTheme);
    GetIt.I.registerSingleton<ThemeProvider>(themeProvider);
  }

  /// Envolve [child] com [MultiProvider] e [MaterialApp] configurados para testes.
  static Widget buildTestableApp({
    required Widget child,
    List<NavigatorObserver> navigatorObservers = const [],
  }) {
    final themeProvider = GetIt.I<ThemeProvider>();
    final localeProvider = GetIt.I<LocaleProvider>();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, theme, locale, _) {
          return MaterialApp(
            locale: locale.locale,
            supportedLocales: const [
              Locale('pt', 'BR'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: appThemeData[AppThemeType.MonLight],
            darkTheme: appThemeData[AppThemeType.MonDark],
            themeMode: theme.themeMode,
            onGenerateRoute: getRoute,
            navigatorObservers: navigatorObservers,
            home: child,
          );
        },
      ),
    );
  }
}

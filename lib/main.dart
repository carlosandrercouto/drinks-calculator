import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_template/core/services/secure_storage_service/secure_storage_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_template/core/providers/locale_provider.dart';
import 'package:flutter_template/core/providers/theme_provider.dart';
import 'package:flutter_template/core/helpers/session_helper.dart';
import 'package:flutter_template/core/services/shared_preferences_service/shared_preferences_service.dart';
import 'package:flutter_template/core/localization/app_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/helpers/environment_helper.dart';
import 'core/routes/routes.dart';
import 'core/routes/routes_list.dart';
import 'core/enums/app_theme_type_enum.dart';
import 'core/ui/constants/app_themes.dart';

void main() async {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Inicialização firebase e crashlytics
      await Firebase.initializeApp();

      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;

      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      // Inicializa dados de formatação de datas (pacote intl)
      await initializeDateFormatting('pt_BR', null);

      final getIt = GetIt.instance;

      /// Configura todas as dependências globais da aplicação.
      ///
      /// A ordem de registro garante que dependências assíncronas com [dependsOn]
      /// aguardem as suas dependências antes de executar o factory.
      Future<void> configureGlobalDependencies() async {
        // SecureStorageService
        getIt.registerSingleton<SecureStorageService>(SecureStorageService());
        // EnvironmentHelper
        getIt.registerSingletonAsync<EnvironmentHelper>(() async {
          final environmentHelper = EnvironmentHelper();
          await environmentHelper.init();
          return environmentHelper;
        });
        // SharedPreferencesService
        getIt.registerSingletonAsync<SharedPreferencesService>(() async {
          final sharedPreferencesService = SharedPreferencesService();
          await sharedPreferencesService.init();
          return sharedPreferencesService;
        });
        // SessionHelper
        getIt.registerSingleton<SessionHelper>(SessionHelper());

        // AppLocalizations — aguarda SharedPreferencesService e carrega o locale salvo.
        getIt.registerSingletonAsync<AppLocalizations>(
          () async {
            final localization = AppLocalizations();
            await localization.load();
            return localization;
          },
          dependsOn: [SharedPreferencesService],
        );

        // LocaleProvider — aguarda SharedPreferencesService para iniciar com o locale correto.
        getIt.registerSingletonAsync<LocaleProvider>(
          () async {
            final Locale recoverDeviceLocale = GetIt.I<AppLocalizations>()
                .recoverDeviceLocale();
            return LocaleProvider(initialLocale: recoverDeviceLocale);
          },
          dependsOn: [SharedPreferencesService, AppLocalizations],
        );

        // ThemeProvider — aguarda SharedPreferencesService.
        getIt.registerSingletonAsync<ThemeProvider>(
          () async {
            final sharedPreferencesHelper = GetIt.I<SharedPreferencesService>();
            final String? savedTheme = sharedPreferencesHelper.getStringValue(
              key: SharedPreferencesServiceKeys.currentTheme,
            );
            final AppThemeType initialTheme = savedTheme != null
                ? AppThemeType.getAppThemeType(savedTheme)
                : AppThemeType.System;
            return ThemeProvider(initialTheme: initialTheme);
          },
          dependsOn: [SharedPreferencesService],
        );
      }

      await configureGlobalDependencies();

      // Aguarda que AppLocalizations e LocaleProvider estejam prontos.
      await Future.wait([
        getIt.isReady<AppLocalizations>(),
        getIt.isReady<LocaleProvider>(),
        getIt.isReady<ThemeProvider>(),
      ]);

      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LocaleProvider>.value(
              value: getIt<LocaleProvider>(),
            ),
            ChangeNotifierProvider<ThemeProvider>.value(
              value: getIt<ThemeProvider>(),
            ),
            // Futuramente outros providers globais podem ser adicionados aqui.
          ],
          child: const FlutterTemplateApp(),
        ),
      );
    },
    (error, stack) {
      // Passa todos os erros não capturados do "Dart" para o Crashlytics
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

/// Widget raiz da aplicação.
///
/// Observa o [LocaleProvider] para aplicar reativamente o locale
/// selecionado pelo usuário ao [MaterialApp].
class FlutterTemplateApp extends StatelessWidget {
  const FlutterTemplateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'Flutter Template',
      debugShowCheckedModeBanner: true,
      locale: localeProvider.locale,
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
      themeMode: themeProvider.themeMode,
      initialRoute: RoutesList.LoginScreen.routeName,
      onGenerateRoute: getRoute,
    );
  }
}

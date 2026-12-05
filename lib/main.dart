import 'dart:async';

import 'package:drinks_calculator/core/enums/app_theme_type_enum.dart';
import 'package:drinks_calculator/core/helpers/environment_helper.dart';
import 'package:drinks_calculator/core/localization/app_localizations.dart';
import 'package:drinks_calculator/core/providers/locale_provider.dart';
import 'package:drinks_calculator/core/providers/theme_provider.dart';
import 'package:drinks_calculator/core/routes/routes.dart';
import 'package:drinks_calculator/core/routes/routes_list.dart';
import 'package:drinks_calculator/core/services/hive_cache_service/hive_cache_service.dart';
import 'package:drinks_calculator/core/services/secure_storage_service/secure_storage_service.dart';
import 'package:drinks_calculator/core/services/shared_preferences_service/shared_preferences_service.dart';
import 'package:drinks_calculator/core/ui/constants/app_themes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

void main() async {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      await Firebase.initializeApp();

      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      await initializeDateFormatting('pt_BR', null);

      final getIt = GetIt.instance;

      Future<void> configureGlobalDependencies() async {
        getIt.registerSingleton<SecureStorageService>(SecureStorageService());

        getIt.registerSingletonAsync<EnvironmentHelper>(() async {
          final environmentHelper = EnvironmentHelper();
          await environmentHelper.init();
          return environmentHelper;
        });

        getIt.registerSingletonAsync<SharedPreferencesService>(() async {
          final sharedPreferencesService = SharedPreferencesService();
          await sharedPreferencesService.init();
          return sharedPreferencesService;
        });

        getIt.registerSingletonAsync<HiveCacheService>(() async {
          final hiveCacheService = HiveCacheService();
          await hiveCacheService.init();
          return hiveCacheService;
        });

        getIt.registerSingletonAsync<AppLocalizations>(
          () async {
            final localization = AppLocalizations();
            await localization.load();
            return localization;
          },
          dependsOn: [SharedPreferencesService],
        );

        getIt.registerSingletonAsync<LocaleProvider>(
          () async {
            final Locale recoverDeviceLocale = GetIt.I<AppLocalizations>().recoverDeviceLocale();
            return LocaleProvider(initialLocale: recoverDeviceLocale);
          },
          dependsOn: [SharedPreferencesService, AppLocalizations],
        );

        getIt.registerSingletonAsync<ThemeProvider>(
          () async {
            final sharedPreferencesHelper = GetIt.I<SharedPreferencesService>();
            final String? savedTheme = sharedPreferencesHelper.getStringValue(
              key: SharedPreferencesServiceKeys.currentTheme,
            );
            final AppThemeType initialTheme = savedTheme != null
                ? AppThemeType.getAppThemeType(savedTheme)
                : AppThemeType.MonDark;
            return ThemeProvider(initialTheme: initialTheme);
          },
          dependsOn: [SharedPreferencesService],
        );
      }

      await configureGlobalDependencies();

      await Future.wait([
        getIt.isReady<EnvironmentHelper>(),
        getIt.isReady<HiveCacheService>(),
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
          ],
          child: const DrinksCalculatorApp(),
        ),
      );
    },
    (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

/// Widget raiz da aplicação Calculadora de Bebidas.
class DrinksCalculatorApp extends StatelessWidget {
  const DrinksCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'Calculadora de Bebidas',
      debugShowCheckedModeBanner: false,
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
      initialRoute: RoutesList.MainShellScreen.routeName,
      onGenerateRoute: getRoute,
    );
  }
}

import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/calculator/presentation/bloc/calculator_bloc.dart';
import '../../features/calculator/presentation/ui/screens/comparison_result_screen.dart';
import '../../features/settings/presentation/ui/screens/settings_screen.dart';
import '../../features/settings/presentation/ui/screens/style_guide_screen.dart';
import '../../features/shell/presentation/ui/screens/main_shell_screen.dart';
import '../../features/table_counter/presentation/bloc/table_counter_bloc.dart';
import 'routes_list.dart';

/// Mapa de rotas nomeadas injetando os respectivos BLoCs na árvore de widgets.
Map<String, dynamic> routes = <String, dynamic>{
  RoutesList.MainShellScreen.routeName: (_) => MultiBlocProvider(
    providers: [
      BlocProvider<CalculatorBloc>(create: (_) => CalculatorBloc()),
      BlocProvider<TableCounterBloc>(create: (_) => TableCounterBloc()),
    ],
    child: const MainShellScreen(),
  ),
  RoutesList.ComparisonResultScreen.routeName: (dynamic args) {
    final safeArgs = args is ComparisonResultArgs
        ? args
        : const ComparisonResultArgs(categoryTitleKey: 'category_beer', ranking: []);
    return ComparisonResultScreen(args: safeArgs);
  },
  RoutesList.SettingsScreen.routeName: (_) => const SettingsScreen(),
  RoutesList.StyleGuideScreen.routeName: (_) => const StyleGuideScreen(),
};

List<String> routesRoutedByCupertino = [];
List<String> animatedRoutes = [
  RoutesList.MainShellScreen.routeName,
  RoutesList.ComparisonResultScreen.routeName,
  RoutesList.SettingsScreen.routeName,
];

Function router = (RouteSettings settings, Widget screen) {
  if (animatedRoutes.contains(settings.name)) {
    return _buildAnimatedPageRoute(settings, screen);
  }

  if (routesRoutedByCupertino.contains(settings.name)) {
    return _buildCupertinoPageRoute(settings, screen);
  }

  return _buildMaterialPageRoute(settings, screen);
};

/// Resolve um [RouteSettings] em uma [Route] válida ou tela de fallback.
Route<dynamic> getRoute(RouteSettings settings) {
  if (routes.containsKey(settings.name)) {
    final routeName = settings.name;

    if (routeName != null && routeName.isNotEmpty) {
      log(routeName, name: 'Push routeName:');
    } else {
      log('Route name is null or empty', name: 'Push routeName Error:');
    }

    return router(settings, routes[settings.name](settings.arguments) as Widget) as Route<dynamic>;
  }

  log('Route ${settings.name} not found', name: 'Push routeName Error:');

  return _buildMaterialPageRoute(
    settings,
    const Scaffold(
      body: Center(
        child: Text('Rota não encontrada'),
      ),
    ),
  );
}

MaterialPageRoute<dynamic> _buildMaterialPageRoute(
  RouteSettings settings,
  Widget builder,
) {
  return MaterialPageRoute<dynamic>(
    settings: settings,
    builder: (_) => builder,
  );
}

CupertinoPageRoute<dynamic> _buildCupertinoPageRoute(
  RouteSettings settings,
  Widget builder,
) {
  return CupertinoPageRoute<dynamic>(
    settings: settings,
    builder: (_) => builder,
  );
}

PageRouteBuilder<dynamic> _buildAnimatedPageRoute(
  RouteSettings settings,
  Widget builder,
) {
  return PageRouteBuilder<dynamic>(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => builder,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return child;
      }

      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curvedAnimation);
      final slideAnimation = Tween<Offset>(
        begin: const Offset(0.06, 0.0),
        end: Offset.zero,
      ).animate(curvedAnimation);

      return FadeTransition(
        opacity: fadeAnimation,
        child: SlideTransition(
          position: slideAnimation,
          child: child,
        ),
      );
    },
  );
}

import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/core/routes/routes.dart';
import 'package:drinks_calculator/core/routes/routes_list.dart';
import 'package:drinks_calculator/features/calculator/domain/entities/entities_export.dart';
import 'package:drinks_calculator/features/calculator/domain/repositories/calculator_repository.dart';
import 'package:drinks_calculator/features/calculator/presentation/bloc/calculator_bloc.dart';
import 'package:drinks_calculator/features/shell/presentation/ui/screens/main_shell_screen.dart';
import 'package:drinks_calculator/features/table_counter/presentation/bloc/table_counter_bloc.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/widgets/people_counter_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/widget_test_pump.dart';

class MockCalculatorRepository extends Mock implements CalculatorRepository {}

void main() {
  late MockCalculatorRepository repositoryMock;

  setUp(() async {
    repositoryMock = MockCalculatorRepository();
    await WidgetTestPump.setupGlobalTestDependencies();
  });

  tearDown(() {
    reset(repositoryMock);
  });

  group('MainShellScreen & Routes Tests', () {
    testWidgets(
      'CA-01: deve exibir exatamente 2 abas na BottomNavigationBar (Rachar Conta com Icons.groups) e abrir Ajustes pelo ícone ≡',
      (tester) async {
        when(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).thenAnswer(
          (_) async => const Right([
            BeverageCategoryIndexEntity(
              categoryId: 'beer',
              titleKey: 'category_beer',
              endpoint: '/v1/beverages/categories/beer',
              order: 1,
            ),
          ]),
        );
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: any(named: 'categoryId'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer(
          (_) async => const Right(
            BeverageCategoryCatalogEntity(
              categoryId: 'beer',
              titleKey: 'category_beer',
              order: 1,
              allowCustomPackages: true,
              defaultCustomSlots: 1,
              packages: [],
            ),
          ),
        );

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: MultiBlocProvider(
              providers: [
                BlocProvider<CalculatorBloc>(
                  create: (_) => CalculatorBloc(repository: repositoryMock),
                ),
                BlocProvider<TableCounterBloc>(
                  create: (_) => TableCounterBloc(),
                ),
              ],
              child: const MainShellScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.items.length, 2);
        expect(bottomNav.items[1].label, 'Rachar Conta');

        // Alterna para a 2ª aba (Rachar Conta)
        await tester.tap(find.byIcon(Icons.groups_outlined));
        await tester.pumpAndSettle();
        expect(find.text('Limpar Conta'), findsOneWidget);

        // Volta para a 1ª aba (Calculadora) e abre Ajustes pelo menu ≡
        await tester.tap(find.byIcon(Icons.calculate_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.menu_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Carlos André Couto'), findsOneWidget);
      },
    );

    test('getRoute deve resolver rotas conhecidas e fallback para rota inexistente', () {
      expect(animatedRoutes, contains(RoutesList.MainShellScreen.routeName));
      expect(animatedRoutes, contains(RoutesList.ComparisonResultScreen.routeName));
      expect(animatedRoutes, contains(RoutesList.SettingsScreen.routeName));

      final settingsRoute = getRoute(
        RouteSettings(name: RoutesList.SettingsScreen.routeName),
      );
      expect(settingsRoute, isA<PageRouteBuilder<dynamic>>());

      final resultRoute = getRoute(
        RouteSettings(name: RoutesList.ComparisonResultScreen.routeName),
      );
      expect(resultRoute, isA<PageRouteBuilder<dynamic>>());

      final unknownRoute = getRoute(const RouteSettings(name: '/unknown'));
      expect(unknownRoute, isA<Route<dynamic>>());
    });

    testWidgets(
      'CA-01 e CA-09: deve preservar estado dos formulários ao alternar abas e respeitar disableAnimations',
      (tester) async {
        when(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).thenAnswer(
          (_) async => const Right([
            BeverageCategoryIndexEntity(
              categoryId: 'beer',
              titleKey: 'category_beer',
              endpoint: '/v1/beverages/categories/beer',
              order: 1,
            ),
          ]),
        );
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: any(named: 'categoryId'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer(
          (_) async => const Right(
            BeverageCategoryCatalogEntity(
              categoryId: 'beer',
              titleKey: 'category_beer',
              order: 1,
              allowCustomPackages: true,
              defaultCustomSlots: 1,
              packages: [
                BeveragePackageEntity(
                  id: 'beer_litrao_1000',
                  nameKey: 'pkg_beer_litrao',
                  volumeMl: 1000,
                  iconKey: 'beer_litrao',
                ),
              ],
            ),
          ),
        );

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: WidgetTestPump.buildTestableApp(
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<CalculatorBloc>(
                    create: (_) => CalculatorBloc(repository: repositoryMock),
                  ),
                  BlocProvider<TableCounterBloc>(
                    create: (_) => TableCounterBloc(),
                  ),
                ],
                child: const MainShellScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Preenche preço na aba Calculadora
        await tester.enterText(find.byType(TextField).first, '950');
        await tester.pump();
        expect(find.text('9,50'), findsOneWidget);

        // Alterna para Rachar Conta e incrementa +1 pessoa (1 -> 2)
        await tester.tap(find.byIcon(Icons.groups_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(PeopleCounterCardWidget),
            matching: find.text('2'),
          ),
          findsOneWidget,
        );

        // Retorna para Calculadora e confirma que o valor digitado foi preservado
        await tester.tap(find.byIcon(Icons.calculate_outlined));
        await tester.pumpAndSettle();
        expect(find.text('9,50'), findsOneWidget);

        // Retorna para Rachar Conta e confirma que a contagem de pessoas foi preservada
        await tester.tap(find.byIcon(Icons.groups_outlined));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(PeopleCounterCardWidget),
            matching: find.text('2'),
          ),
          findsOneWidget,
        );
      },
    );
  });
}

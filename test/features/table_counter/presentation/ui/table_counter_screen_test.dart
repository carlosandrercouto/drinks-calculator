import 'package:drinks_calculator/core/providers/locale_provider.dart';
import 'package:drinks_calculator/features/table_counter/presentation/bloc/table_counter_bloc.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/screens/table_counter_screen.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/widgets/circular_drink_counter_widget.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../../../mock_utils/widget_test_pump.dart';

void main() {
  setUp(() async {
    await WidgetTestPump.setupGlobalTestDependencies();
  });

  group('TableCounterScreen Widget Tests', () {
    testWidgets(
      'deve incrementar +1, calcular Total Geral e Valor por Pessoa reativamente e resetar a mesa',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<TableCounterBloc>(
              create: (_) => TableCounterBloc(),
              child: const TableCounterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Contador de Mesa'), findsOneWidget);
        expect(find.text('0'), findsOneWidget);

        // Incrementa 4 vezes
        await tester.tap(find.text('+1'));
        await tester.pump();
        await tester.tap(find.text('+1'));
        await tester.pump();
        await tester.tap(find.text('+1'));
        await tester.pump();
        await tester.tap(find.text('+1'));
        await tester.pump();
        expect(find.text('4'), findsOneWidget);

        // Decrementa 2 vezes -> fica 2
        await tester.tap(find.text('-1'));
        await tester.pump();
        await tester.tap(find.text('-1'));
        await tester.pump();
        expect(find.text('2'), findsOneWidget);

        // Informa preço unitário R$ 10,00 (1000 centavos) e 2 pessoas
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), '1000');
        await tester.pump();
        await tester.enterText(fields.at(1), '2');
        await tester.pump();

        // 2 * 10,00 = 20,00 + 10% = R$ 22,00; por pessoa = R$ 11,00
        expect(find.textContaining('22,00', findRichText: true), findsOneWidget);
        expect(find.textContaining('11,00', findRichText: true), findsOneWidget);

        // Toca no chip rápido 0%
        await tester.tap(find.text('0%'));
        await tester.pumpAndSettle();
        expect(find.textContaining('20,00', findRichText: true), findsOneWidget);

        // Reseta a mesa
        await tester.tap(find.text('Resetar Mesa'));
        await tester.pumpAndSettle();
        expect(find.text('Mesa resetada com sucesso.'), findsOneWidget);
      },
    );

    testWidgets(
      'CA-01 e CA-02: deve exibir orientação quando contador for 0 e ocultar ao incrementar +1',
      (tester) async {
        // Arrange
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<TableCounterBloc>(
              create: (_) => TableCounterBloc(),
              child: const TableCounterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Act: preenche Preço Unitário (R$ 450,00), Pessoas (4) e Serviço (10%) com count == 0
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), '45000');
        await tester.pump();
        await tester.enterText(fields.at(1), '4');
        await tester.pump();

        // Assert CA-01: Total Geral e Valor por Pessoa permanecem R$ 0,00 e orientação visível
        expect(find.text('0'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('0,00', findRichText: true),
          ),
          findsNWidgets(2),
        );
        expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
        expect(find.text('Adicione ao menos 1 item no +1 para calcular.'), findsOneWidget);

        // Act CA-02: toca em +1 para incrementar para 1
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();

        // Assert CA-02: 1 * 450,00 + 10% = 495,00; por pessoa (4) = 123,75; orientação oculta
        expect(find.text('1'), findsOneWidget);
        expect(find.textContaining('495,00', findRichText: true), findsOneWidget);
        expect(find.textContaining('123,75', findRichText: true), findsOneWidget);
        expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
        expect(find.text('Adicione ao menos 1 item no +1 para calcular.'), findsNothing);
      },
    );

    testWidgets(
      'CA-03: deve reexibir orientação ao retornar contador para 0 via -1 ou Resetar Mesa',
      (tester) async {
        // Arrange
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<TableCounterBloc>(
              create: (_) => TableCounterBloc(),
              child: const TableCounterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Act: incrementa para 1 e depois decrementa para 0 via -1
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();
        expect(find.text('Adicione ao menos 1 item no +1 para calcular.'), findsNothing);

        await tester.tap(find.text('-1'));
        await tester.pumpAndSettle();

        // Assert: orientação volta a ser exibida imediatamente
        expect(find.text('0'), findsOneWidget);
        expect(find.text('Adicione ao menos 1 item no +1 para calcular.'), findsOneWidget);

        // Act: incrementa novamente para 1 e depois toca em Resetar Mesa
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();
        expect(find.text('Adicione ao menos 1 item no +1 para calcular.'), findsNothing);

        await tester.tap(find.text('Resetar Mesa'));
        await tester.pumpAndSettle();

        // Assert: valores zeram e orientação volta a ser exibida
        expect(find.text('0'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('0,00', findRichText: true),
          ),
          findsNWidgets(2),
        );
        expect(find.text('Adicione ao menos 1 item no +1 para calcular.'), findsOneWidget);
      },
    );

    testWidgets(
      'CA-05: deve exibir orientação de contador zerado no idioma inglês (en)',
      (tester) async {
        // Arrange
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await GetIt.I<LocaleProvider>().setLocale(const Locale('en', 'US'));

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<TableCounterBloc>(
              create: (_) => TableCounterBloc(),
              child: const TableCounterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Table Counter'), findsOneWidget);
        expect(find.text('Add at least 1 item using +1 to calculate.'), findsOneWidget);
        expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'CA-06 e CA-07: deve animar escala tátil do botão +1 ao pressionar e respeitar disableAnimations',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<TableCounterBloc>(
              create: (_) => TableCounterBloc(),
              child: const TableCounterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final plusFinder = find.text('+1');
        final gesture = await tester.startGesture(tester.getCenter(plusFinder));
        await tester.pump();

        final pressedScale = tester.widget<AnimatedScale>(
          find.ancestor(of: plusFinder, matching: find.byType(AnimatedScale)),
        );
        expect(pressedScale.scale, 0.92);

        await gesture.up();
        await tester.pumpAndSettle();

        final releasedScale = tester.widget<AnimatedScale>(
          find.ancestor(of: plusFinder, matching: find.byType(AnimatedScale)),
        );
        expect(releasedScale.scale, 1.0);
        expect(
          find.descendant(
            of: find.byType(CircularDrinkCounterWidget),
            matching: find.text('1'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CA-07: deve respeitar disableAnimations na tela do Contador de Mesa',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: BlocProvider<TableCounterBloc>(
                  create: (_) => TableCounterBloc(),
                  child: const TableCounterScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('+1'));
        await tester.pump();
        expect(
          find.descendant(
            of: find.byType(CircularDrinkCounterWidget),
            matching: find.text('1'),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
      },
    );
  });
}

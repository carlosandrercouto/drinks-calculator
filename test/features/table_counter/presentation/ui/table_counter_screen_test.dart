import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/core/providers/locale_provider.dart';
import 'package:drinks_calculator/core/ui/widgets/app_circular_counter_button.dart';
import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:drinks_calculator/features/table_counter/domain/repositories/table_counter_repository.dart';
import 'package:drinks_calculator/features/table_counter/presentation/bloc/table_counter_bloc.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/screens/table_counter_screen.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/widgets/people_counter_card_widget.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/widgets/table_summary_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/widget_test_pump.dart';

class MockTableCounterRepository extends Mock implements TableCounterRepository {}

void main() {
  setUp(() async {
    await WidgetTestPump.setupGlobalTestDependencies();
  });

  group('TableCounterScreen Widget Tests', () {
    testWidgets(
      'CA-01, CA-02, CA-04, CA-06 e CA-08: fluxo completo de cálculo 450 / 4 pessoas / 10% = 123,75 e reset',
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

        // Estado inicial (CA-01 e CA-06)
        expect(find.text('Rachar Conta'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsOneWidget);
        expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
        expect(
          find.text('Informe o total da conta para calcular a divisão entre as pessoas.'),
          findsOneWidget,
        );

        // Adiciona +3 pessoas -> 4 pessoas (CA-02)
        await tester.tap(find.text('+1'));
        await tester.pump();
        await tester.tap(find.text('+1'));
        await tester.pump();
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();
        expect(find.text('4'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsNWidgets(4));

        // Informa Total da Conta = R$ 450,00 (45000 centavos) com taxa padrão 10% (CA-04)
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), '45000');
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('450,00'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('45,00'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('495,00'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('123,75'),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.info_outline_rounded), findsNothing);

        // Remove 1 pessoa -> volta para 3 pessoas e 3 ícones (CA-02)
        await tester.tap(find.text('-1'));
        await tester.pumpAndSettle();
        expect(find.text('3'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsNWidgets(3));
        // 495 / 3 = 165,00
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('165,00'),
          ),
          findsOneWidget,
        );

        // Limpa a conta (CA-08)
        await tester.tap(find.text('Limpar Conta'));
        await tester.pumpAndSettle();
        expect(find.text('Conta limpa com sucesso.'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsOneWidget);
        expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'CA-05: deve recalcular imediatamente ao selecionar chips rápidos (0%, 12%, 15%) e digitar taxa customizada',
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

        // 4 pessoas e conta R$ 450,00
        for (int i = 0; i < 3; i++) {
          await tester.tap(find.text('+1'));
          await tester.pump();
        }
        await tester.enterText(find.byType(TextField).at(0), '45000');
        await tester.pumpAndSettle();

        // Chip 0% -> 450,00 / 4 = 112,50
        await tester.tap(find.text('0%'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('112,50'),
          ),
          findsOneWidget,
        );

        // Chip 12% -> 504,00 / 4 = 126,00
        await tester.tap(find.text('12%'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('504,00'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('126,00'),
          ),
          findsOneWidget,
        );

        // Chip 15% -> 517,50 / 4 = 129,38
        await tester.tap(find.text('15%'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('517,50'),
          ),
          findsOneWidget,
        );

        // Taxa customizada 8% -> 486,00 / 4 = 121,50
        await tester.enterText(find.byType(TextField).at(1), '8');
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('486,00'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('121,50'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CA-07: deve restaurar estado salvo no repositório ao inicializar a tela',
      (tester) async {
        final repositoryMock = MockTableCounterRepository();
        when(() => repositoryMock.loadTableCounter()).thenAnswer(
          (_) async => const Right(
            TableCounterEntity(
              billTotal: 450.0,
              peopleCount: 4,
              serviceFeePercent: 10.0,
            ),
          ),
        );

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<TableCounterBloc>(
              create: (_) => TableCounterBloc(repository: repositoryMock),
              child: const TableCounterScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('4'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsNWidgets(4));
        expect(
          find.descendant(
            of: find.byType(TableSummaryCardWidget),
            matching: find.textContaining('123,75'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CA-01: deve exibir textos em inglês (Split Bill) quando locale for en',
      (tester) async {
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

        expect(find.text('Split Bill'), findsOneWidget);
        expect(find.text('People at table'), findsOneWidget);
        expect(find.text('Enter the bill total to calculate the split per person.'), findsOneWidget);
        expect(find.text('Reset Bill'), findsOneWidget);
      },
    );

    testWidgets(
      'CA-09: deve respeitar disableAnimations e não causar overflow em tela estreita (320px)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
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

        final addPersonButton = find.widgetWithText(AppCircularCounterButton, '+1');
        for (int i = 0; i < 11; i++) {
          await tester.tap(addPersonButton);
          await tester.pump();
        }

        expect(
          find.descendant(
            of: find.byType(PeopleCounterCardWidget),
            matching: find.text('12'),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.person_rounded), findsNWidgets(10));
        expect(find.text('+2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

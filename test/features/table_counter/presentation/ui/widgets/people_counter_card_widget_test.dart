import 'package:drinks_calculator/core/ui/widgets/app_circular_counter_button.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/widgets/people_counter_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../mock_utils/widget_test_pump.dart';

void main() {
  setUp(() async {
    await WidgetTestPump.setupGlobalTestDependencies();
  });

  group('PeopleCounterCardWidget', () {
    testWidgets(
      'CA-02: deve renderizar 1 ícone com botão -1 desabilitado e atualizar ícones ao variar pessoas',
      (tester) async {
        int count = 1;

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: PeopleCounterCardWidget(
                    peopleCount: count,
                    onIncrement: () => setState(() => count++),
                    onDecrement: () => setState(() => count--),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Pessoas na mesa'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('pessoa'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsOneWidget);

        final decrementBtnBefore = tester.widget<AppCircularCounterButton>(
          find.widgetWithText(AppCircularCounterButton, '-1'),
        );
        expect(decrementBtnBefore.onPressed, isNull);

        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('+1'));
        await tester.pumpAndSettle();

        expect(find.text('4'), findsOneWidget);
        expect(find.text('pessoas'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsNWidgets(4));

        final decrementBtnAfter = tester.widget<AppCircularCounterButton>(
          find.widgetWithText(AppCircularCounterButton, '-1'),
        );
        expect(decrementBtnAfter.onPressed, isNotNull);
      },
    );

    testWidgets(
      'CA-03 e CA-09: deve limitar a 10 ícones individuais, exibir badge +N acima de 10 e respeitar disableAnimations',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: WidgetTestPump.buildTestableApp(
              child: Scaffold(
                body: PeopleCounterCardWidget(
                  peopleCount: 14,
                  onIncrement: () {},
                  onDecrement: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('14'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsNWidgets(10));
        expect(find.text('+4'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'deve desabilitar botão +1 ao atingir o limite máximo de 99 pessoas',
      (tester) async {
        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: Scaffold(
              body: PeopleCounterCardWidget(
                peopleCount: 99,
                onIncrement: () {},
                onDecrement: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.person_rounded), findsNWidgets(10));
        expect(find.text('+89'), findsOneWidget);

        final incrementBtn = tester.widget<AppCircularCounterButton>(
          find.widgetWithText(AppCircularCounterButton, '+1'),
        );
        expect(incrementBtn.onPressed, isNull);
      },
    );
  });
}

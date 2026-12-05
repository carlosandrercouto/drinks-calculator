import 'package:drinks_calculator/core/enums/app_theme_type_enum.dart';
import 'package:drinks_calculator/core/providers/theme_provider.dart';
import 'package:drinks_calculator/core/ui/widgets/locale_selector.dart';
import 'package:drinks_calculator/core/ui/widgets/theme_selector_widget.dart';
import 'package:drinks_calculator/features/settings/presentation/ui/screens/settings_screen.dart';
import 'package:drinks_calculator/features/settings/presentation/ui/screens/style_guide_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../../../mock_utils/widget_test_pump.dart';

void main() {
  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    await WidgetTestPump.setupGlobalTestDependencies();
  });

  group('SettingsScreen & StyleGuideScreen Widget Tests', () {
    testWidgets(
      'deve exibir Tema, Idioma, versão do app, contato Carlos André Couto e navegar ao Style Guide',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: SettingsScreen(versionLoader: () async => '1.0.0+42'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ajustes'), findsOneWidget);
        expect(find.text('1.0.0+42'), findsOneWidget);
        expect(find.text('Carlos André Couto'), findsOneWidget);
        expect(find.text('carlosandrecouto@live.com'), findsOneWidget);

        // Alterna tema Claro/Escuro
        final switches = find.byType(Switch);
        await tester.tap(switches.last);
        await tester.pumpAndSettle();
        expect(GetIt.I<ThemeProvider>().currentTheme, AppThemeType.MonLight);

        // Role até o contato do desenvolvedor e copia o e-mail
        await tester.scrollUntilVisible(
          find.text('carlosandrecouto@live.com'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('carlosandrecouto@live.com'));
        await tester.pumpAndSettle();
        expect(find.text('E-mail copiado para a área de transferência!'), findsOneWidget);

        // Troca idioma para Inglês
        await tester.scrollUntilVisible(
          find.byType(DropdownButton<Locale>),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byType(DropdownButton<Locale>));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('English').last);
        await tester.pumpAndSettle();
        expect(find.text('Settings'), findsOneWidget);

        // Abre a vitrine do Style Guide
        await tester.ensureVisible(find.text('View Style Guide'));
        expect(find.byIcon(Icons.palette_outlined), findsOneWidget);
        await tester.tap(find.text('View Style Guide'));
        await tester.pumpAndSettle();
        expect(find.text('Style Guide & Components'), findsOneWidget);
      },
    );

    testWidgets(
      'deve ocultar o botão Visualizar Style Guide quando isDebugMode for false mantendo os demais itens',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: SettingsScreen(
              versionLoader: () async => '1.0.0+42',
              isDebugMode: false,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ajustes'), findsOneWidget);
        expect(find.byType(ThemeSelectorWidget), findsOneWidget);
        expect(find.byType(LocaleSelector), findsOneWidget);
        expect(find.text('1.0.0+42'), findsOneWidget);
        expect(find.text('Carlos André Couto'), findsOneWidget);
        expect(find.text('carlosandrecouto@live.com'), findsOneWidget);

        // Style Guide não deve ser renderizado em modo release/produção
        expect(find.text('Visualizar Style Guide'), findsNothing);
        expect(find.text('View Style Guide'), findsNothing);
        expect(find.byIcon(Icons.palette_outlined), findsNothing);

        // Garante não regressão das interações em modo release/produção
        await tester.tap(find.text('carlosandrecouto@live.com'));
        await tester.pumpAndSettle();
        expect(find.text('E-mail copiado para a área de transferência!'), findsOneWidget);
      },
    );

    testWidgets(
      'StyleGuideScreen deve interagir com botões de contador e inputs nos temas Dark e Light',
      (tester) async {
        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: const StyleGuideScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Style Guide e Componentes'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);

        await tester.tap(find.text('+1'));
        await tester.pump();
        expect(find.text('5'), findsOneWidget);

        await tester.tap(find.text('-1'));
        await tester.pump();
        expect(find.text('4'), findsOneWidget);
      },
    );
  });
}

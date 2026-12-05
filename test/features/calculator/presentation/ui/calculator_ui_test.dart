import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/core/errors/timeout_failure.dart';
import 'package:drinks_calculator/features/calculator/domain/entities/entities_export.dart';
import 'package:drinks_calculator/features/calculator/domain/repositories/calculator_repository.dart';
import 'package:drinks_calculator/features/calculator/presentation/bloc/calculator_bloc.dart';
import 'package:drinks_calculator/features/calculator/presentation/ui/screens/calculator_screen.dart';
import 'package:drinks_calculator/features/calculator/presentation/ui/screens/comparison_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/widget_test_pump.dart';

class MockCalculatorRepository extends Mock implements CalculatorRepository {}

void main() {
  late MockCalculatorRepository repositoryMock;

  const categoriesIndex = [
    BeverageCategoryIndexEntity(
      categoryId: 'beer',
      titleKey: 'category_beer',
      endpoint: '/v1/beverages/categories/beer',
      order: 1,
    ),
    BeverageCategoryIndexEntity(
      categoryId: 'soda',
      titleKey: 'category_soda',
      endpoint: '/v1/beverages/categories/soda',
      order: 2,
    ),
  ];

  const beerCatalog = BeverageCategoryCatalogEntity(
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
      BeveragePackageEntity(
        id: 'beer_garrafa_600',
        nameKey: 'pkg_beer_garrafa',
        volumeMl: 600,
        iconKey: 'beer_garrafa',
      ),
    ],
  );

  setUp(() async {
    repositoryMock = MockCalculatorRepository();
    await WidgetTestPump.setupGlobalTestDependencies();
  });

  tearDown(() {
    reset(repositoryMock);
  });

  group('CalculatorScreen & ComparisonResultScreen Widget Tests', () {
    testWidgets(
      'deve renderizar abas SDUI, preencher preços, adicionar embalagem livre e navegar para o Ranking',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(categoriesIndex));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<CalculatorBloc>(
              create: (_) => CalculatorBloc(repository: repositoryMock),
              child: const CalculatorScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cerveja'), findsOneWidget);
        expect(find.text('Refrigerante'), findsOneWidget);
        expect(find.text('Litrão 1000 ml'), findsOneWidget);
        expect(find.text('Garrafa 600 ml'), findsOneWidget);
        expect(find.text('Embalagem Livre'), findsOneWidget);

        // Tenta calcular sem preencher nada -> SnackBar de validação
        await tester.tap(find.text('Calcular'));
        await tester.pumpAndSettle();
        expect(
          find.text('Preencha o preço e volume de ao menos 1 bebida para calcular.'),
          findsOneWidget,
        );
        ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
        await tester.pumpAndSettle();

        // Preenche Litrão R$ 8,00 (800 centavos) e Garrafa R$ 6,00 (600 centavos)
        final textFields = find.byType(TextField);
        await tester.enterText(textFields.at(0), '800');
        await tester.pump();
        await tester.enterText(textFields.at(2), '600');
        await tester.pump();

        // Incrementa multiplicador do primeiro card no botão +
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pump();

        // Adiciona um slot extra de Embalagem Livre
        await tester.ensureVisible(find.text('Adicionar embalagem'));
        await tester.tap(find.text('Adicionar embalagem'));
        await tester.pumpAndSettle();
        expect(find.text('Embalagem Livre #2'), findsOneWidget);

        // Remove o slot extra
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Embalagem Livre #2'), findsNothing);

        // Calcula e navega para ComparisonResultScreen
        await tester.tap(find.text('Calcular'));
        await tester.pumpAndSettle();

        expect(find.text('Melhor Custo-Benefício'), findsOneWidget);
        expect(find.text('Mais barato'), findsOneWidget);
        expect(find.text('2ª'), findsOneWidget);

        // Volta via Refazer Cálculo mantendo os dados preenchidos
        await tester.tap(find.text('Refazer Cálculo'));
        await tester.pumpAndSettle();
        expect(find.text('Litrão 1000 ml'), findsOneWidget);

        // Limpa os campos da categoria
        await tester.tap(find.text('Limpar'));
        await tester.pumpAndSettle();
        expect(find.text('Campos da categoria limpos.'), findsOneWidget);
      },
    );

    testWidgets(
      'deve exibir estado de erro isolado na aba Refrigerante e recuperar ao tocar em Tentar novamente',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(categoriesIndex));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'soda',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => Left(TimeoutFailure()));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'soda',
            forceRefresh: true,
          ),
        ).thenAnswer(
          (_) async => const Right(
            BeverageCategoryCatalogEntity(
              categoryId: 'soda',
              titleKey: 'category_soda',
              order: 2,
              allowCustomPackages: true,
              defaultCustomSlots: 1,
              packages: [
                BeveragePackageEntity(
                  id: 'soda_pet_2000',
                  nameKey: 'pkg_soda_pet',
                  volumeMl: 2000,
                  iconKey: 'soda_pet_2000',
                ),
              ],
            ),
          ),
        );

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<CalculatorBloc>(
              create: (_) => CalculatorBloc(repository: repositoryMock),
              child: const CalculatorScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Refrigerante'));
        await tester.pumpAndSettle();

        expect(find.text('Tempo limite excedido. Verifique sua conexão.'), findsOneWidget);
        expect(find.text('Tentar novamente'), findsOneWidget);

        await tester.tap(find.text('Tentar novamente'));
        await tester.pumpAndSettle();

        expect(find.text('Pet 2000 ml'), findsOneWidget);
      },
    );

    testWidgets(
      'deve exibir erro ao falhar no índice de categorias e recuperar ao tocar em Tentar novamente',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var indexAttempts = 0;
        when(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).thenAnswer((_) async {
          indexAttempts += 1;
          if (indexAttempts == 1) {
            return Left(TimeoutFailure());
          }
          return const Right(categoriesIndex);
        });
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: BlocProvider<CalculatorBloc>(
              create: (_) => CalculatorBloc(repository: repositoryMock),
              child: const CalculatorScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tempo limite excedido. Verifique sua conexão.'), findsOneWidget);
        expect(find.text('Tentar novamente'), findsOneWidget);

        await tester.tap(find.text('Tentar novamente'));
        await tester.pumpAndSettle();

        expect(find.text('Cerveja'), findsOneWidget);
        expect(find.text('Litrão 1000 ml'), findsOneWidget);
      },
    );

    testWidgets(
      'ComparisonResultScreen deve capturar imagem PNG ao clicar em Compartilhar Resultado',
      (tester) async {
        Uint8List? capturedBytes;
        String? capturedCaption;

        final args = ComparisonResultArgs(
          categoryTitleKey: 'category_beer',
          ranking: const [
            ComparisonResultItemEntity(
              id: 'beer_litrao_1000',
              nameKey: 'pkg_beer_litrao',
              iconKey: 'beer_litrao',
              volumeMl: 1000,
              multiplier: 1,
              totalPrice: 8.0,
              totalVolumeMl: 1000,
              pricePerMl: 0.008,
              pricePerLiter: 8.0,
              percentageMore: 0.0,
              isCheapest: true,
              rankPosition: 1,
              isCustom: false,
            ),
            ComparisonResultItemEntity(
              id: 'beer_garrafa_600',
              nameKey: 'pkg_beer_garrafa',
              iconKey: 'beer_garrafa',
              volumeMl: 600,
              multiplier: 1,
              totalPrice: 6.0,
              totalVolumeMl: 600,
              pricePerMl: 0.01,
              pricePerLiter: 10.0,
              percentageMore: 25.0,
              isCheapest: false,
              rankPosition: 2,
              isCustom: false,
            ),
          ],
          capturePngBytes: (key) async {
            expect(key.currentContext, isNotNull);
            return Uint8List.fromList(const [137, 80, 78, 71]);
          },
          onSharePngBytes: (bytes, caption) async {
            capturedBytes = bytes;
            capturedCaption = caption;
          },
        );

        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: ComparisonResultScreen(args: args),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mais barato'), findsOneWidget);
        expect(find.text('+25,00%'), findsOneWidget);

        await tester.tap(find.text('Compartilhar Resultado'));
        await tester.pumpAndSettle();

        expect(capturedBytes, isNotNull);
        expect(capturedBytes!.isNotEmpty, isTrue);
        expect(capturedCaption, contains('Cerveja'));
      },
    );

    testWidgets(
      'CA-02 e CA-07: deve transicionar entre categorias SDUI respeitando disableAnimations',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(categoriesIndex));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'soda',
            forceRefresh: false,
          ),
        ).thenAnswer(
          (_) async => const Right(
            BeverageCategoryCatalogEntity(
              categoryId: 'soda',
              titleKey: 'category_soda',
              order: 2,
              allowCustomPackages: true,
              defaultCustomSlots: 1,
              packages: [
                BeveragePackageEntity(
                  id: 'soda_pet_2000',
                  nameKey: 'pkg_soda_pet',
                  volumeMl: 2000,
                  iconKey: 'soda_pet_2000',
                ),
              ],
            ),
          ),
        );

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: WidgetTestPump.buildTestableApp(
              child: BlocProvider<CalculatorBloc>(
                create: (_) => CalculatorBloc(repository: repositoryMock),
                child: const CalculatorScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Litrão 1000 ml'), findsOneWidget);

        await tester.tap(find.text('Refrigerante'));
        await tester.pumpAndSettle();

        expect(find.text('Pet 2000 ml'), findsOneWidget);
        expect(find.text('Litrão 1000 ml'), findsNothing);
      },
    );

    testWidgets(
      'CA-04 e CA-07: ComparisonResultScreen deve capturar PNG mesmo durante a entrada escalonada e com disableAnimations',
      (tester) async {
        Uint8List? capturedBytes;

        final args = ComparisonResultArgs(
          categoryTitleKey: 'category_beer',
          ranking: const [
            ComparisonResultItemEntity(
              id: 'beer_litrao_1000',
              nameKey: 'pkg_beer_litrao',
              iconKey: 'beer_litrao',
              volumeMl: 1000,
              multiplier: 1,
              totalPrice: 8.0,
              totalVolumeMl: 1000,
              pricePerMl: 0.008,
              pricePerLiter: 8.0,
              percentageMore: 0.0,
              isCheapest: true,
              rankPosition: 1,
              isCustom: false,
            ),
            ComparisonResultItemEntity(
              id: 'beer_garrafa_600',
              nameKey: 'pkg_beer_garrafa',
              iconKey: 'beer_garrafa',
              volumeMl: 600,
              multiplier: 1,
              totalPrice: 6.0,
              totalVolumeMl: 600,
              pricePerMl: 0.01,
              pricePerLiter: 10.0,
              percentageMore: 25.0,
              isCheapest: false,
              rankPosition: 2,
              isCustom: false,
            ),
          ],
          capturePngBytes: (key) async {
            expect(key.currentContext, isNotNull);
            return Uint8List.fromList(const [137, 80, 78, 71]);
          },
          onSharePngBytes: (bytes, caption) async {
            capturedBytes = bytes;
          },
        );

        // Dispara compartilhamento logo no início da animação de entrada (50ms < 380ms)
        await tester.pumpWidget(
          WidgetTestPump.buildTestableApp(
            child: ComparisonResultScreen(args: args),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.text('Compartilhar Resultado'));
        await tester.pumpAndSettle();

        expect(capturedBytes, isNotNull);
        expect(capturedBytes!.isNotEmpty, isTrue);

        // Valida abertura com disableAnimations: true
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: WidgetTestPump.buildTestableApp(
              child: ComparisonResultScreen(args: args),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mais barato'), findsOneWidget);
        expect(find.text('+25,00%'), findsOneWidget);
      },
    );
  });
}

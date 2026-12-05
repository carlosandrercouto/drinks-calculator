import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:drinks_calculator/core/enums/error_state_type_enum.dart';
import 'package:drinks_calculator/core/errors/timeout_failure.dart';
import 'package:drinks_calculator/features/calculator/domain/entities/entities_export.dart';
import 'package:drinks_calculator/features/calculator/domain/repositories/calculator_repository.dart';
import 'package:drinks_calculator/features/calculator/presentation/bloc/calculator_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

class MockCalculatorRepository extends Mock implements CalculatorRepository {}

void main() {
  late MockCalculatorRepository repositoryMock;

  const indexCategories = [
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

  setUp(() {
    repositoryMock = MockCalculatorRepository();
  });

  tearDown(() {
    reset(repositoryMock);
  });

  group('CalculatorBloc', () {
    blocTest<CalculatorBloc, CalculatorState>(
      'deve inicializar categorias e carregar a primeira aba com 1 slot customizado fixo',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(indexCategories));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) => bloc.add(const InitializeCalculatorEvent()),
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
      ],
      verify: (bloc) {
        verify(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).called(1);
        verify(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).called(1);
        verifyNoMoreInteractions(repositoryMock);

        final lastState = bloc.state as CalculatorLoadedState;
        expect(lastState.data.selectedCategoryId, 'beer');
        expect(lastState.data.selectedInputs.length, 3);
        expect(lastState.data.selectedInputs.last.isCustom, isTrue);
        expect(lastState.data.selectedInputs.last.isRemovable, isFalse);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'deve emitir CalculatorIndexErrorState sem fallback estático quando falhar ao buscar índice de categorias',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => Left(TimeoutFailure()));
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) => bloc.add(const InitializeCalculatorEvent()),
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorIndexErrorState>(),
      ],
      verify: (bloc) {
        verify(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).called(1);
        verifyNever(
          () => repositoryMock.getCategoryCatalog(
            categoryId: any(named: 'categoryId'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        );
        verifyNoMoreInteractions(repositoryMock);

        final lastState = bloc.state as CalculatorIndexErrorState;
        expect(lastState.errorStateType, ErrorStateType.timeout);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'deve emitir CalculatorLoadedState com lista vazia sem RangeError quando o índice retornar vazio',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right([]));
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) => bloc.add(const InitializeCalculatorEvent()),
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorLoadedState>(),
      ],
      verify: (bloc) {
        verify(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).called(1);
        verifyNoMoreInteractions(repositoryMock);

        final lastState = bloc.state as CalculatorLoadedState;
        expect(lastState.data.categories, isEmpty);
        expect(lastState.data.selectedCategoryId, isEmpty);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'deve isolar falha na aba soda sem afetar os dados já carregados em beer',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(indexCategories));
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
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) async {
        bloc.add(const InitializeCalculatorEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SelectCategoryTabEvent(categoryId: 'soda'));
      },
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
      ],
      verify: (bloc) {
        final lastState = bloc.state as CalculatorLoadedState;
        expect(lastState.data.selectedCategoryId, 'soda');
        expect(lastState.data.selectedCategoryError, ErrorStateType.timeout);
        expect(lastState.data.categoryInputs['beer'], isNotEmpty);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'deve editar preço, multiplicador, slots customizados, calcular ranking e limpar aba',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(indexCategories));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) async {
        bloc.add(const InitializeCalculatorEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const CalculateCategoryBestValueEvent(categoryId: 'beer'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const UpdatePackagePriceEvent(
            categoryId: 'beer',
            itemId: 'beer_litrao_1000',
            price: 8.0,
          ),
        );
        bloc.add(
          const UpdatePackageMultiplierEvent(
            categoryId: 'beer',
            itemId: 'beer_garrafa_600',
            multiplier: 6,
          ),
        );
        bloc.add(
          const UpdatePackagePriceEvent(
            categoryId: 'beer',
            itemId: 'beer_garrafa_600',
            price: 36.0,
          ),
        );
        bloc.add(const AddCustomPackageSlotEvent(categoryId: 'beer'));
        bloc.add(
          const UpdateCustomPackageVolumeEvent(
            categoryId: 'beer',
            itemId: 'beer_custom_fixed_0',
            volumeMl: 500,
          ),
        );
        bloc.add(
          const UpdatePackagePriceEvent(
            categoryId: 'beer',
            itemId: 'beer_custom_fixed_0',
            price: 6.0,
          ),
        );
        bloc.add(
          const RemoveCustomPackageSlotEvent(
            categoryId: 'beer',
            itemId: 'beer_custom_extra_2',
          ),
        );
        bloc.add(const CalculateCategoryBestValueEvent(categoryId: 'beer'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ClearCategoryInputsEvent(categoryId: 'beer'));
      },
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorValidationWarningState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorResultReadyState>(),
        isA<CalculatorFieldsClearedState>(),
        isA<CalculatorLoadedState>(),
      ],
      verify: (bloc) {
        final lastState = bloc.state as CalculatorLoadedState;
        expect(
          lastState.data.selectedInputs.every((e) => e.price == 0.0 && e.multiplier == 1),
          isTrue,
        );
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'deve recarregar categoria com forceRefresh ao disparar RetryLoadCategoryEvent',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(indexCategories));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => Left(TimeoutFailure()));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: true,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) async {
        bloc.add(const InitializeCalculatorEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const RetryLoadCategoryEvent(categoryId: 'beer'));
      },
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
      ],
      verify: (bloc) {
        verify(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).called(1);
        verify(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).called(1);
        verify(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: true,
          ),
        ).called(1);
        verifyNoMoreInteractions(repositoryMock);
        final lastState = bloc.state as CalculatorLoadedState;
        expect(lastState.data.selectedInputs, isNotEmpty);
      },
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'deve disparar inicialização ao receber RetryLoadCategoryEvent com categorias vazias',
      build: () {
        when(
          () => repositoryMock.getCategoriesIndex(forceRefresh: false),
        ).thenAnswer((_) async => const Right(indexCategories));
        when(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).thenAnswer((_) async => const Right(beerCatalog));
        return CalculatorBloc(repository: repositoryMock);
      },
      act: (bloc) => bloc.add(const RetryLoadCategoryEvent(categoryId: '')),
      expect: () => [
        isA<CalculatorLoadingState>(),
        isA<CalculatorLoadedState>(),
        isA<CalculatorLoadedState>(),
      ],
      verify: (bloc) {
        verify(() => repositoryMock.getCategoriesIndex(forceRefresh: false)).called(1);
        verify(
          () => repositoryMock.getCategoryCatalog(
            categoryId: 'beer',
            forceRefresh: false,
          ),
        ).called(1);
        verifyNoMoreInteractions(repositoryMock);
      },
    );

    test('deve validar props dos eventos da Calculadora', () {
      HelpersTestUtils.testObjectEquality<SelectCategoryTabEvent>(
        baseObject: const SelectCategoryTabEvent(categoryId: 'beer'),
        equalObject: const SelectCategoryTabEvent(categoryId: 'beer'),
        differentObject: const SelectCategoryTabEvent(categoryId: 'soda'),
      );
      HelpersTestUtils.testObjectEquality<RetryLoadCategoryEvent>(
        baseObject: const RetryLoadCategoryEvent(categoryId: 'beer'),
        equalObject: const RetryLoadCategoryEvent(categoryId: 'beer'),
        differentObject: const RetryLoadCategoryEvent(categoryId: 'juice'),
      );
      HelpersTestUtils.testObjectEquality<UpdatePackagePriceEvent>(
        baseObject: const UpdatePackagePriceEvent(
          categoryId: 'beer',
          itemId: 'a',
          price: 5.0,
        ),
        equalObject: const UpdatePackagePriceEvent(
          categoryId: 'beer',
          itemId: 'a',
          price: 5.0,
        ),
        differentObject: const UpdatePackagePriceEvent(
          categoryId: 'beer',
          itemId: 'a',
          price: 9.0,
        ),
      );
      HelpersTestUtils.testObjectEquality<UpdatePackageMultiplierEvent>(
        baseObject: const UpdatePackageMultiplierEvent(
          categoryId: 'beer',
          itemId: 'a',
          multiplier: 6,
        ),
        equalObject: const UpdatePackageMultiplierEvent(
          categoryId: 'beer',
          itemId: 'a',
          multiplier: 6,
        ),
        differentObject: const UpdatePackageMultiplierEvent(
          categoryId: 'beer',
          itemId: 'a',
          multiplier: 12,
        ),
      );
      HelpersTestUtils.testObjectEquality<UpdateCustomPackageVolumeEvent>(
        baseObject: const UpdateCustomPackageVolumeEvent(
          categoryId: 'beer',
          itemId: 'c1',
          volumeMl: 500,
        ),
        equalObject: const UpdateCustomPackageVolumeEvent(
          categoryId: 'beer',
          itemId: 'c1',
          volumeMl: 500,
        ),
        differentObject: const UpdateCustomPackageVolumeEvent(
          categoryId: 'beer',
          itemId: 'c1',
          volumeMl: 750,
        ),
      );
      HelpersTestUtils.testObjectEquality<AddCustomPackageSlotEvent>(
        baseObject: const AddCustomPackageSlotEvent(categoryId: 'beer'),
        equalObject: const AddCustomPackageSlotEvent(categoryId: 'beer'),
        differentObject: const AddCustomPackageSlotEvent(categoryId: 'soda'),
      );
      HelpersTestUtils.testObjectEquality<RemoveCustomPackageSlotEvent>(
        baseObject: const RemoveCustomPackageSlotEvent(
          categoryId: 'beer',
          itemId: 'c2',
        ),
        equalObject: const RemoveCustomPackageSlotEvent(
          categoryId: 'beer',
          itemId: 'c2',
        ),
        differentObject: const RemoveCustomPackageSlotEvent(
          categoryId: 'beer',
          itemId: 'c3',
        ),
      );
      HelpersTestUtils.testObjectEquality<ClearCategoryInputsEvent>(
        baseObject: const ClearCategoryInputsEvent(categoryId: 'beer'),
        equalObject: const ClearCategoryInputsEvent(categoryId: 'beer'),
        differentObject: const ClearCategoryInputsEvent(categoryId: 'soda'),
      );
      HelpersTestUtils.testObjectEquality<CalculateCategoryBestValueEvent>(
        baseObject: const CalculateCategoryBestValueEvent(categoryId: 'beer'),
        equalObject: const CalculateCategoryBestValueEvent(categoryId: 'beer'),
        differentObject: const CalculateCategoryBestValueEvent(categoryId: 'soda'),
      );
    });
  });
}

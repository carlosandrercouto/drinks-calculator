# Moldes de teste (`flutter_template` — M1 a M8)

Moldes adaptados ao padrão real de `flutter_template` (`dartz` `Either<Failure?, T>`, `flutter_bloc`, `mocktail`, `bloc_test`, `test/mock_utils/` e `HelpersTestUtils`). Imports sempre via `package:flutter_template/...`.

## M1 · UseCase (`Right` e `Left`)

```dart
// test/features/<feature>/domain/usecases/<nome>_usecase_test.dart
import 'package:dartz/dartz.dart';
import 'package:flutter_template/core/usecases/usecase.dart';
import 'package:flutter_template/features/<feature>/domain/entities/<entity>.dart';
import 'package:flutter_template/features/<feature>/domain/repositories/<feature>_repository.dart';
import 'package:flutter_template/features/<feature>/domain/usecases/<nome>_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockExampleRepository extends Mock implements ExampleRepository {}

void main() {
  late MockExampleRepository mockRepository;
  late ExampleUseCase usecase;

  setUp(() {
    mockRepository = MockExampleRepository();
    usecase = ExampleUseCase(repository: mockRepository);
  });

  tearDown(() {
    reset(mockRepository);
  });

  group('ExampleUseCase', () {
    test('Deve retornar sucesso', () async {
      // Arrange
      const tEntity = ExampleEntity(id: '1', name: 'Teste');
      when(() => mockRepository.fetchData())
          .thenAnswer((_) async => const Right(tEntity));

      // Act
      final result = await usecase(NoParams());

      // Assert
      verify(() => mockRepository.fetchData()).called(1);
      verifyNoMoreInteractions(mockRepository);
      result.fold(
        (leftFailure) => fail('Deveria ser Right'),
        (rightResult) => expect(rightResult, equals(tEntity)),
      );
    });

    test('Deve retornar erro', () async {
      // Arrange
      when(() => mockRepository.fetchData())
          .thenAnswer((_) async => const Left(null));

      // Act
      final result = await usecase(NoParams());

      // Assert
      verify(() => mockRepository.fetchData()).called(1);
      verifyNoMoreInteractions(mockRepository);
      result.fold(
        (leftFailure) => expect(leftFailure, isNull),
        (rightResult) => fail('Deveria ser Left'),
      );
    });
  });
}
```

## M2 · DataSource (5 cenários obrigatórios com `ApiServiceMock`)

```dart
// test/features/<feature>/data/datasources/<feature>_datasource_test.dart
import 'package:flutter_template/core/entities/api_response.dart';
import 'package:flutter_template/core/enums/api_response_status_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/core/services/apis/api_endpoints.dart';
import 'package:flutter_template/features/<feature>/data/datasources/<feature>_datasource.dart';
import 'package:flutter_template/features/<feature>/domain/entities/entities_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/api_service_mock.dart';
import '../../../../mock_utils/firebase_crashlytics_mock.dart';

void main() {
  late FirebaseCrashlyticsMock firebaseCrashlyticsMock;
  late ApiServiceMock apiServiceMock;
  late ExampleDatasource datasource;

  setUp(() {
    firebaseCrashlyticsMock = FirebaseCrashlyticsMock();
    apiServiceMock = ApiServiceMock();
    datasource = ExampleDatasource(
      apiService: apiServiceMock,
      firebaseCrashlytics: firebaseCrashlyticsMock,
    );
  });

  tearDown(() {
    reset(apiServiceMock);
    reset(firebaseCrashlyticsMock);
  });

  group('ExampleDatasource', () {
    test('deve retornar ExampleEntity quando sucesso com map valido', () async {
      apiServiceMock.setupCall(
        ApiResponse(
          status: ApiResponseStatus.success,
          result: {'id': '1', 'name': 'Exemplo'},
        ),
      );

      final result = await datasource.fetchData();

      verify(
        () => apiServiceMock.call(
          endpoint: ApiEndpoints.seuEndpoint.url,
          request: any(named: 'request'),
          currentStackTrace: any(named: 'currentStackTrace'),
          devLog: any(named: 'devLog'),
          apiRequestTimeout: any(named: 'apiRequestTimeout'),
          useIsolateForDecode: any(named: 'useIsolateForDecode'),
        ),
      ).called(1);

      result.fold(
        (leftFailure) => fail('Deveria ser Right'),
        (rightResult) => expect(rightResult, isA<ExampleEntity>()),
      );
    });

    test('deve retornar Left com nulo quando der erro de parser', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.success, result: null),
      );
      firebaseCrashlyticsMock.setupDefaults(firebaseCrashlyticsMock);

      final result = await datasource.fetchData();

      verify(() => firebaseCrashlyticsMock.recordError(any(), any())).called(1);
      result.fold(
        (leftFailure) => expect(leftFailure, isNull),
        (rightResult) => fail('Deveria ser Left'),
      );
    });

    test('deve retornar TimeoutFailure quando status for errorTimeout', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.errorTimeout),
      );

      final result = await datasource.fetchData();

      result.fold(
        (leftFailure) => expect(leftFailure, isA<TimeoutFailure>()),
        (rightResult) => fail('Deveria ser Left'),
      );
    });

    test('deve retornar SessionExpiredFailure quando status for errorSessionExpired', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.errorSessionExpired),
      );

      final result = await datasource.fetchData();

      result.fold(
        (leftFailure) => expect(leftFailure, isA<SessionExpiredFailure>()),
        (rightResult) => fail('Deveria ser Left'),
      );
    });

    test('deve retornar Left com nulo quando for erro generico', () async {
      apiServiceMock.setupCall(
        ApiResponse(status: ApiResponseStatus.errorGeneric),
      );

      final result = await datasource.fetchData();

      result.fold(
        (leftFailure) => expect(leftFailure, isNull),
        (rightResult) => fail('Deveria ser Left'),
      );
    });
  });
}
```

## M3 · Model (`fromMap`) e Entity (`Check type` + `HelpersTestUtils.testObjectEquality`)

```dart
// test/features/<feature>/data/models/<nome>_model_test.dart
import 'package:flutter_template/features/<feature>/data/models/<nome>_model.dart';
import 'package:flutter_template/features/<feature>/domain/entities/<entity>.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../core/helpers/helpers_test_utils.dart';

void main() {
  late ExampleModel model;

  const mockMap = <String, dynamic>{
    'id': '123',
    'name': 'Mapeado',
  };

  setUpAll(() {
    model = ExampleModel.fromMap(map: mockMap);
  });

  group('ExampleModel', () {
    test('Check type and if not null', () {
      expect(model, isA<ExampleEntity>());
      expect(model.id, isA<String>());
      expect(model.name, isA<String>());
      expect(model.props, isA<List>());
    });

    test('Check returned data', () {
      expect(model.id, equals('123'));
      expect(model.name, equals('Mapeado'));
    });

    test('deve validar igualdade de valor Equatable', () {
      HelpersTestUtils.testObjectEquality(
        baseObject: model,
        equalObject: ExampleModel.fromMap(map: mockMap),
        differentObject: ExampleModel.fromMap(map: const {'id': '999', 'name': 'Outro'}),
      );
    });
  });
}
```

```dart
// test/features/<feature>/domain/entities/<entity>_test.dart
import 'package:flutter_template/features/<feature>/domain/entities/<entity>.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ExampleEntity entity;

  setUpAll(() {
    entity = const ExampleEntity(id: '1', name: 'Teste');
  });

  group('ExampleEntity', () {
    test('Check type', () {
      expect(entity, isA<ExampleEntity>());
      expect(entity.id, isA<String>());
      expect(entity.name, isA<String>());
      expect(entity.props, isA<List>());
    });
  });
}
```

## M4 · BLoC (`blocTest` com `isA` no `expect` e inspeção no `verify`)

```dart
// test/features/<feature>/presentation/bloc/<feature>_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_template/core/enums/error_state_type_enum.dart';
import 'package:flutter_template/core/errors/errors_export.dart';
import 'package:flutter_template/features/<feature>/domain/entities/entities_export.dart';
import 'package:flutter_template/features/<feature>/domain/repositories/<feature>_repository.dart';
import 'package:flutter_template/features/<feature>/presentation/bloc/<feature>_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockExampleRepository extends Mock implements ExampleRepository {}

void main() {
  late MockExampleRepository mockRepository;

  setUp(() {
    mockRepository = MockExampleRepository();
  });

  tearDown(() {
    reset(mockRepository);
  });

  group('ExampleBloc', () {
    const tData = ExampleEntity(id: '1', name: 'Teste');

    test('estado inicial deve ser ExampleInitialState', () {
      final bloc = ExampleBloc(repository: mockRepository);
      expect(bloc.state, isA<ExampleInitialState>());
      bloc.close();
    });

    blocTest<ExampleBloc, ExampleState>(
      'deve emitir [LoadingExampleState, LoadedExampleState] com sucesso',
      build: () {
        when(() => mockRepository.fetchData())
            .thenAnswer((_) async => const Right(tData));
        return ExampleBloc(repository: mockRepository);
      },
      act: (bloc) => bloc.add(const LoadExampleEvent()),
      expect: () => [
        isA<LoadingExampleState>(),
        isA<LoadedExampleState>(),
      ],
      verify: (bloc) {
        verify(() => mockRepository.fetchData()).called(1);
        verifyNoMoreInteractions(mockRepository);

        final lastState = bloc.state as LoadedExampleState;
        expect(lastState.data, equals(tData));
      },
    );

    blocTest<ExampleBloc, ExampleState>(
      'deve emitir [LoadingExampleState, ErrorExampleState] ao receber TimeoutFailure',
      build: () {
        when(() => mockRepository.fetchData())
            .thenAnswer((_) async => Left(TimeoutFailure()));
        return ExampleBloc(repository: mockRepository);
      },
      act: (bloc) => bloc.add(const LoadExampleEvent()),
      expect: () => [
        isA<LoadingExampleState>(),
        isA<ErrorExampleState>(),
      ],
      verify: (bloc) {
        verify(() => mockRepository.fetchData()).called(1);
        verifyNoMoreInteractions(mockRepository);

        final lastState = bloc.state as ErrorExampleState;
        expect(lastState.errorStateType, equals(ErrorStateType.timeout));
      },
    );
  });
}
```

## M5 · Screen / Widget (renderização, tema do projeto, interação e navegação)

```dart
// test/features/<feature>/presentation/ui/screens/<feature>_screen_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_template/core/enums/app_theme_type_enum.dart';
import 'package:flutter_template/core/routes/routes_list.dart';
import 'package:flutter_template/core/ui/constants/app_themes.dart';
import 'package:flutter_template/features/<feature>/presentation/bloc/<feature>_bloc.dart';
import 'package:flutter_template/features/<feature>/presentation/ui/screens/<feature>_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockExampleBloc extends MockBloc<ExampleEvent, ExampleState> implements ExampleBloc {}

void main() {
  late MockExampleBloc mockBloc;

  setUp(() {
    mockBloc = MockExampleBloc();
  });

  tearDown(() {
    mockBloc.close();
  });

  Widget makeTestableWidget(Widget child) {
    return MaterialApp(
      theme: appThemeData[AppThemeType.MonLight],
      routes: {
        RoutesList.ClientsScreen.routeName: (_) => const Scaffold(body: Text('Clients')),
      },
      home: BlocProvider<ExampleBloc>.value(
        value: mockBloc,
        child: child,
      ),
    );
  }

  testWidgets('deve exibir loading quando estado for LoadingExampleState', (tester) async {
    when(() => mockBloc.state).thenReturn(LoadingExampleState());

    await tester.pumpWidget(makeTestableWidget(const ExampleScreen()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
```

## M6 · Integração (quando existir `test/integration_tests/` ou `integration_test/`)

Se criar testes de fluxo completo com `GetIt.I`, isole-os em `test/integration_tests/` (ou `integration_test/`), resetando `GetIt.I.reset()` no `setUp`/`tearDown` e substituindo apenas `ApiService` / `FirebaseAuthHelper` por mocks de `test/mock_utils/`.

## M7 · Regra com tempo (clock injetável, nunca `DateTime.now()` implícito)

```dart
class DateValidator {
  final DateTime Function() now;
  const DateValidator({this.now = DateTime.now});

  bool isExpired(DateTime end) => end.isBefore(now());
}
```

## M8 · Injeção de Dependência (`GetIt` em `lib/main.dart`)

Ao testar dependências globais (`SharedPreferencesService`, `AppLocalizations`, `LocaleProvider`, `ThemeProvider`), lembre-se de resetar `GetIt.instance.reset()` no `tearDown` e chamar `HelpersTestUtils.setupFirebaseMocks()` quando o fluxo envolver Firebase.

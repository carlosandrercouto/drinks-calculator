# Mocktail no `flutter_template`: mocks centralizados e regras

`mocktail: ^1.0.5` já está configurado no `pubspec.yaml`.

## Mocks centralizados já disponíveis em `test/`

Antes de criar um mock novo para infraestrutura, reutilize os existentes:
- `test/mock_utils/api_service_mock.dart` (`ApiServiceMock` com `setupCall(ApiResponse)` e registro automático de `FakeApiRequest`/`FakeStackTrace`).
- `test/mock_utils/firebase_crashlytics_mock.dart` (`FirebaseCrashlyticsMock` com `setupDefaults(...)`).
- `test/mock_utils/firebase_auth_helper_mock.dart` (`FirebaseAuthHelperMock`).
- `test/core/helpers/helpers_test_utils.dart` (`HelpersTestUtils.setupFirebaseMocks()` e `HelpersTestUtils.testObjectEquality<T extends Equatable>(...)`).

## O essencial

```dart
class MockHomeRepository extends Mock implements HomeRepository {}
class MockHomeBloc extends MockBloc<HomeEvent, HomeState> implements HomeBloc {}

when(() => repository.getHomeTransactonsData())
    .thenAnswer((_) async => const Right(tHomeData));        // async Future
verify(() => repository.getHomeTransactonsData()).called(1); // verificação exata
verifyNoMoreInteractions(repository);                        // limpeza estrita
registerFallbackValue(FakeMyParams());                       // no setUpAll para any() custom
```

## Regras do projeto (`.agents/rules/unittests.md`)

- **UseCase:** mocke a interface abstrata do `Repository` (`HomeRepository`, `LoginRepository`, `ClientsRepository`).
- **DataSource:** injete `ApiServiceMock` + `FirebaseCrashlyticsMock` (ou `FirebaseAuthHelperMock` no caso de auth).
- **BLoC:** configure `when(...)` dentro do `build:` de cada `blocTest` e retorne uma nova instância do BLoC.
- **Limpeza:** sempre use `reset(mock)` no `tearDown()`, nunca no `setUp()`.
- **Entities e Models:** nunca mocke; instancie objetos reais ou construa via `Model.fromMap(map: ...)` com fixtures `Map<String, dynamic>`.
- **Parâmetro nomeado:** use `any(named: 'endpoint')`, `any(named: 'request')`, etc.
- **Retornos `Future`/`Stream`:** use sempre `thenAnswer((_) async => ...)`, nunca `thenReturn` em `Future`.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_template/core/services/secure_storage_service/secure_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late SecureStorageService secureStorageService;
  late MockFlutterSecureStorage mockFlutterSecureStorage;

  setUp(() {
    mockFlutterSecureStorage = MockFlutterSecureStorage();
    secureStorageService = SecureStorageService(
      secureStorage: mockFlutterSecureStorage,
    );
  });

  tearDown(() {
    reset(mockFlutterSecureStorage);
  });

  group('SecureStorageService', () {
    const tKey = SecureStorageServiceKeys.userToken;
    const tValue = 'test-token';

    test(
      'deve chamar write no FlutterSecureStorage quando saveData for chamado',
      () async {
        // Arrange
        when(
          () => mockFlutterSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});

        // Act
        await secureStorageService.saveData(key: tKey, value: tValue);

        // Assert
        verify(
          () =>
              mockFlutterSecureStorage.write(key: tKey.keyName, value: tValue),
        ).called(1);
        verifyNoMoreInteractions(mockFlutterSecureStorage);
      },
    );

    test(
      'deve chamar read no FlutterSecureStorage e retornar dado quando getData for chamado',
      () async {
        // Arrange
        when(
          () => mockFlutterSecureStorage.read(key: any(named: 'key')),
        ).thenAnswer((_) async => tValue);

        // Act
        final result = await secureStorageService.getData(key: tKey);

        // Assert
        expect(result, tValue);
        verify(
          () => mockFlutterSecureStorage.read(key: tKey.keyName),
        ).called(1);
        verifyNoMoreInteractions(mockFlutterSecureStorage);
      },
    );

    test(
      'deve chamar delete no FlutterSecureStorage quando deleteData for chamado',
      () async {
        // Arrange
        when(
          () => mockFlutterSecureStorage.delete(key: any(named: 'key')),
        ).thenAnswer((_) async {});

        // Act
        await secureStorageService.deleteData(key: tKey);

        // Assert
        verify(
          () => mockFlutterSecureStorage.delete(key: tKey.keyName),
        ).called(1);
        verifyNoMoreInteractions(mockFlutterSecureStorage);
      },
    );
  });
}

import 'package:drinks_calculator/core/services/shared_preferences_service/shared_preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  late SharedPreferencesService sharedPreferencesService;
  late MockSharedPreferences mockSharedPreferences;

  setUp(() async {
    mockSharedPreferences = MockSharedPreferences();
    sharedPreferencesService = SharedPreferencesService();
    await sharedPreferencesService.init(
      sharedPreferences: mockSharedPreferences,
    );
  });

  tearDown(() {
    reset(mockSharedPreferences);
  });

  group('SharedPreferencesService Save', () {
    const tKey = SharedPreferencesServiceKeys.currentLanguage;

    test('saveBoolValue deve chamar setBool e retornar true', () async {
      when(
        () => mockSharedPreferences.setBool(any(), any()),
      ).thenAnswer((_) async => true);
      final result = await sharedPreferencesService.saveBoolValue(
        key: tKey,
        value: true,
      );
      expect(result, isTrue);
      verify(() => mockSharedPreferences.setBool(tKey.keyName, true)).called(1);
    });

    test('saveDoubleValue deve chamar setDouble e retornar true', () async {
      when(
        () => mockSharedPreferences.setDouble(any(), any()),
      ).thenAnswer((_) async => true);
      final result = await sharedPreferencesService.saveDoubleValue(
        key: tKey,
        value: 1.5,
      );
      expect(result, isTrue);
      verify(
        () => mockSharedPreferences.setDouble(tKey.keyName, 1.5),
      ).called(1);
    });

    test('saveIntValue deve chamar setInt e retornar true', () async {
      when(
        () => mockSharedPreferences.setInt(any(), any()),
      ).thenAnswer((_) async => true);
      final result = await sharedPreferencesService.saveIntValue(
        key: tKey,
        value: 42,
      );
      expect(result, isTrue);
      verify(() => mockSharedPreferences.setInt(tKey.keyName, 42)).called(1);
    });

    test(
      'saveListStringValue deve chamar setStringList e retornar true',
      () async {
        when(
          () => mockSharedPreferences.setStringList(any(), any()),
        ).thenAnswer((_) async => true);
        final result = await sharedPreferencesService.saveListStringValue(
          key: tKey,
          value: ['test'],
        );
        expect(result, isTrue);
        verify(
          () => mockSharedPreferences.setStringList(tKey.keyName, ['test']),
        ).called(1);
      },
    );

    test('saveStringValue deve chamar setString e retornar true', () async {
      when(
        () => mockSharedPreferences.setString(any(), any()),
      ).thenAnswer((_) async => true);
      final result = await sharedPreferencesService.saveStringValue(
        key: tKey,
        value: 'test',
      );
      expect(result, isTrue);
      verify(
        () => mockSharedPreferences.setString(tKey.keyName, 'test'),
      ).called(1);
    });
  });

  group('SharedPreferencesService Get', () {
    const tKey = SharedPreferencesServiceKeys.currentLanguage;

    test('getBoolValue deve chamar getBool e retornar valor correto', () {
      when(() => mockSharedPreferences.getBool(any())).thenReturn(true);
      final result = sharedPreferencesService.getBoolValue(key: tKey);
      expect(result, isTrue);
      verify(() => mockSharedPreferences.getBool(tKey.keyName)).called(1);
    });

    test('getDoubleValue deve chamar getDouble e retornar valor correto', () {
      when(() => mockSharedPreferences.getDouble(any())).thenReturn(1.5);
      final result = sharedPreferencesService.getDoubleValue(key: tKey);
      expect(result, 1.5);
      verify(() => mockSharedPreferences.getDouble(tKey.keyName)).called(1);
    });

    test('getIntValue deve chamar getInt e retornar valor correto', () {
      when(() => mockSharedPreferences.getInt(any())).thenReturn(42);
      final result = sharedPreferencesService.getIntValue(key: tKey);
      expect(result, 42);
      verify(() => mockSharedPreferences.getInt(tKey.keyName)).called(1);
    });

    test(
      'getListStringValue deve chamar getStringList e retornar valor correto',
      () {
        when(
          () => mockSharedPreferences.getStringList(any()),
        ).thenReturn(['test']);
        final result = sharedPreferencesService.getListStringValue(key: tKey);
        expect(result, ['test']);
        verify(
          () => mockSharedPreferences.getStringList(tKey.keyName),
        ).called(1);
      },
    );

    test('getStringValue deve chamar getString e retornar valor correto', () {
      when(() => mockSharedPreferences.getString(any())).thenReturn('test');
      final result = sharedPreferencesService.getStringValue(key: tKey);
      expect(result, 'test');
      verify(() => mockSharedPreferences.getString(tKey.keyName)).called(1);
    });
  });

  group('SharedPreferencesService Remove and Clear', () {
    const tKey = SharedPreferencesServiceKeys.currentLanguage;

    test('removeKeyAndValue deve chamar remove e retornar true', () async {
      when(
        () => mockSharedPreferences.remove(any()),
      ).thenAnswer((_) async => true);
      final result = await sharedPreferencesService.removeKeyAndValue(
        key: tKey,
      );
      expect(result, isTrue);
      verify(() => mockSharedPreferences.remove(tKey.keyName)).called(1);
    });

    test('cleanValues deve chamar clear e retornar true', () async {
      when(() => mockSharedPreferences.clear()).thenAnswer((_) async => true);
      final result = await sharedPreferencesService.cleanValues();
      expect(result, isTrue);
      verify(() => mockSharedPreferences.clear()).called(1);
    });
  });
}

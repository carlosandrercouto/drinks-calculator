import 'dart:convert';

import 'package:drinks_calculator/core/services/shared_preferences_service/shared_preferences_service.dart';
import 'package:drinks_calculator/features/table_counter/data/datasources/table_counter_datasource.dart';
import 'package:drinks_calculator/features/table_counter/domain/entities/table_counter_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mock_utils/firebase_crashlytics_mock.dart';
import '../../../../mock_utils/widget_test_pump.dart';

void main() {
  late SharedPreferencesServiceMock prefsMock;
  late FirebaseCrashlyticsMock crashlyticsMock;
  late TableCounterDatasource datasource;

  setUpAll(() {
    registerFallbackValue(SharedPreferencesServiceKeys.tableCounterState);
  });

  setUp(() {
    prefsMock = SharedPreferencesServiceMock();
    crashlyticsMock = FirebaseCrashlyticsMock();
    crashlyticsMock.setupDefaults(crashlyticsMock);
    datasource = TableCounterDatasource(
      sharedPreferencesService: prefsMock,
      firebaseCrashlytics: crashlyticsMock,
    );
  });

  tearDown(() {
    reset(prefsMock);
    reset(crashlyticsMock);
  });

  group('TableCounterDatasource', () {
    test('loadTableCounter deve retornar estado padrão quando não houver valor salvo', () async {
      when(
        () => prefsMock.getStringValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
        ),
      ).thenReturn(null);

      final result = await datasource.loadTableCounter();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Esperava Right'),
        (entity) {
          expect(entity.billTotal, 0.0);
          expect(entity.peopleCount, 1);
          expect(entity.serviceFeePercent, 10.0);
        },
      );
    });

    test('loadTableCounter deve restaurar JSON salvo com sucesso e tratar JSON legado sem billTotal', () async {
      when(
        () => prefsMock.getStringValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
        ),
      ).thenReturn(
        jsonEncode({
          'billTotal': 450.0,
          'peopleCount': 4,
          'serviceFeePercent': 10.0,
        }),
      );

      final result = await datasource.loadTableCounter();

      result.fold(
        (_) => fail('Esperava Right'),
        (entity) {
          expect(entity.billTotal, 450.0);
          expect(entity.peopleCount, 4);
          expect(entity.serviceFeePercent, 10.0);
        },
      );

      when(
        () => prefsMock.getStringValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
        ),
      ).thenReturn(
        jsonEncode({
          'count': 8,
          'unitPrice': 9.0,
          'peopleCount': 3,
          'serviceFeePercent': 10.0,
        }),
      );

      final legacyResult = await datasource.loadTableCounter();
      legacyResult.fold(
        (_) => fail('Esperava Right'),
        (entity) {
          expect(entity.billTotal, 0.0);
          expect(entity.peopleCount, 3);
        },
      );
    });

    test('loadTableCounter com JSON inválido deve registrar Crashlytics e retornar Left(null)', () async {
      when(
        () => prefsMock.getStringValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
        ),
      ).thenReturn('{invalid_json');

      final result = await datasource.loadTableCounter();

      expect(result.isLeft(), isTrue);
      verify(() => crashlyticsMock.recordError(any(), any())).called(1);
    });

    test('saveTableCounter e resetTableCounter devem persistir e limpar no SharedPreferences', () async {
      when(
        () => prefsMock.saveStringValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => prefsMock.removeKeyAndValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
        ),
      ).thenAnswer((_) async => true);

      const entity = TableCounterEntity(billTotal: 450.0, peopleCount: 4);
      final saveResult = await datasource.saveTableCounter(entity: entity);
      expect(saveResult.isRight(), isTrue);

      final resetResult = await datasource.resetTableCounter();
      expect(resetResult.isRight(), isTrue);
    });

    test('saveTableCounter deve retornar Left quando gravação falhar ou lançar exceção', () async {
      when(
        () => prefsMock.saveStringValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async => false);

      final failedSave = await datasource.saveTableCounter(
        entity: const TableCounterEntity(billTotal: 100.0),
      );
      expect(failedSave.isLeft(), isTrue);

      when(
        () => prefsMock.removeKeyAndValue(
          key: SharedPreferencesServiceKeys.tableCounterState,
        ),
      ).thenThrow(Exception('disk error'));

      final failedReset = await datasource.resetTableCounter();
      expect(failedReset.isLeft(), isTrue);
      verify(() => crashlyticsMock.recordError(any(), any())).called(1);
    });
  });
}

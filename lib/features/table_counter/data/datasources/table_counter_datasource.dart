import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/services/shared_preferences_service/shared_preferences_service.dart';
import '../../domain/entities/table_counter_entity.dart';
import '../../domain/repositories/table_counter_repository.dart';
import '../models/table_counter_model.dart';

/// Datasource local para persistência do Contador de Mesa via [SharedPreferencesService].
class TableCounterDatasource extends TableCounterRepository {
  final SharedPreferencesService _sharedPreferencesService;
  final FirebaseCrashlytics _firebaseCrashlytics;

  TableCounterDatasource({
    SharedPreferencesService? sharedPreferencesService,
    FirebaseCrashlytics? firebaseCrashlytics,
  }) : _sharedPreferencesService = sharedPreferencesService ?? GetIt.instance<SharedPreferencesService>(),
       _firebaseCrashlytics = firebaseCrashlytics ?? FirebaseCrashlytics.instance;

  @override
  Future<Either<Failure?, TableCounterEntity>> loadTableCounter() async {
    try {
      final raw = _sharedPreferencesService.getStringValue(
        key: SharedPreferencesServiceKeys.tableCounterState,
      );
      if (raw == null || raw.isEmpty) {
        return const Right(TableCounterModel());
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid table counter JSON object');
      }

      return Right(TableCounterModel.fromMap(map: decoded));
    } catch (error, stackTrace) {
      log(
        'Error loading table counter: $error',
        name: 'TableCounterDatasource: loadTableCounter',
      );
      await _firebaseCrashlytics.recordError(error, stackTrace);
      return const Left(null);
    }
  }

  @override
  Future<Either<Failure?, TableCounterEntity>> saveTableCounter({
    required TableCounterEntity entity,
  }) async {
    try {
      final model = TableCounterModel.fromEntity(entity);
      final saved = await _sharedPreferencesService.saveStringValue(
        key: SharedPreferencesServiceKeys.tableCounterState,
        value: jsonEncode(model.toMap()),
      );
      if (!saved) {
        return const Left(null);
      }
      return Right(model);
    } catch (error, stackTrace) {
      log(
        'Error saving table counter: $error',
        name: 'TableCounterDatasource: saveTableCounter',
      );
      await _firebaseCrashlytics.recordError(error, stackTrace);
      return const Left(null);
    }
  }

  @override
  Future<Either<Failure?, TableCounterEntity>> resetTableCounter() async {
    try {
      await _sharedPreferencesService.removeKeyAndValue(
        key: SharedPreferencesServiceKeys.tableCounterState,
      );
      return const Right(TableCounterModel());
    } catch (error, stackTrace) {
      log(
        'Error resetting table counter: $error',
        name: 'TableCounterDatasource: resetTableCounter',
      );
      await _firebaseCrashlytics.recordError(error, stackTrace);
      return const Left(null);
    }
  }
}

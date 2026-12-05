import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/entities/api_response.dart';
import '../../../../core/enums/api_request_type_enum.dart';
import '../../../../core/enums/api_response_status_enum.dart';
import '../../../../core/errors/errors_export.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/apis/api_endpoints.dart';
import '../../../../core/services/hive_cache_service/hive_cache_service.dart';
import '../../domain/entities/entities_export.dart';
import '../../domain/repositories/calculator_repository.dart';
import '../models/models_export.dart';

/// Datasource SDUI com cache local offline-first de 24 horas via `hive_ce`.
///
/// Estende diretamente [CalculatorRepository], registra falhas de parser no
/// [FirebaseCrashlytics] e garante isolamento completo entre categorias.
class CalculatorDatasource extends CalculatorRepository {
  static const Duration _cacheTtl = Duration(hours: 24);

  final ApiService _apiService;
  final HiveCacheService _hiveCacheService;
  final FirebaseCrashlytics _firebaseCrashlytics;
  final DateTime Function() _clock;

  CalculatorDatasource({
    ApiService? apiService,
    HiveCacheService? hiveCacheService,
    FirebaseCrashlytics? firebaseCrashlytics,
    DateTime Function()? clock,
  }) : _apiService = apiService ?? ApiService(),
       _hiveCacheService = hiveCacheService ?? GetIt.instance<HiveCacheService>(),
       _firebaseCrashlytics = firebaseCrashlytics ?? FirebaseCrashlytics.instance,
       _clock = clock ?? DateTime.now;

  @override
  Future<Either<Failure?, List<BeverageCategoryIndexEntity>>> getCategoriesIndex({
    bool forceRefresh = false,
  }) async {
    final cachedEnvelope = _readCacheEnvelope(
      rawJson: _hiveCacheService.getValue(
        key: HiveCacheServiceKeys.sduiCategoriesIndex,
      ),
    );

    if (!forceRefresh && cachedEnvelope != null && _isFresh(cachedEnvelope.cachedAt)) {
      final parsedCached = _tryParseIndexList(cachedEnvelope.payload);
      if (parsedCached != null) {
        return Right(parsedCached);
      }
    }

    const endpoint = ApiEndpoints.getBeverageCategories;
    final ApiResponse response = await _apiService(
      endpoint: endpoint.url,
      request: ApiRequest(requestType: endpoint.requestType, body: const {}),
      devLog: 'CalculatorDatasource: getCategoriesIndex',
      currentStackTrace: StackTrace.current,
    );

    if (response.status == ApiResponseStatus.success) {
      try {
        final parsed = _parseIndexList(response.result as Map<String, dynamic>);
        await _hiveCacheService.saveValue(
          key: HiveCacheServiceKeys.sduiCategoriesIndex,
          value: _encodeCacheEnvelope({'categories': parsed.map((e) => e.toMap()).toList()}),
        );
        return Right(parsed);
      } catch (error, stackTrace) {
        log(
          'Parse error in getCategoriesIndex: $error',
          name: 'CalculatorDatasource: getCategoriesIndex',
        );
        await _firebaseCrashlytics.recordError(error, stackTrace);
        final fallback = cachedEnvelope != null ? _tryParseIndexList(cachedEnvelope.payload) : null;
        if (fallback != null) {
          return Right(fallback);
        }
        return const Left(null);
      }
    }

    final fallback = cachedEnvelope != null ? _tryParseIndexList(cachedEnvelope.payload) : null;
    if (fallback != null) {
      log(
        'Serving offline/fallback cache for categories index',
        name: 'CalculatorDatasource: getCategoriesIndex',
      );
      return Right(fallback);
    }

    return _mapStatusToFailure(response.status);
  }

  @override
  Future<Either<Failure?, BeverageCategoryCatalogEntity>> getCategoryCatalog({
    required String categoryId,
    bool forceRefresh = false,
  }) async {
    final mappedKey = HiveCacheServiceKeys.fromCategoryId(categoryId);
    final cacheKey = mappedKey ?? HiveCacheServiceKeys.sduiCategoryCatalog;
    final cacheSuffix = mappedKey == null ? categoryId : null;

    final cachedEnvelope = _readCacheEnvelope(
      rawJson: _hiveCacheService.getValue(key: cacheKey, suffix: cacheSuffix),
    );

    if (!forceRefresh && cachedEnvelope != null && _isFresh(cachedEnvelope.cachedAt)) {
      final parsedCached = _tryParseCatalog(cachedEnvelope.payload);
      if (parsedCached != null) {
        return Right(parsedCached);
      }
    }

    final resolvedEndpoint = ApiEndpoints.fromCategoryId(categoryId);
    final endpointUrl = resolvedEndpoint?.url ?? '/v1/beverages/categories/$categoryId';
    final requestType = resolvedEndpoint?.requestType ?? ApiRequestType.GET;

    final ApiResponse response = await _apiService(
      endpoint: endpointUrl,
      request: ApiRequest(requestType: requestType, body: const {}),
      devLog: 'CalculatorDatasource: getCategoryCatalog($categoryId)',
      currentStackTrace: StackTrace.current,
    );

    if (response.status == ApiResponseStatus.success) {
      try {
        final model = BeverageCategoryCatalogModel.fromMap(
          map: response.result as Map<String, dynamic>,
        );
        await _hiveCacheService.saveValue(
          key: cacheKey,
          suffix: cacheSuffix,
          value: _encodeCacheEnvelope(model.toMap()),
        );
        return Right(model);
      } catch (error, stackTrace) {
        log(
          'Parse error in getCategoryCatalog($categoryId): $error',
          name: 'CalculatorDatasource: getCategoryCatalog',
        );
        await _firebaseCrashlytics.recordError(error, stackTrace);
        final fallback = cachedEnvelope != null ? _tryParseCatalog(cachedEnvelope.payload) : null;
        if (fallback != null) {
          return Right(fallback);
        }
        return const Left(null);
      }
    }

    final fallback = cachedEnvelope != null ? _tryParseCatalog(cachedEnvelope.payload) : null;
    if (fallback != null) {
      log(
        'Serving offline/fallback cache for category: $categoryId',
        name: 'CalculatorDatasource: getCategoryCatalog',
      );
      return Right(fallback);
    }

    return _mapStatusToFailure(response.status);
  }

  Left<Failure?, T> _mapStatusToFailure<T>(ApiResponseStatus status) {
    if (status == ApiResponseStatus.errorTimeout) {
      return Left(TimeoutFailure());
    }
    if (status == ApiResponseStatus.errorSessionExpired) {
      return Left(SessionExpiredFailure());
    }
    return const Left(null);
  }

  bool _isFresh(DateTime cachedAt) {
    final diff = _clock().toUtc().difference(cachedAt.toUtc());
    return !diff.isNegative && diff < _cacheTtl;
  }

  String _encodeCacheEnvelope(Map<String, dynamic> payload) {
    return jsonEncode({
      'cachedAt': _clock().toUtc().toIso8601String(),
      'payload': payload,
    });
  }

  ({DateTime cachedAt, Map<String, dynamic> payload})? _readCacheEnvelope({
    required String? rawJson,
  }) {
    if (rawJson == null || rawJson.isEmpty) return null;
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      final cachedAtStr = decoded['cachedAt']?.toString();
      final payload = decoded['payload'];
      if (cachedAtStr == null || payload is! Map<String, dynamic>) return null;
      final cachedAt = DateTime.tryParse(cachedAtStr);
      if (cachedAt == null) return null;
      return (cachedAt: cachedAt, payload: payload);
    } catch (_) {
      return null;
    }
  }

  List<BeverageCategoryIndexModel> _parseIndexList(Map<String, dynamic> map) {
    final items =
        (map['categories'] as List)
            .map((entry) => BeverageCategoryIndexModel.fromMap(map: entry as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  List<BeverageCategoryIndexModel>? _tryParseIndexList(Map<String, dynamic> map) {
    try {
      return _parseIndexList(map);
    } catch (_) {
      return null;
    }
  }

  BeverageCategoryCatalogModel? _tryParseCatalog(Map<String, dynamic> map) {
    try {
      return BeverageCategoryCatalogModel.fromMap(map: map);
    } catch (_) {
      return null;
    }
  }
}

import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../../../../core/enums/api_response_status_enum.dart';
import '../../../../core/errors/errors_export.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/apis/api_endpoints.dart';
import '../../../../core/entities/api_response.dart';

import '../../domain/entities/entities_export.dart';
import '../../domain/repositories/home_repository.dart';
import '../models/models_export.dart';

/// Datasource da home.
///
/// Arquitetura do Datasource:
/// - Extends o repositório abstrato diretamente
/// - Recebe [ApiService] como dependência injetável no construtor
/// - Cada método: seleciona o endpoint no enum → chama _apiService (ou mock) →
///   trata [ApiResponseStatus] → mapeia com o model
class HomeDatasource extends HomeRepository {
  final ApiService _apiService;
  final FirebaseCrashlytics _firebaseCrashlytics;

  HomeDatasource({
    ApiService? apiService,
    FirebaseCrashlytics? firebaseCrashlytics,
  }) : _apiService = apiService ?? ApiService(),
       _firebaseCrashlytics = firebaseCrashlytics ?? FirebaseCrashlytics.instance;

  @override
  Future<Either<Failure?, HomeDataEntity>> getHomeTransactonsData() async {
    final ApiEndpoints endpoint = ApiEndpoints.getTransactions;

    final ApiResponse apiResponse = await _apiService(
      endpoint: endpoint.url,
      request: ApiRequest(requestType: endpoint.requestType, body: {}),
      devLog: 'HomeDatasource: getHomeTransactonsData',
      currentStackTrace: StackTrace.current,
    );

    if (apiResponse.status == ApiResponseStatus.success) {
      try {
        final HomeDataEntity resultData = HomeDataModel.fromMap(
          map: apiResponse.result!,
        );

        return Right(resultData);
      } catch (error, stackTrace) {
        log(
          'Error: ${error.toString()}',
          name: 'HomeDatasource: getHomeTransactonsData',
        );

        _firebaseCrashlytics.recordError(error, stackTrace);
        return const Left(null);
      }
    } else if (apiResponse.status == ApiResponseStatus.errorTimeout) {
      return Left(TimeoutFailure());
    } else if (apiResponse.status == ApiResponseStatus.errorSessionExpired) {
      return Left(SessionExpiredFailure());
    }

    return const Left(null);
  }
}

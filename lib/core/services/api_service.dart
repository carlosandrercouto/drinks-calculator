import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:isolate';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../entities/api_response.dart';
import '../enums/api_request_type_enum.dart';
import '../enums/api_response_status_enum.dart';
import '../helpers/environment_helper.dart';

part 'api_request.dart';

/// Serviço centralizado de HTTP com rastreamento de performance.
///
/// Recebe [ApiRequest] com o método, headers, params e body e retorna
/// [ApiResponse] com status padronizado em [ApiResponseStatus].
class ApiService {
  final http.Client _httpClient;
  final EnvironmentHelper _envHelper;
  final FirebasePerformance _firebasePerformance;

  ApiService({
    EnvironmentHelper? envHelper,
    http.Client? httpClient,
    FirebasePerformance? firebasePerformance,
  }) : _envHelper = envHelper ?? GetIt.instance<EnvironmentHelper>(),
       _httpClient = httpClient ?? http.Client(),
       _firebasePerformance = firebasePerformance ?? FirebasePerformance.instance;

  /// Instância utilitária com dependências padrão resolvidas via [GetIt].
  static ApiService get instance => ApiService();

  /// Executa uma requisição HTTP monitorada pelo [FirebasePerformance] contra `API_BASE_URL`.
  Future<ApiResponse> call({
    required String endpoint,
    required ApiRequest request,
    required String devLog,
    required StackTrace currentStackTrace,
    int apiRequestTimeout = 30,
    bool useIsolateForDecode = false,
  }) async {
    final url = Uri.parse('${_envHelper.apiBaseUrl}$endpoint').replace(
      queryParameters: request.params?.isNotEmpty == true ? request.params : null,
    );

    final Map<String, String> resolvedHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?request.headers,
    };

    final Trace trace = _firebasePerformance.newTrace(endpoint);
    await trace.start();
    trace.putAttribute('method', request.requestType.name);

    try {
      final http.Response response = await _sendRequest(
        requestType: request.requestType,
        url: url,
        headers: resolvedHeaders,
        body: request.body,
        timeoutSeconds: apiRequestTimeout,
      );

      trace.putAttribute('status_code', response.statusCode.toString());

      final dynamic decoded = useIsolateForDecode
          ? await Isolate.run(() => jsonDecode(response.body))
          : jsonDecode(response.body);
      final Map<String, dynamic> result = decoded is Map<String, dynamic> ? decoded : {'data': decoded};

      if (response.statusCode == 200 || response.statusCode == 201) {
        dev.log('Success', name: devLog);

        return ApiResponse(status: ApiResponseStatus.success, result: result);
      } else if (response.statusCode == 401) {
        dev.log('Error [${response.statusCode}]: $result', name: devLog);

        return ApiResponse(
          status: ApiResponseStatus.errorSessionExpired,
          result: result,
        );
      } else {
        dev.log('Error [${response.statusCode}]: $result', name: devLog);

        FirebaseCrashlytics.instance.recordError(
          Exception('API error: ${response.statusCode}'),
          currentStackTrace,
        );
        return ApiResponse(
          status: ApiResponseStatus.errorStatusCode,
          result: result,
        );
      }
    } on TimeoutException {
      dev.log('Timeout', name: devLog);
      trace.putAttribute('error_type', 'timeout');
      return ApiResponse(status: ApiResponseStatus.errorTimeout);
    } on SocketException {
      dev.log('SocketException (offline?)', name: devLog);
      trace.putAttribute('error_type', 'socket');
      return ApiResponse(status: ApiResponseStatus.errorTimeout);
    } on FormatException {
      dev.log('FormatException (bad JSON)', name: devLog);
      trace.putAttribute('error_type', 'json_decode');

      FirebaseCrashlytics.instance.recordError(
        'FormatException',
        currentStackTrace,
      );
      return ApiResponse(status: ApiResponseStatus.errorJsonDecode);
    } catch (error) {
      dev.log('Unknown error: $error', name: devLog);
      trace.putAttribute('error_type', 'generic');

      FirebaseCrashlytics.instance.recordError(error, currentStackTrace);
      return ApiResponse(status: ApiResponseStatus.errorGeneric);
    } finally {
      await trace.stop();
    }
  }

  Future<http.Response> _sendRequest({
    required ApiRequestType requestType,
    required Uri url,
    required Map<String, String> headers,
    required Object body,
    required int timeoutSeconds,
  }) async {
    final duration = Duration(seconds: timeoutSeconds);
    final encodedBody = body is Map ? jsonEncode(body) : body.toString();

    switch (requestType) {
      case ApiRequestType.GET:
        return _httpClient.get(url, headers: headers).timeout(duration);
      case ApiRequestType.POST:
        return _httpClient.post(url, headers: headers, body: encodedBody).timeout(duration);
      case ApiRequestType.PUT:
        return _httpClient.put(url, headers: headers, body: encodedBody).timeout(duration);
    }
  }
}

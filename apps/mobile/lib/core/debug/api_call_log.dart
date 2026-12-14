import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/debug/api_call_body.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-memory REST log for dev builds only. Never persisted or sent upstream.
class ApiCallRecord {
  const ApiCallRecord({
    required this.timestamp,
    required this.method,
    required this.path,
    required this.statusCode,
    required this.durationMs,
    this.requestBody,
    this.responseBody,
    this.responseBodyBytes,
  });

  final DateTime timestamp;
  final String method;
  final String path;
  final int? statusCode;
  final int durationMs;
  final String? requestBody;
  final String? responseBody;
  final int? responseBodyBytes;

  Map<String, Object?> toApiJson() {
    return <String, Object?>{
      'timestamp': timestamp.toUtc().toIso8601String(),
      'method': method,
      'path': path,
      'status_code': statusCode,
      'duration_ms': durationMs,
      if (requestBody != null) 'request_body': requestBody,
      if (responseBody != null) 'response_body': responseBody,
      if (responseBodyBytes != null) 'response_body_bytes': responseBodyBytes,
    };
  }
}

class ApiCallLogStore extends ChangeNotifier {
  ApiCallLogStore._();
  static final ApiCallLogStore instance = ApiCallLogStore._();

  static const int maxEntries = 500;

  final List<ApiCallRecord> _entries = <ApiCallRecord>[];

  List<ApiCallRecord> get entries => List<ApiCallRecord>.unmodifiable(_entries);

  void add(ApiCallRecord record) {
    if (!devApiCallLoggingEnabled) {
      return;
    }
    _entries.insert(0, record);
    while (_entries.length > maxEntries) {
      _entries.removeLast();
    }
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) {
      return;
    }
    _entries.clear();
    notifyListeners();
  }
}

final apiCallLogStoreProvider = Provider<ApiCallLogStore>(
  (Ref ref) => ApiCallLogStore.instance,
);

bool get devApiCallLoggingEnabled =>
    AppConfig.current.environment == AppEnvironment.dev;

void attachDevApiCallLogging(Dio dio) {
  if (!devApiCallLoggingEnabled) {
    return;
  }
  dio.interceptors.add(ApiCallLogInterceptor());
}

class ApiCallLogInterceptor extends Interceptor {
  static const String _startedKey = 'api_call_log_started';
  static const String _requestBodyKey = 'api_call_log_request_body';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedKey] = DateTime.now();
    options.extra[_requestBodyKey] = formatApiCallBody(options.data);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _record(response.requestOptions, response.statusCode, response.data);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _record(
      err.requestOptions,
      err.response?.statusCode,
      err.response?.data,
    );
    handler.next(err);
  }

  void _record(RequestOptions options, int? statusCode, Object? responseData) {
    if (!devApiCallLoggingEnabled) {
      return;
    }
    if (options.path.startsWith('/api/v1/debug/')) {
      return;
    }
    final Object? started = options.extra[_startedKey];
    final DateTime at = started is DateTime ? started : DateTime.now();
    final int durationMs = DateTime.now().difference(at).inMilliseconds;
    final Object? requestSnapshot = options.extra[_requestBodyKey];
    ApiCallLogStore.instance.add(
      ApiCallRecord(
        timestamp: at,
        method: options.method.toUpperCase(),
        path: _displayPath(options),
        statusCode: statusCode,
        durationMs: durationMs,
        requestBody: requestSnapshot is String ? requestSnapshot : null,
        responseBody: formatApiCallBody(responseData),
        responseBodyBytes: measureApiCallBodyBytes(responseData),
      ),
    );
  }

  String _displayPath(RequestOptions options) {
    final Map<String, dynamic> query = options.queryParameters;
    if (query.isEmpty) {
      return options.path;
    }
    final String queryString = query.entries
        .map(
          (MapEntry<String, dynamic> entry) =>
              '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent('${entry.value}')}',
        )
        .join('&');
    return '${options.path}?$queryString';
  }
}
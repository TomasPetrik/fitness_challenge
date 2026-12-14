import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/core/network/single_flight.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';

/// User session client. A failed refresh drops the account and leaves the
/// device token where it is.
Dio createUserDio({
  required String baseUrl,
  required SecureStore secureStore,
  required void Function() onSessionEnded,
}) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const <String, String>{'Accept': 'application/json'},
    ),
  );
  final Dio refreshDio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const <String, String>{'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(
    UserSessionInterceptor(
      dio: dio,
      refreshDio: refreshDio,
      store: secureStore,
      onSessionEnded: onSessionEnded,
    ),
  );
  attachDevApiCallLogging(dio);
  attachDevApiCallLogging(refreshDio);
  return dio;
}

class UserSessionInterceptor extends Interceptor {
  UserSessionInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.store,
    required this.onSessionEnded,
    SingleFlight? flight,
  }) : _flight = flight ?? SingleFlight();

  final Dio dio;
  final Dio refreshDio;
  final SecureStore store;
  final void Function() onSessionEnded;
  final SingleFlight _flight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await store.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final int? status = err.response?.statusCode;
    final bool hadAccessToken =
        err.requestOptions.headers['Authorization'] != null;
    if (status != 401 ||
        !hadAccessToken ||
        err.requestOptions.extra['retried'] == true) {
      handler.next(err);
      return;
    }
    final bool refreshed = await _flight.share(_refresh);
    if (!refreshed) {
      await store.clearUserSession();
      onSessionEnded();
      handler.next(err);
      return;
    }
    final RequestOptions request = err.requestOptions;
    request.extra['retried'] = true;
    final String? token = await store.readAccessToken();
    request.headers['Authorization'] = 'Bearer $token';
    try {
      final Response<dynamic> response = await dio.fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  Future<bool> _refresh() async {
    final String? refresh = await store.readRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return false;
    }
    try {
      final Response<dynamic> response = await refreshDio.post<dynamic>(
        '/api/v1/auth/refresh',
        data: <String, String>{'refresh_token': refresh},
      );
      final Object? data = response.data;
      if (data is! Map) {
        return false;
      }
      final Object? access = data['access_token'];
      final Object? next = data['refresh_token'];
      if (access is! String ||
          next is! String ||
          access.isEmpty ||
          next.isEmpty) {
        return false;
      }
      await store.writeAccessToken(access);
      await store.writeRefreshToken(next);
      return true;
    } on DioException {
      return false;
    }
  }
}

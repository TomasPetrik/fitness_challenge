import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/core/network/api_exception.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// One client for the device API. The token and app headers go on every call.
Dio createApiDio({
  required String baseUrl,
  required SecureStore secureStore,
  required Future<PackageInfo> Function() packageInfo,
  required void Function(UpdatePolicy policy) onUpdateRequired,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const <String, String>{'Accept': 'application/json'},
    ),
  );
  dio.interceptors.addAll(<Interceptor>[
    AppHeadersInterceptor(packageInfo),
    DeviceTokenInterceptor(secureStore),
    UserAccessHeaderInterceptor(secureStore),
    ApiFailureInterceptor(onUpdateRequired),
  ]);
  attachDevApiCallLogging(dio);
  return dio;
}

class AppHeadersInterceptor extends Interceptor {
  AppHeadersInterceptor(this._packageInfo);

  final Future<PackageInfo> Function() _packageInfo;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final PackageInfo info = await _packageInfo();
    options.headers['X-App-Platform'] = Platform.isIOS ? 'ios' : 'android';
    options.headers['X-App-Build'] = info.buildNumber;
    options.headers['X-App-Version'] = info.version;
    handler.next(options);
  }
}

class DeviceTokenInterceptor extends Interceptor {
  DeviceTokenInterceptor(this._store);

  final SecureStore _store;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _store.readDeviceToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Lets app config apply the signed-in user's access force.
class UserAccessHeaderInterceptor extends Interceptor {
  UserAccessHeaderInterceptor(this._store);

  final SecureStore _store;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _store.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['X-User-Access-Token'] = token;
    }
    handler.next(options);
  }
}

class ApiFailureInterceptor extends Interceptor {
  ApiFailureInterceptor(this._onUpdateRequired);

  final void Function(UpdatePolicy policy) _onUpdateRequired;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final Response<dynamic>? response = err.response;
    if (response?.statusCode == 426) {
      final Object? data = response?.data;
      if (data is Map) {
        final Object? update = data['update'];
        if (update is Map) {
          _onUpdateRequired(
            UpdatePolicy.fromJson(Map<String, Object?>.from(update)),
          );
        }
      }
    }
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: response,
        type: err.type,
        message: err.message,
        error: ApiRejected(_apiFailureDetail(response)),
      ),
    );
  }
}

String? _apiFailureDetail(Response<dynamic>? response) {
  final Object? data = response?.data;
  if (data is Map) {
    final Object? message = data['message'];
    final Object? code = data['code'] ?? data['error'];
    if (message is String && message.isNotEmpty) {
      if (code is String && code.isNotEmpty) {
        return 'HTTP ${response?.statusCode} $code: $message';
      }
      return 'HTTP ${response?.statusCode} $message';
    }
    if (code is String && code.isNotEmpty) {
      return 'HTTP ${response?.statusCode} $code';
    }
  }
  final int? status = response?.statusCode;
  if (status != null) {
    return 'HTTP $status';
  }
  return null;
}

import 'package:dio/dio.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final String code;

  static AuthFailure? fromBody(Object? data) {
    if (data is! Map) {
      return null;
    }
    final Object? error = data['error'];
    if (error is! Map) {
      return null;
    }
    final Object? code = error['code'];
    if (code is! String || code.isEmpty) {
      return null;
    }
    return AuthFailure(code);
  }

  static AuthFailure? fromException(DioException error) {
    return fromBody(error.response?.data);
  }
}

import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/network/api_exception.dart';
import 'package:sqlite3/sqlite3.dart';

/// User-visible detail when [EntryFlow.reconcile] fails.
String formatEntrySyncFailure(Object error, [StackTrace? stack]) {
  if (error is DioException) {
    return _formatDio(error);
  }
  if (error is ApiRejected) {
    final String? detail = error.detail;
    if (detail != null && detail.isNotEmpty) {
      return detail;
    }
    return 'API request rejected';
  }
  if (error is SqliteException) {
    return 'Local database: ${error.message}';
  }
  final String text = error.toString();
  if (text.isNotEmpty) {
    return text;
  }
  return 'Unknown error';
}

String _formatDio(DioException error) {
  final Response<dynamic>? response = error.response;
  final int? status = response?.statusCode;
  final String method = error.requestOptions.method;
  final String path = error.requestOptions.uri.path;
  final StringBuffer buf = StringBuffer();
  if (status != null) {
    buf.write('HTTP $status ');
  }
  buf.write('$method $path');
  final String? body = _responseMessage(response?.data);
  if (body != null && body.isNotEmpty) {
    buf.write('\n$body');
  } else if (error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout) {
    buf.write('\nRequest timed out');
  } else if (error.type == DioExceptionType.connectionError) {
    buf.write('\nNo connection to server');
  } else if (error.message != null && error.message!.isNotEmpty) {
    buf.write('\n${error.message}');
  }
  return buf.toString();
}

String? _responseMessage(Object? data) {
  if (data is Map) {
    final Object? message = data['message'];
    final Object? code = data['code'] ?? data['error'];
    if (message is String && message.isNotEmpty) {
      if (code is String && code.isNotEmpty) {
        return '$code: $message';
      }
      return message;
    }
    if (code is String && code.isNotEmpty) {
      return code;
    }
  }
  if (data is String && data.isNotEmpty) {
    return data;
  }
  return null;
}
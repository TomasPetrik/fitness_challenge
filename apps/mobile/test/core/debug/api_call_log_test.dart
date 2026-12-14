import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(ApiCallLogStore.instance.clear);

  test('onResponse records REST metadata', () {
    final ApiCallLogInterceptor interceptor = ApiCallLogInterceptor();
    final RequestOptions options = RequestOptions(
      path: '/api/v1/trainings',
      method: 'POST',
      data: <String, String>{'id': 't1'},
    );
    interceptor.onRequest(
      options,
      _PassthroughRequestHandler(options),
    );
    interceptor.onResponse(
      Response<dynamic>(
        requestOptions: options,
        statusCode: 201,
        data: <String, String>{'created': '1'},
      ),
      _PassthroughResponseHandler(),
    );

    final List<ApiCallRecord> entries = ApiCallLogStore.instance.entries;
    expect(entries, hasLength(1));
    expect(entries.first.method, 'POST');
    expect(entries.first.path, '/api/v1/trainings');
    expect(entries.first.statusCode, 201);
    expect(entries.first.requestBody, contains('t1'));
    expect(entries.first.responseBody, contains('created'));
    expect(entries.first.responseBodyBytes, greaterThan(0));
  });

  test('clear removes all entries', () {
    ApiCallLogStore.instance.add(
      ApiCallRecord(
        timestamp: DateTime(2026),
        method: 'GET',
        path: '/x',
        statusCode: 200,
        durationMs: 1,
      ),
    );
    expect(ApiCallLogStore.instance.entries, hasLength(1));
    ApiCallLogStore.instance.clear();
    expect(ApiCallLogStore.instance.entries, isEmpty);
  });
}

class _PassthroughRequestHandler extends RequestInterceptorHandler {
  _PassthroughRequestHandler(this._options);

  final RequestOptions _options;

  @override
  void next(RequestOptions options) {}
}

class _PassthroughResponseHandler extends ResponseInterceptorHandler {
  @override
  void next(Response<dynamic> response) {}
}
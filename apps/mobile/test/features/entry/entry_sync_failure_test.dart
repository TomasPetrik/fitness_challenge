import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:fitness_challenge/core/network/api_exception.dart';
import 'package:fitness_challenge/features/entry/domain/entry_sync_failure.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatEntrySyncFailure maps ApiRejected detail', () {
    expect(
      formatEntrySyncFailure(const ApiRejected('HTTP 401 unauthorized')),
      'HTTP 401 unauthorized',
    );
  });

  test('formatEntrySyncFailure maps DioException with body', () {
    final DioException error = DioException(
      requestOptions: RequestOptions(path: '/api/v1/trainings'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/api/v1/trainings'),
        statusCode: 500,
        data: <String, String>{
          'code': 'internal',
          'message': 'database locked',
        },
      ),
      type: DioExceptionType.badResponse,
    );
    expect(
      formatEntrySyncFailure(error),
      'HTTP 500 GET /api/v1/trainings\ninternal: database locked',
    );
  });

  test('fresh schema v2 database has server_updated_at_us after open', () async {
    final HistoryDatabase db = HistoryDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement('SELECT 1');
    final List<QueryRow> rows = await db
        .customSelect(
          "SELECT name FROM pragma_table_info('trainings') "
          "WHERE name = 'server_updated_at_us'",
        )
        .get();
    expect(rows, isNotEmpty);
  });
}
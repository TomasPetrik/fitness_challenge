import 'package:fitness_challenge/features/history/presentation/training_started_label.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('sk');
  });

  final DateTime now = DateTime(2026, 12, 8, 20);

  test('the last seven days use the weekday name', () {
    expect(
      trainingStartedText(
        startedAt: DateTime(2026, 12, 4, 14, 44),
        locale: 'sk',
        now: now,
      ),
      '14:44 Piatok',
    );
    expect(
      trainingStartedText(
        startedAt: DateTime(2026, 12, 8, 9, 5),
        locale: 'sk',
        now: now,
      ),
      '09:05 Utorok',
    );
    expect(
      trainingStartedText(
        startedAt: DateTime(2026, 12, 2, 8, 0),
        locale: 'sk',
        now: now,
      ),
      '08:00 Streda',
    );
  });

  test('an older day is the clock and the numeric date', () {
    expect(
      trainingStartedText(
        startedAt: DateTime(2026, 12, 1, 14, 44),
        locale: 'sk',
        now: now,
      ),
      '14:44 1.12.2026',
    );
    expect(
      trainingStartedText(
        startedAt: DateTime(2026, 4, 14, 14, 44),
        locale: 'sk',
        now: now,
      ),
      '14:44 14.4.2026',
    );
  });
}

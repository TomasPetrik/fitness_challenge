import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/domain/weekly_advice.dart';
import 'package:flutter_test/flutter_test.dart';

/// Far above and far below every value of these tests.
const ProgressTarget _missed = (low: 500, high: 600);
const ProgressTarget _kept = (low: 1, high: 600);

ProgressMetric _lift(
  Map<int, double> weeks, {
  ProgressTarget? target = _missed,
  Map<int, ProgressTarget> targets = const <int, ProgressTarget>{},
  ProgressTopic topic = ProgressTopic.estimatedMax,
}) {
  return ProgressMetric(
    topic: topic,
    kind: TrainingKind.strength,
    key: 'strengthDeadlift',
    points: <ProgressPoint>[
      for (final MapEntry<int, double> week in weeks.entries)
        ProgressPoint(
          sessionId: '${week.key}',
          at: DateTime(2026, 6, week.key),
          value: week.value,
          week: week.key,
          target: targets[week.key] ?? target,
        ),
    ],
  );
}

void main() {
  test('growing results go on, also under the plan', () {
    expect(
      weeklyDecision(_lift(<int, double>{1: 100, 2: 103}), 2),
      WeeklyDecision.goOn,
    );
  });

  test('a week without progress keeps the numbers', () {
    expect(
      weeklyDecision(_lift(<int, double>{1: 100, 2: 100}), 2),
      WeeklyDecision.hold,
    );
    expect(
      weeklyDecision(_lift(<int, double>{1: 100, 2: 97}), 2),
      WeeklyDecision.hold,
    );
    expect(
      weeklyDecision(_lift(<int, double>{1: 97, 2: 100, 3: 97}), 3),
      WeeklyDecision.hold,
    );
  });

  test('two falling weeks ask for a step down', () {
    expect(
      weeklyDecision(_lift(<int, double>{1: 105, 2: 102, 3: 99}), 3),
      WeeklyDecision.reduce,
    );
  });

  test('a fall inside the plan is no reason to change it', () {
    expect(
      weeklyDecision(
        _lift(<int, double>{1: 105, 2: 104, 3: 103}, target: _kept),
        3,
      ),
      WeeklyDecision.goOn,
    );
  });

  test('an easier week of the plan is not counted as a fall', () {
    expect(
      weeklyDecision(
        _lift(
          <int, double>{1: 105, 2: 100, 3: 95},
          targets: <int, ProgressTarget>{3: (low: 400, high: 450)},
        ),
        3,
      ),
      WeeklyDecision.hold,
    );
  });

  test('nothing to compare gives no advice', () {
    expect(weeklyDecision(_lift(<int, double>{1: 100}), 1), isNull);
    expect(weeklyDecision(_lift(<int, double>{1: 100, 2: 90}), 5), isNull);
    expect(
      weeklyDecision(
        _lift(
          <int, double>{1: 100, 2: 90},
          topic: ProgressTopic.strengthVolume,
        ),
        2,
      ),
      isNull,
    );
  });

  test('without a running program there is no advice', () {
    final ProgressSection section = ProgressSection(
      kind: TrainingKind.strength,
      metrics: <ProgressMetric>[
        _lift(<int, double>{1: 105, 2: 102, 3: 99}),
      ],
    );
    expect(
      WeeklyAdvice.of(
        TrainingProgress(sections: <ProgressSection>[section]),
      ).isEmpty,
      isTrue,
    );
    expect(
      WeeklyAdvice.of(
        TrainingProgress(
          sections: <ProgressSection>[section],
          week: 3,
          weekCount: 12,
        ),
      ).reduce.single.key,
      'strengthDeadlift',
    );
  });
}

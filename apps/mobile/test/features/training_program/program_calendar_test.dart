import 'dart:convert';

import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:flutter_test/flutter_test.dart';

ProgramInputs _months(int months) => ProgramInputs(
  length: PreparationLength.values[months < 4 ? months - 1 : 3],
  longPreparationMonths: months < 4 ? 4 : months,
);

/// Monday 4 January 2027.
ProgramCalendar _calendar({int months = 2, DateTime? start}) {
  return ProgramCalendar(
    productId: 'plan',
    startDate: start ?? DateTime(2027, 1, 4),
    inputs: _months(months),
  ).withLayout(1, const ProgramWeekLayout());
}

TrainingSummary _training(
  TrainingKind kind,
  DateTime at, {
  String? cardioMode,
}) {
  return TrainingSummary(
    id: '$kind $at $cardioMode',
    startedAt: at,
    endedAt: at.add(const Duration(minutes: 30)),
    kind: kind,
    cardioMode: cardioMode,
    sampleCount: 0,
  );
}

ProgramProgress _progress(
  ProgramCalendar calendar,
  DateTime now, [
  List<TrainingSummary> trainings = const <TrainingSummary>[],
]) => ProgramProgress(calendar: calendar, trainings: trainings, now: now);

void main() {
  test('phases match the calculated plan for every length', () {
    for (var months = 1; months <= 12; months++) {
      final ProgramCalendar calendar = _calendar(months: months);
      final ProgramSchedule schedule = calculateProgram(calendar.inputs);
      expect(calendar.weekCount, schedule.strengthWeeks.length);
      for (var week = 1; week <= calendar.weekCount; week++) {
        expect(
          calendar.phaseOf(week) == ProgramPhase.strength,
          schedule.strengthWeeks[week - 1].isStrengthPhase,
        );
        expect(
          calendar.phaseOf(week) == ProgramPhase.finalMonth,
          week > calendar.weekCount - 4,
        );
      }
    }
  });

  test('dates stay whole days over a change to summer time', () {
    final ProgramCalendar calendar = _calendar(months: 12);
    for (var week = 1; week <= calendar.weekCount; week++) {
      for (var position = 0; position < 7; position++) {
        final DateTime date = calendar.dateOf(week, position);
        expect(date.weekday, position + 1);
        expect(calendar.weekAt(date.add(const Duration(hours: 5))), week);
        expect(calendar.positionAt(date), position);
      }
    }
    expect(calendar.weekAt(DateTime(2027, 1, 3)), 0);
  });

  group('layout', () {
    test('rotation moves every training one day later', () {
      expect(const ProgramWeekLayout().rotated(-1).order.last, 0);
      ProgramWeekLayout layout = const ProgramWeekLayout().rotated();
      expect(layout.order, <int>[6, 0, 1, 2, 3, 4, 5]);
      for (var turn = 0; turn < 6; turn++) {
        layout = layout.rotated();
      }
      expect(layout.order, const ProgramWeekLayout().order);
    });

    test('rotation keeps the recovery, moving a hard day can break it', () {
      for (final ProgramPhase phase in ProgramPhase.values) {
        ProgramWeekLayout layout = const ProgramWeekLayout();
        for (var turn = 0; turn < 7; turn++) {
          expect(layout.hasLessRecovery(phase), isFalse);
          layout = layout.rotated();
        }
      }
      expect(
        const ProgramWeekLayout()
            .swapped(1, 2)
            .hasLessRecovery(ProgramPhase.strength),
        isTrue,
      );
    });

    test('only light cardio changes to a day off', () {
      const ProgramWeekLayout standard = ProgramWeekLayout();
      const ProgramPhase phase = ProgramPhase.complex;
      expect(standard.withRestToggled(phase, 0), same(standard));
      final ProgramWeekLayout off = standard.withRestToggled(phase, 1);
      expect(off.partsAt(phase, 1), isEmpty);
      expect(off.rotated().partsAt(phase, 2), isEmpty);
      expect(off.withRestToggled(phase, 1).partsAt(phase, 1), <ProgramPart>[
        ProgramPart.lightCardio,
      ]);
    });
  });

  test('every new phase waits for its training days', () {
    final ProgramCalendar calendar = _calendar(months: 5);
    expect(calendar.confirmedLayoutOf(8), isNotNull);
    expect(calendar.confirmedLayoutOf(9), isNull);
    final ProgramProgress progress = _progress(calendar, calendar.dateOf(9, 2));
    expect(progress.needsTrainingDays, isTrue);
    expect(calendar.phaseStartOf(9), 9);

    final ProgramCalendar confirmed = calendar.withLayout(
      9,
      const ProgramWeekLayout().rotated(),
    );
    expect(confirmed.confirmedLayoutOf(16)?.order.first, 6);
    expect(confirmed.confirmedLayoutOf(17), isNull);
    expect(confirmed.confirmedLayoutOf(8)?.order.first, 0);
  });

  test('a move changes one week and a new placement drops it', () {
    final ProgramCalendar moved = _calendar(months: 3).withMove(2, 2, 3);
    expect(moved.partsOf(2, 3), <ProgramPart>[
      ProgramPart.emom,
      ProgramPart.tempo,
    ]);
    expect(moved.partsOf(3, 3), <ProgramPart>[ProgramPart.lightCardio]);
    expect(moved.withLayout(2, const ProgramWeekLayout()).moves, isEmpty);
  });

  test('the calendar survives storage and travels with the setups', () {
    final ProgramCalendar calendar = _calendar(months: 5)
        .withLayout(
          9,
          const ProgramWeekLayout()
              .withRestToggled(ProgramPhase.complex, 1)
              .rotated(),
        )
        .withMove(2, 0, 1)
        .withApplied((week: 2, day: 1));
    final ProgramCalendar? stored = TrainingPlans.fromApi(
      jsonDecode(jsonEncode(TrainingPlans(calendar: calendar).toJson())),
    ).calendar;
    expect(stored?.toJson(), calendar.toJson());
    expect(stored?.applied, (week: 2, day: 1));
    expect(ProgramCalendar.tryParse(<String, Object?>{}), isNull);
    expect(
      ProgramWeekLayout.tryParse(<String, Object?>{
        'order': <int>[0, 0, 1, 2, 3, 4, 5],
      }),
      isNull,
    );
  });

  group('progress', () {
    final ProgramCalendar calendar = _calendar(months: 3);
    final DateTime monday = calendar.dateOf(1, 0);

    test('a day is done after all its parts, in any order', () {
      final List<TrainingSummary> trainings = <TrainingSummary>[
        _training(
          TrainingKind.cardio,
          monday.add(const Duration(hours: 6)),
          cardioMode: 'sprint',
        ),
        _training(TrainingKind.strength, monday.add(const Duration(hours: 7))),
      ];
      ProgramDayProgress day = _progress(calendar, monday, trainings).day(1, 0);
      expect(day.status, ProgramDayStatus.planned);
      expect(day.doneParts, 2);
      expect(day.nextPart, ProgramPart.speedFit);

      trainings.add(
        _training(TrainingKind.speedFit, monday.add(const Duration(hours: 10))),
      );
      final ProgramProgress progress = _progress(calendar, monday, trainings);
      day = progress.day(1, 0);
      expect(day.status, ProgramDayStatus.done);
      expect(day.nextPart, isNull);
      // The last day is the competition.
      expect(progress.total, (done: 1, total: 8 * 6 + 4 * 7 - 1));
    });

    test('a finished training of today leads to the first one left', () {
      final List<TrainingSummary> trainings = <TrainingSummary>[];
      ProgramPart? next(
        TrainingKind kind, {
        String? cardioMode,
        DateTime? startedAt,
      }) {
        final DateTime at = startedAt ?? monday.add(const Duration(hours: 9));
        trainings.add(_training(kind, at, cardioMode: cardioMode));
        return _progress(calendar, monday, trainings)
            .continuationAfter(
              kind: kind,
              cardioMode: cardioMode,
              startedAt: at,
            )
            ?.next;
      }

      // Not in the plan of the day.
      expect(next(TrainingKind.emom), isNull);
      expect(next(TrainingKind.cardio, cardioMode: 'steady'), isNull);
      // Done yesterday, saved after midnight.
      expect(
        next(
          TrainingKind.strength,
          startedAt: monday.subtract(const Duration(hours: 1)),
        ),
        isNull,
      );
      expect(
        next(TrainingKind.cardio, cardioMode: 'sprint'),
        ProgramPart.strength,
      );
      expect(next(TrainingKind.strength), ProgramPart.speedFit);
      expect(next(TrainingKind.speedFit), isNull);
    });

    test('a past day is done after half of its parts', () {
      final DateTime tuesday = calendar.dateOf(1, 1);
      final DateTime wednesday = calendar.dateOf(1, 2);
      final DateTime thursday = calendar.dateOf(1, 3);
      final TrainingSummary strength = _training(TrainingKind.strength, monday);
      final TrainingSummary speedFit = _training(TrainingKind.speedFit, monday);

      ProgramProgress progress = _progress(
        calendar,
        tuesday,
        <TrainingSummary>[],
      );
      expect(progress.day(1, 0).status, ProgramDayStatus.missed);

      // One part of three.
      progress = _progress(calendar, tuesday, <TrainingSummary>[strength]);
      expect(progress.day(1, 0).status, ProgramDayStatus.partial);
      expect(progress.total.done, 0);

      // Two parts of three.
      final List<TrainingSummary> two = <TrainingSummary>[strength, speedFit];
      progress = _progress(calendar, tuesday, two);
      expect(progress.day(1, 0).status, ProgramDayStatus.done);
      expect(progress.day(1, 0).isComplete, isFalse);
      expect(progress.total.done, 1);

      // The day itself counts too, and the rest can still be trained.
      progress = _progress(calendar, monday, two);
      expect(progress.day(1, 0).status, ProgramDayStatus.planned);
      expect(progress.total.done, 1);

      // One part of two is exactly half.
      progress = _progress(calendar, thursday, <TrainingSummary>[
        _training(TrainingKind.emom, wednesday),
      ]);
      expect(progress.day(1, 2).parts, hasLength(2));
      expect(progress.day(1, 2).status, ProgramDayStatus.done);
    });

    test('another type of cardio or another day does not count', () {
      final DateTime tuesday = calendar.dateOf(1, 1);
      final ProgramProgress progress =
          _progress(calendar, calendar.dateOf(1, 3), <TrainingSummary>[
            _training(TrainingKind.cardio, tuesday, cardioMode: 'sprint'),
            _training(TrainingKind.strength, tuesday),
          ]);
      expect(progress.day(1, 0).status, ProgramDayStatus.missed);
      expect(progress.day(1, 1).status, ProgramDayStatus.missed);
      expect(progress.day(1, 3).status, ProgramDayStatus.planned);
      expect(progress.day(1, 6).status, ProgramDayStatus.rest);
      expect(
        _progress(calendar, tuesday, <TrainingSummary>[
          _training(TrainingKind.lightCardio, tuesday),
        ]).day(1, 1).status,
        ProgramDayStatus.done,
      );
    });

    test('a missed training moves to today or later, never to the past', () {
      final ProgramProgress progress = _progress(
        calendar,
        calendar.dateOf(1, 3),
      );
      expect(
        progress
            .moveTargets(progress.day(1, 2))
            .map((ProgramDayProgress day) => day.position),
        <int>[3, 4, 5, 6],
      );
      expect(progress.moveTargets(progress.day(1, 6)), isEmpty);
    });

    test('a trained week keeps its days', () {
      expect(_progress(calendar, monday).editableWeek, 1);
      expect(
        _progress(calendar, monday, <TrainingSummary>[
          _training(TrainingKind.strength, monday),
        ]).editableWeek,
        2,
      );
      final DateTime lastWeek = calendar.dateOf(12, 0);
      expect(
        _progress(calendar, lastWeek, <TrainingSummary>[
          _training(TrainingKind.strength, lastWeek),
        ]).editableWeek,
        isNull,
      );
    });

    test('before the start and after the end', () {
      final ProgramProgress before = _progress(calendar, DateTime(2027));
      expect(before.hasStarted, isFalse);
      expect(before.shownWeek, 1);
      expect(before.needsTrainingDays, isFalse);
      final ProgramProgress after = _progress(calendar, calendar.dateOf(13, 0));
      expect(after.isFinished, isTrue);
      expect(after.needsTrainingDays, isFalse);
    });
  });

  group('setups of a day', () {
    TrainingPlans day(
      int months,
      int week,
      ProgramPart part, {
      bool isNewWeek = true,
      TrainingPlans current = const TrainingPlans(),
    }) => programDayPlans(
      schedule: calculateProgram(_months(months)),
      level: StandardLevel.gold,
      week: week,
      parts: <ProgramPart>[part],
      isNewWeek: isNewWeek,
      current: current,
      now: DateTime(2027, 1, 9),
    );

    test('the shorter day has half of the sets and minutes', () {
      expect(day(1, 1, ProgramPart.halfStrength).strength?.sets, 3);
      // Week 1 has five minutes for each exercise.
      expect(day(1, 1, ProgramPart.halfEmom).emom?.counts.toSet(), <int>{3});
      expect(day(1, 1, ProgramPart.emom).emom?.counts.toSet(), <int>{5});
    });

    test('strength C alternates the deadlift and the squat', () {
      StandardMove? third(int week, ProgramPart part) =>
          day(5, week, part).strength?.third;
      expect(third(1, ProgramPart.strengthA), StandardMove.strengthDeadlift);
      expect(third(1, ProgramPart.strengthB), StandardMove.strengthSquat);
      expect(third(1, ProgramPart.strengthC), StandardMove.strengthDeadlift);
      expect(third(2, ProgramPart.strengthC), StandardMove.strengthSquat);
    });

    test('cardio opens on the type of the day', () {
      expect(day(1, 1, ProgramPart.sprint).cardio?.mode, CardioMode.sprint);
      expect(day(5, 1, ProgramPart.lightCardio).cardio?.mode, CardioMode.zone2);
      final CardioSetup long = day(1, 4, ProgramPart.longTempo).cardio!;
      expect(long.mode, CardioMode.steady);
      expect(long.length, const Duration(minutes: 40));
    });

    test('a later day of the week leaves other trainings alone', () {
      final TrainingPlans first = day(1, 1, ProgramPart.strength);
      final TrainingPlans later = day(
        1,
        1,
        ProgramPart.halfStrength,
        isNewWeek: false,
        current: TrainingPlans(
          strength: programWeekPlans(
            schedule: calculateProgram(_months(1)),
            level: StandardLevel.gold,
            week: 1,
            current: first,
            now: DateTime(2027, 1, 4),
          ).strength,
        ),
      );
      expect(later.emom, isNull);
      expect(later.speedFit, isNull);
      expect(later.intervals, isEmpty);
      // A load lifted on Monday stays newer than the plan.
      expect(later.strength?.program?.setAt, DateTime(2027, 1, 4));
    });
  });
}

import 'dart:convert';
import 'dart:math' as math;

import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monday.
final DateTime _start = DateTime(2027, 1, 4);

ProgramCalendar _until(DateTime end, {bool isCompetition = false}) {
  return ProgramCalendar(
    productId: 'plan',
    startDate: _start,
    inputs: const ProgramInputs().withEnd(
      end,
      from: _start,
      isCompetition: isCompetition,
    ),
  ).withLayout(1, const ProgramWeekLayout());
}

ProgramCalendar _days(int days, {bool isCompetition = false}) =>
    _until(addDays(_start, days - 1), isCompetition: isCompetition);

ProgramProgress _progress(ProgramCalendar calendar, DateTime now) =>
    ProgramProgress(
      calendar: calendar,
      trainings: const <TrainingSummary>[],
      now: now,
    );

void main() {
  test('the plan ends exactly on the chosen day for every length', () {
    for (
      var days = ProgramPeriod.minimumDays;
      days <= ProgramPeriod.maximumDays;
      days++
    ) {
      final ProgramCalendar calendar = _days(days);
      final int extra = days % 7;
      final int numbers = days ~/ 7 + (extra >= 4 ? 1 : 0);
      expect(calendar.endDate, addDays(_start, days - 1));
      expect(calendar.weekCount, (days / 7).ceil());
      expect(calendar.scheduleOf(1).strengthWeeks, hasLength(numbers));
      expect(
        calendar.scheduleOf(1).strengthPhaseWeeks,
        math.max(0, numbers - 12),
      );
      final ProgramProgress progress = _progress(calendar, calendar.endDate);
      expect(progress.isFinished, isFalse);
      expect(progress.week(calendar.weekCount).last.date, calendar.endDate);
      expect(
        _progress(calendar, addDays(calendar.endDate, 1)).isFinished,
        isTrue,
      );
      // Every day of the plan can be turned into setups.
      for (final int week in <int>[1, calendar.weekCount]) {
        final plans = programDayPlans(
          schedule: calendar.scheduleOf(week),
          level: StandardLevel.gold,
          week: week,
          parts: calendar.partsOf(week, 0),
          isNewWeek: true,
          current: const TrainingPlans(),
          now: _start,
        );
        expect(plans.strength, isNotNull);
      }
    }
  });

  test('one to three days repeat the last week, more are a week', () {
    final ProgramCalendar three = _days(10 * 7 + 3);
    expect(three.weekCount, 11);
    expect(three.scheduleOf(11).strengthWeekOf(11).week, 10);
    expect(three.phaseOf(11), ProgramPhase.finalMonth);
    expect(three.phaseOf(7), ProgramPhase.finalMonth);
    expect(three.phaseOf(6), ProgramPhase.complex);
    expect(_progress(three, _start).week(11), hasLength(3));

    final ProgramCalendar four = _days(10 * 7 + 4);
    expect(four.scheduleOf(11).strengthWeekOf(11).week, 11);
    expect(four.phaseOf(7), ProgramPhase.complex);
  });

  test('thirteen weeks begin with one week of strength', () {
    final ProgramCalendar calendar = _days(13 * 7);
    expect(calendar.phaseOf(1), ProgramPhase.strength);
    expect(calendar.phaseOf(2), ProgramPhase.complex);
    expect(calendar.confirmedLayoutOf(2), isNull);
  });

  test('an end too close or too far leaves the months', () {
    for (final int days in <int>[
      1,
      ProgramPeriod.minimumDays - 1,
      ProgramPeriod.maximumDays + 1,
    ]) {
      expect(_days(days).period.dayCount, 8 * 7);
    }
  });

  test('a moved start keeps the chosen end', () {
    final ProgramCalendar calendar = _days(
      10 * 7,
    ).withStart(addDays(_start, 7));
    expect(calendar.endDate, addDays(_start, 10 * 7 - 1));
    expect(calendar.weekCount, 9);
  });

  group('before a competition', () {
    // Saturday 20 March, the 11th week without its Sunday.
    final ProgramCalendar calendar = _until(
      DateTime(2027, 3, 20),
      isCompetition: true,
    );
    final ProgramProgress progress = _progress(calendar, _start);
    List<ProgramPart> parts(int week, int position) => <ProgramPart>[
      for (final ProgramPartProgress part in progress.day(week, position).parts)
        part.part,
    ];

    test('only the last four days change', () {
      expect(parts(10, 6), <ProgramPart>[ProgramPart.longTempo]);
      // Five days before the usual week still holds.
      expect(parts(11, 0), <ProgramPart>[
        ProgramPart.strength,
        ProgramPart.speedFit,
        ProgramPart.sprint,
      ]);
      expect(parts(11, 1), <ProgramPart>[ProgramPart.lightCardio]);
      expect(parts(11, 2), <ProgramPart>[
        ProgramPart.halfStrength,
        ProgramPart.sprint,
      ]);
      expect(parts(11, 3), <ProgramPart>[ProgramPart.competitionTest]);
      expect(parts(11, 4), <ProgramPart>[ProgramPart.mobilityCardio]);
      expect(parts(11, 5), isEmpty);
      expect(progress.day(11, 5).isCompetition, isTrue);
      expect(progress.week(11), hasLength(6));
    });

    test('no EMOM comes in the last four days of any plan', () {
      for (var days = ProgramPeriod.minimumDays; days <= 20 * 7; days++) {
        final ProgramCalendar plan = _days(days, isCompetition: true);
        for (var left = 0; left <= 4; left++) {
          final DateTime date = addDays(plan.endDate, -left);
          final int week = plan.weekAt(date);
          expect(
            plan
                .partsOf(week, plan.positionAt(date))
                .any((ProgramPart part) => part.isEmom),
            isFalse,
          );
        }
      }
    });

    test('the test is whole, strength is half, and cardio is light', () {
      // The shortest plan has not reached two minutes of work yet.
      final ProgramCalendar short = _days(
        ProgramPeriod.minimumDays,
        isCompetition: true,
      );
      TrainingPlans plans(ProgramPart part) => programDayPlans(
        schedule: short.scheduleOf(3),
        level: StandardLevel.gold,
        week: 3,
        parts: <ProgramPart>[part],
        isNewWeek: false,
        current: const TrainingPlans(),
        now: _start,
      );
      final test = plans(
        ProgramPart.competitionTest,
      ).intervals[TrainingKind.gold]!;
      expect(test.work, const Duration(minutes: 2));
      expect(test.rest, const Duration(minutes: 2));
      expect(test.moves, StandardLevel.gold.moves);
      expect(test.length, const Duration(minutes: 22));
      expect(plans(ProgramPart.halfStrength).strength!.sets, 3);
      final cardio = plans(ProgramPart.mobilityCardio).cardio!;
      expect(cardio.mode, CardioMode.zone2);
      expect(cardio.length, const Duration(minutes: 30));
    });

    test('no training moves to the last four days or the competition', () {
      final ProgramProgress monday = _progress(calendar, addDays(_start, 70));
      expect(monday.moveTargets(monday.day(11, 0)), isEmpty);
      expect(monday.moveTargets(monday.day(11, 2)), isEmpty);
    });
  });

  group('months and dates', () {
    final DateTime today = DateTime(2026, 12, 25);
    const ProgramInputs form = ProgramInputs();

    test('months keep the chosen start and move the end', () {
      final ProgramInputs two = form.withMonths(2);
      expect(two.startFrom(today), today);
      expect(two.periodFrom(today).end, DateTime(2027, 2, 18));

      final DateTime monday = DateTime(2027, 1, 4);
      final ProgramInputs later = two.withStart(monday, from: today);
      expect(later.startFrom(today), monday);
      expect(later.periodFrom(monday).wholeMonths, 2);
      final ProgramInputs three = later.withMonths(3);
      expect(three.startFrom(today), monday);
      expect(three.periodFrom(monday).end, addDays(monday, 12 * 7 - 1));
    });

    test('only another end leaves the months', () {
      final DateTime end = DateTime(2027, 3, 20);
      final ProgramInputs dates = form.withEnd(end, from: today);
      expect(dates.periodFrom(today).wholeMonths, isNull);
      // The chosen end stays when the start moves.
      final DateTime monday = DateTime(2027, 1, 4);
      final ProgramInputs moved = dates.withStart(monday, from: today);
      expect(moved.periodFrom(monday).end, end);
      expect(moved.withMonths(1).periodFrom(monday).wholeMonths, 1);

      // An end that closes whole months is the same as choosing them.
      final ProgramInputs three = form.withEnd(
        addDays(today, 12 * 7 - 1),
        from: today,
      );
      expect(three.length, PreparationLength.threeMonths);
      expect(three.endDate, isNull);
    });

    test('the period can return to two months from today', () {
      expect(form.hasDefaultPeriod(today), isTrue);
      for (final ProgramInputs changed in <ProgramInputs>[
        form.withMonths(3),
        form.withStart(DateTime(2027, 1, 4), from: today),
        form.withEnd(DateTime(2027, 3, 20), from: today),
      ]) {
        expect(changed.hasDefaultPeriod(today), isFalse);
        final ProgramInputs reset = changed
            .copyWith(endsWithCompetition: false, bodyWeightKg: 70)
            .withDefaultPeriod();
        expect(reset.hasDefaultPeriod(today), isTrue);
        expect(reset.endsWithCompetition, isFalse);
        expect(reset.bodyWeightKg, 70);
      }
    });

    test('the plan ends with a competition unless it is turned off', () {
      expect(form.endsWithCompetition, isTrue);
      final Map<String, Object?> saved = form.toJson();
      expect(
        ProgramInputs.tryParse(
          <String, Object?>{...saved}..remove('endsWithCompetition'),
        )?.endsWithCompetition,
        isTrue,
      );
      final ProgramInputs off = form.copyWith(endsWithCompetition: false);
      expect(
        ProgramInputs.tryParse(off.toJson())?.endsWithCompetition,
        isFalse,
      );
      expect(off.withMonths(3).endsWithCompetition, isFalse);
      expect(
        off.withEnd(DateTime(2027, 3, 20), from: today).endsWithCompetition,
        isFalse,
      );
    });

    test('a start in the past gives way to today', () {
      final ProgramInputs past = form.withStart(
        DateTime(2026, 12, 20),
        from: today,
      );
      expect(past.startFrom(today), today);
      expect(
        ProgramInputs.tryParse(jsonDecode(jsonEncode(past.toJson()))),
        past.normalized(),
      );
    });
  });

  group('another end during the plan', () {
    final ProgramCalendar running = _days(
      12 * 7,
    ).withMove(2, 1, 2).withApplied((week: 6, day: 0));

    test('finished weeks stay and the rest is calculated again', () {
      final ProgramCalendar shorter = running.withEnd(
        addDays(_start, 8 * 7 - 1),
        isCompetition: false,
        fromWeek: 6,
      );
      expect(shorter.weekCount, 8);
      for (var week = 1; week <= 5; week++) {
        expect(shorter.phaseOf(week), ProgramPhase.complex);
        expect(shorter.partsOf(week, 1), running.partsOf(week, 1));
        expect(
          shorter.scheduleOf(week).complexWeekOf(week)?.simulationWork,
          running.scheduleOf(week).complexWeekOf(week)?.simulationWork,
        );
      }
      expect(shorter.phaseOf(6), ProgramPhase.finalMonth);
      expect(shorter.scheduleOf(6).strengthWeeks, hasLength(8));
      // The new phase asks for its days and the setups are written again.
      expect(shorter.confirmedLayoutOf(6), isNull);
      expect(shorter.applied, isNull);
      expect(shorter.withStart(_start).moves.keys, <int>[2]);
    });

    test('a second change in the same week keeps the first end', () {
      ProgramCalendar change(ProgramCalendar from, int weeks) => from.withEnd(
        addDays(_start, weeks * 7 - 1),
        isCompetition: true,
        fromWeek: 6,
      );
      final ProgramCalendar twice = change(change(running, 8), 10);
      expect(twice.pastEnds.keys, <int>[5]);
      expect(twice.pastEnds[5]?.date, running.endDate);
      expect(twice.pastEnds[5]?.isCompetition, isFalse);

      final ProgramCalendar? stored = ProgramCalendar.tryParse(
        jsonDecode(jsonEncode(twice.toJson())),
      );
      expect(stored?.toJson(), twice.toJson());
      expect(stored?.endDate, twice.endDate);
      expect(stored?.phaseOf(5), ProgramPhase.complex);
    });

    test('a longer plan can return to an earlier phase', () {
      final ProgramCalendar longer = running.withEnd(
        addDays(_start, 20 * 7 - 1),
        isCompetition: false,
        fromWeek: 6,
      );
      expect(longer.phaseOf(5), ProgramPhase.complex);
      expect(longer.phaseOf(6), ProgramPhase.strength);
      expect(longer.phaseStartOf(8), 6);
      expect(longer.phaseOf(9), ProgramPhase.complex);
      // Days confirmed for the first complex weeks are not taken over.
      expect(longer.confirmedLayoutOf(9), isNull);
    });

    test('unchanged choice leaves the plan as it is', () {
      expect(
        running
            .withChoiceOf(running.withLayout(7, const ProgramWeekLayout()), 7)
            .pastEnds,
        isEmpty,
      );
    });
  });

  test('the test and the light cardio before a competition count', () {
    final ProgramCalendar calendar = _until(
      DateTime(2027, 3, 20),
      isCompetition: true,
    );
    TrainingSummary training(int day, TrainingKind kind, String? mode) =>
        TrainingSummary(
          id: '$day',
          startedAt: DateTime(2027, 3, day, 9),
          endedAt: DateTime(2027, 3, day, 10),
          kind: kind,
          cardioMode: mode,
          sampleCount: 0,
        );
    final ProgramProgress progress = ProgramProgress(
      calendar: calendar,
      trainings: <TrainingSummary>[
        training(18, TrainingKind.gold, null),
        training(19, TrainingKind.cardio, CardioMode.zone2.name),
      ],
      now: DateTime(2027, 3, 19),
    );
    expect(progress.day(11, 3).status, ProgramDayStatus.done);
    expect(progress.day(11, 4).status, ProgramDayStatus.done);
    expect(progress.day(11, 5).status, ProgramDayStatus.rest);
  });
}

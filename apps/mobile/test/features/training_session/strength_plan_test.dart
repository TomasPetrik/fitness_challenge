import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a standard strength session counts sets and both rests', () {
    final plan = StrengthPlan.standard();
    // 3 lifts × 5 × 0:30, plus 4 set rests × 3:00 × 3, plus 2 exercise rests,
    // plus the one-minute cooldown after the last set.
    expect(plan.length, const Duration(minutes: 50, seconds: 30));
    expect(plan.third, StandardMove.strengthDeadlift);
    expect(plan.moves, <StandardMove>[
      StandardMove.strengthChin,
      StandardMove.strengthDip,
      StandardMove.strengthDeadlift,
    ]);
  });

  test('choosing a squat replaces only the third lift', () {
    const plan = StrengthPlan(
      third: StandardMove.strengthSquat,
      sets: 5,
      setLength: Duration(minutes: 1),
      setRest: Duration(minutes: 3),
      exerciseRest: Duration(minutes: 3),
    );
    expect(plan.moveAt(3), StandardMove.strengthSquat);
    expect(plan.moveAt(1), StandardMove.strengthChin);
  });

  test('strength starts with an open first set after start', () {
    final origin = DateTime.utc(2026, 1, 1);
    final ready = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.strength)
        .applyStrengthPlan(
          sets: 2,
          setLength: const Duration(seconds: 10),
          setRest: const Duration(seconds: 20),
          exerciseRest: const Duration(minutes: 3),
        );
    final opened = ready.start(origin, countIn: false).timer;
    expect(opened.segment, TimerSegment.work);
    expect(opened.strengthSetOpen, isTrue);
    expect(opened.round, 1);
    expect(opened.running, isTrue);
    expect(
      ready.completeStrengthSet(origin).timer,
      ready,
    );
  });

  test('a set ends on demand and the rest can be skipped', () {
    final origin = DateTime.utc(2026, 1, 1);
    final ready = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.strength)
        .applyStrengthPlan(
          sets: 2,
          setLength: const Duration(seconds: 10),
          setRest: const Duration(seconds: 20),
          exerciseRest: const Duration(minutes: 3),
        );
    expect(ready.shown(origin), Duration.zero);

    final started = ready.start(origin).timer;
    expect(started.segment, TimerSegment.work);
    expect(started.segmentEndsAt, isNull);
    expect(started.exercise, 1);
    expect(started.round, 1);

    final stillWorking = started.tick(origin.add(const Duration(seconds: 30)));
    expect(stillWorking.timer.segment, TimerSegment.work);

    final afterSet = started.completeStrengthSet(origin).timer;
    expect(afterSet.segment, TimerSegment.rest);
    expect(afterSet.strengthBetweenExercises, isFalse);
    expect(afterSet.held, const Duration(seconds: 20));

    final secondSet = afterSet.skipStrengthRest(origin).timer;
    expect(secondSet.segment, TimerSegment.work);
    expect(secondSet.round, 2);
    expect(secondSet.segmentEndsAt, isNull);

    final betweenLifts = secondSet.completeStrengthSet(origin).timer;
    expect(betweenLifts.segment, TimerSegment.rest);
    expect(betweenLifts.strengthBetweenExercises, isTrue);
    expect(betweenLifts.held, const Duration(minutes: 3));
  });

  test('the last set keeps one minute so the pulse can drop', () {
    final origin = DateTime.utc(2026, 1, 1);
    final lastSet = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.strength)
        .applyStrengthPlan(
          sets: 2,
          setLength: const Duration(seconds: 10),
          setRest: const Duration(seconds: 20),
          exerciseRest: const Duration(minutes: 3),
        )
        .start(origin)
        .timer
        .copyWith(exercise: 3, round: 2);

    final cooldown = lastSet.completeStrengthSet(origin).timer;
    expect(cooldown.segment, TimerSegment.rest);
    expect(cooldown.strengthCooldown, isTrue);
    expect(cooldown.strengthBetweenExercises, isFalse);
    expect(cooldown.running, isTrue);
    expect(cooldown.held, AdvancedTimer.strengthCooldownLength);
    expect(cooldown.shown(origin), const Duration(minutes: 1));

    final finished = cooldown
        .tick(origin.add(const Duration(minutes: 1)))
        .timer;
    expect(finished.segment, TimerSegment.finished);
    expect(finished.running, isFalse);
  });
}

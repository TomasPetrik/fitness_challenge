import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 6, 1, 8);

  AdvancedTimer beginWork({
    AdvancedTimer timer = const AdvancedTimer(),
    DateTime? at,
  }) {
    final origin = at ?? start;
    final intro = timer.start(origin).timer;
    return intro.tick(origin.add(Duration(seconds: timer.leadSeconds))).timer;
  }

  test('rest follows work and the last round has no rest', () {
    final running = beginWork();
    expect(running.segment, TimerSegment.work);
    expect(
      running.display(start.add(const Duration(seconds: 5))),
      const Duration(minutes: 2),
    );

    final resting = running.tick(
      start.add(const Duration(minutes: 2, seconds: 5)),
    );
    expect(resting.timer.segment, TimerSegment.rest);
    expect(resting.timer.round, 1);

    final finished = running.tick(
      start.add(const Duration(minutes: 22, seconds: 5)),
    );
    expect(finished.timer.segment, TimerSegment.finished);
    expect(finished.timer.running, isFalse);
    expect(finished.timer.round, 6);
  });

  test('a standard cooldown lasts as long as the rest', () {
    const timer = AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 10),
      rounds: 2,
      effortCooldown: true,
    );
    expect(timer.sessionLength, const Duration(seconds: 40));

    final running = beginWork(timer: timer);
    final cooldown = running.tick(start.add(const Duration(seconds: 35)));
    expect(cooldown.timer.standardCooldown, isTrue);
    expect(cooldown.timer.round, 2);
    expect(cooldown.timer.segment, TimerSegment.rest);
    expect(
      cooldown.timer.shown(start.add(const Duration(seconds: 35))),
      const Duration(seconds: 10),
    );
    expect(cooldown.phrases, <String>['cooldown']);

    final finished = cooldown.timer.tick(
      start.add(const Duration(seconds: 45)),
    );
    expect(finished.timer.segment, TimerSegment.finished);
    expect(finished.phrases, <String>['finish']);
  });

  test('opening a standard drops the sprint mark left by cardio', () {
    final sprint = const AdvancedTimer().applyCardioPlan(
      work: const Duration(seconds: 10),
      rest: const Duration(seconds: 50),
      rounds: 5,
      sprint: true,
    );
    expect(sprint.sprintCues, isTrue);
    expect(sprint.reset().sprintCues, isTrue);

    final standard = sprint.reset().withoutCardioMarks();
    expect(standard.sprintCues, isFalse);
    expect(standard.tempoCues, isFalse);
    expect(standard.restFirst, isFalse);
  });

  test('cardio starts easy and the effort ends the window', () {
    const timer = AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 20),
      rounds: 2,
      restFirst: true,
    );
    expect(timer.sessionLength, const Duration(seconds: 60));

    final intro = timer.start(start).timer;
    final easy = intro.tick(start.add(const Duration(seconds: 5))).timer;
    expect(easy.segment, TimerSegment.rest);
    expect(easy.round, 1);

    final effort = easy.tick(start.add(const Duration(seconds: 5 + 20))).timer;
    expect(effort.segment, TimerSegment.work);
    expect(effort.round, 1);

    final secondEasy = effort
        .tick(start.add(const Duration(seconds: 5 + 30)))
        .timer;
    expect(secondEasy.segment, TimerSegment.rest);
    expect(secondEasy.round, 2);

    final finished = intro.tick(start.add(const Duration(seconds: 5 + 60)));
    expect(finished.timer.segment, TimerSegment.finished);
  });

  test('a sprint says go, sprint, then easy, and skips halfway', () {
    const timer = AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 20),
      rounds: 2,
      restFirst: true,
      sprintCues: true,
    );
    final started = timer.start(start);
    expect(started.phrases, <String>['five']);

    final easy = started.timer.tick(start.add(const Duration(seconds: 5)));
    expect(easy.timer.segment, TimerSegment.rest);
    expect(easy.phrases, <String>['go']);

    final countdown = easy.timer.tick(start.add(const Duration(seconds: 20)));
    expect(countdown.phrases, <String>['five']);

    final sprint = countdown.timer.tick(start.add(const Duration(seconds: 25)));
    expect(sprint.timer.segment, TimerSegment.work);
    expect(sprint.phrases, <String>['sprint']);

    final halfway = sprint.timer.tick(start.add(const Duration(seconds: 30)));
    expect(halfway.phrases, isEmpty);

    final three = halfway.timer.tick(start.add(const Duration(seconds: 32)));
    expect(three.phrases, <String>['three']);
    final two = three.timer.tick(start.add(const Duration(seconds: 33)));
    expect(two.phrases, <String>['two']);
    final one = two.timer.tick(start.add(const Duration(seconds: 34)));
    expect(one.phrases, <String>['one']);

    final nextEasy = one.timer.tick(start.add(const Duration(seconds: 35)));
    expect(nextEasy.timer.segment, TimerSegment.rest);
    expect(nextEasy.timer.round, 2);
    expect(nextEasy.phrases, <String>['easy']);
  });

  test('tempo says easy, then go when the effort starts', () {
    const timer = AdvancedTimer(
      work: Duration(seconds: 15),
      rest: Duration(seconds: 20),
      rounds: 2,
      restFirst: true,
      tempoCues: true,
    );
    final easy = timer
        .start(start)
        .timer
        .tick(start.add(const Duration(seconds: 5)));
    expect(easy.phrases, <String>['easy']);

    final effort = easy.timer.tick(start.add(const Duration(seconds: 25)));
    expect(effort.timer.segment, TimerSegment.work);
    expect(effort.phrases, <String>['go']);

    final halfway = effort.timer.tick(start.add(const Duration(seconds: 33)));
    expect(halfway.phrases, isEmpty);

    final nextEasy = effort.timer.tick(start.add(const Duration(seconds: 40)));
    expect(nextEasy.timer.segment, TimerSegment.rest);
    expect(nextEasy.phrases, <String>['easy']);
  });

  test('sprint and tempo keep a one minute cooldown', () {
    const sprint = AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 20),
      rounds: 1,
      restFirst: true,
      sprintCues: true,
    );
    expect(sprint.sessionLength, const Duration(seconds: 90));

    final running = sprint.start(start).timer;
    final three = running.tick(start.add(const Duration(seconds: 32)));
    expect(three.timer.segment, TimerSegment.work);
    expect(three.phrases, <String>['three']);

    final cooldown = three.timer.tick(start.add(const Duration(seconds: 35)));
    expect(cooldown.timer.cardioCooldown, isTrue);
    expect(cooldown.timer.round, sprint.rounds);
    expect(cooldown.timer.segment, TimerSegment.rest);
    expect(
      cooldown.timer.shown(start.add(const Duration(seconds: 35))),
      const Duration(minutes: 1),
    );
    expect(cooldown.phrases, <String>['cooldown']);

    final finished = cooldown.timer.tick(
      start.add(const Duration(seconds: 95)),
    );
    expect(finished.timer.segment, TimerSegment.finished);
    expect(finished.phrases, <String>['finish']);

    const tempo = AdvancedTimer(
      work: Duration(seconds: 15),
      rest: Duration(seconds: 20),
      rounds: 1,
      restFirst: true,
      tempoCues: true,
    );
    expect(tempo.sessionLength, const Duration(seconds: 95));
    final tempoCool = tempo
        .start(start)
        .timer
        .tick(start.add(const Duration(seconds: 40)));
    expect(tempoCool.timer.cardioCooldown, isTrue);
  });

  test('easy cardio without sprint cues still says relax', () {
    const timer = AdvancedTimer(
      work: Duration(seconds: 15),
      rest: Duration(seconds: 20),
      restFirst: true,
    );
    final easy = timer
        .start(start)
        .timer
        .tick(start.add(const Duration(seconds: 5)));
    expect(easy.phrases, <String>['relax']);
  });

  test('cardio keeps the rest that closes the last window', () {
    const timer = AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 10),
      rounds: 2,
      restAfterLast: true,
    );
    expect(timer.sessionLength, const Duration(seconds: 40));

    final running = beginWork(timer: timer);
    final lastRest = running.tick(start.add(const Duration(seconds: 5 + 30)));
    expect(lastRest.timer.segment, TimerSegment.rest);
    expect(lastRest.timer.round, 2);

    final finished = running.tick(start.add(const Duration(seconds: 5 + 40)));
    expect(finished.timer.segment, TimerSegment.finished);
  });

  test('a late tick catches up to the segment still in progress', () {
    final running = beginWork();
    final caughtUp = running.tick(
      start.add(const Duration(minutes: 3, seconds: 5)),
    );

    expect(caughtUp.timer.segment, TimerSegment.rest);
    expect(
      caughtUp.timer.display(start.add(const Duration(minutes: 3, seconds: 5))),
      const Duration(minutes: 1),
    );
  });

  test('the opening countdown and the active-phase cues are spoken once', () {
    final started = const AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 10),
    ).start(start);
    expect(started.timer.segment, TimerSegment.intro);
    expect(started.phrases, <String>['five']);
    expect(started.timer.shown(start), const Duration(seconds: 5));

    final stillFive = started.timer.tick(
      start.add(const Duration(milliseconds: 800)),
    );
    expect(stillFive.phrases, isEmpty);
    expect(
      stillFive.timer.shown(start.add(const Duration(milliseconds: 800))),
      const Duration(seconds: 5),
    );

    final nextSecond = started.timer.tick(
      start.add(const Duration(seconds: 1)),
    );
    expect(nextSecond.phrases, <String>['four']);
    expect(
      nextSecond.timer.shown(start.add(const Duration(seconds: 1))),
      const Duration(seconds: 4),
    );
    expect(
      nextSecond.timer.tick(start.add(const Duration(seconds: 1))).phrases,
      isEmpty,
    );

    final workStart = start.add(const Duration(seconds: 5));
    final startedWork = started.timer.tick(workStart);
    expect(startedWork.phrases, <String>['go']);
    expect(
      startedWork.timer
          .tick(workStart.add(const Duration(milliseconds: 200)))
          .phrases,
      isEmpty,
    );
    final working = startedWork.timer;
    final halfway = working.tick(workStart.add(const Duration(seconds: 5)));
    expect(halfway.phrases, <String>['half way']);
    expect(
      halfway.timer.tick(workStart.add(const Duration(seconds: 6))).phrases,
      isEmpty,
    );

    final three = working.tick(workStart.add(const Duration(seconds: 7)));
    expect(three.phrases, <String>['three']);
    final one = three.timer.tick(workStart.add(const Duration(seconds: 9)));
    expect(one.phrases, <String>['one']);
  });

  test('rest says relax and then counts into the next round', () {
    final working = beginWork(
      timer: const AdvancedTimer(
        work: Duration(seconds: 10),
        rest: Duration(seconds: 10),
      ),
    );
    final workStart = start.add(const Duration(seconds: 5));
    final resting = working.tick(workStart.add(const Duration(seconds: 10)));
    expect(resting.timer.segment, TimerSegment.rest);
    expect(resting.phrases, <String>['relax']);

    final five = resting.timer.tick(workStart.add(const Duration(seconds: 15)));
    expect(five.phrases, <String>['five']);
    final one = five.timer.tick(workStart.add(const Duration(seconds: 19)));
    expect(one.phrases, <String>['one']);

    final nextWork = one.timer.tick(workStart.add(const Duration(seconds: 20)));
    expect(nextWork.timer.round, 2);
    expect(nextWork.timer.segment, TimerSegment.work);
    expect(nextWork.phrases, <String>['go']);

    const lastRound = AdvancedTimer(
      work: Duration(seconds: 10),
      rest: Duration(seconds: 10),
      rounds: 1,
    );
    final finished = beginWork(
      timer: lastRound,
    ).tick(start.add(const Duration(seconds: 15)));
    expect(finished.timer.segment, TimerSegment.finished);
    expect(finished.phrases, <String>['finish']);
  });

  test('total time skips the rest after the last round', () {
    const timer = AdvancedTimer(
      work: Duration(minutes: 1),
      rest: Duration(minutes: 1),
    );
    expect(timer.sessionLength, const Duration(minutes: 11));
    expect(timer.sessionProgress(start), 0);

    final working = beginWork(timer: timer);
    final duringWork = start.add(const Duration(seconds: 35));
    expect(working.sessionProgress(duringWork), closeTo(30 / 660, 0.0001));

    final finished = working.tick(
      start.add(const Duration(minutes: 11, seconds: 5)),
    );
    expect(finished.timer.sessionProgress(start), 1);
  });

  test('difficulty steps run from one minute to two minutes', () {
    expect(AdvancedTimer.difficultyLadder.first, const Duration(seconds: 60));
    expect(AdvancedTimer.difficultyLadder.last, const Duration(seconds: 120));
    expect(AdvancedTimer.difficultyLadder, hasLength(13));
    expect(
      AdvancedTimer.difficultyLadder[1] - AdvancedTimer.difficultyLadder[0],
      const Duration(seconds: 5),
    );
  });

  test('countdown finishes once and stopwatch keeps paused time', () {
    final countdown = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.countdown)
        .changeWork(const Duration(seconds: 30))
        .start(start)
        .timer
        .tick(start.add(const Duration(seconds: 35)));
    expect(countdown.timer.segment, TimerSegment.finished);

    final watch = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.stopwatch)
        .start(start);
    expect(watch.timer.segment, TimerSegment.intro);
    expect(watch.phrases, <String>['five']);
    final running = watch.timer
        .tick(start.add(const Duration(seconds: 5)))
        .timer;
    expect(running.segment, TimerSegment.work);
    final paused = running.pause(start.add(const Duration(seconds: 17))).timer;
    expect(
      paused.display(start.add(const Duration(minutes: 5))),
      const Duration(seconds: 12),
    );
  });

  test('a plain stopwatch starts counting without a countdown', () {
    final watch = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.stopwatch)
        .start(start, countIn: false);
    expect(watch.timer.segment, TimerSegment.work);
    expect(watch.phrases, isEmpty);
    expect(watch.timer.display(start), Duration.zero);
    final later = watch.timer.display(start.add(const Duration(seconds: 12)));
    expect(later, const Duration(seconds: 12));
  });

  test('settings stay fixed while the timer is running', () {
    final running = beginWork();
    expect(running.changeRounds(3).rounds, 6);
    expect(running.reset().segment, TimerSegment.ready);
    expect(running.reset().rounds, 6);
  });

  test('the screen stays awake only after the timer has started', () {
    const ready = AdvancedTimer();
    expect(ready.keepsScreenAwake, isFalse);

    final intro = ready.start(start).timer;
    expect(intro.segment, TimerSegment.intro);
    expect(intro.keepsScreenAwake, isTrue);

    final work = beginWork();
    expect(work.keepsScreenAwake, isTrue);

    final paused = work.pause(start.add(const Duration(seconds: 8))).timer;
    expect(paused.keepsScreenAwake, isFalse);

    expect(work.reset().keepsScreenAwake, isFalse);

    final finished = work
        .tick(start.add(const Duration(minutes: 22, seconds: 5)))
        .timer;
    expect(finished.segment, TimerSegment.finished);
    expect(finished.keepsScreenAwake, isFalse);
  });

  test('an EMOM minute and its break fill the ring', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseCount(2)
        .changeEmomsPerExercise(1)
        .changeExerciseBreak(const Duration(seconds: 20));
    final work = timer
        .start(start)
        .timer
        .tick(start.add(Duration(seconds: timer.leadSeconds)))
        .timer;
    final workStart = start.add(Duration(seconds: timer.leadSeconds));
    expect(work.segmentProgress(workStart), 0);
    expect(
      work.segmentProgress(workStart.add(const Duration(seconds: 30))),
      closeTo(0.5, 0.02),
    );

    final rest = work.tick(workStart.add(const Duration(seconds: 60))).timer;
    expect(rest.segment, TimerSegment.rest);
    expect(
      rest.segmentProgress(workStart.add(const Duration(seconds: 70))),
      closeTo(0.5, 0.02),
    );
  });

  test('five exercises of ten EMOMs last fifty minutes', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseCount(5);
    expect(timer.emomsPerExercise, 10);
    expect(timer.exerciseBreak, Duration.zero);
    expect(timer.sessionLength, const Duration(minutes: 50));
  });

  test('an EMOM break keeps a length set in seconds', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseBreak(const Duration(seconds: 15));
    expect(timer.exerciseBreak, const Duration(seconds: 15));
    expect(
      timer.changeExerciseCount(3).sessionLength,
      const Duration(minutes: 30, seconds: 30),
    );
  });

  test('EMOM can insert a break between exercises', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseCount(2)
        .changeEmomsPerExercise(2)
        .changeExerciseBreak(const Duration(minutes: 1));
    expect(timer.sessionLength, const Duration(minutes: 5));

    final started = timer.start(start).timer;
    final firstMinuteDone = started.tick(
      start.add(Duration(seconds: timer.leadSeconds + 60)),
    );
    expect(firstMinuteDone.timer.exercise, 1);
    expect(firstMinuteDone.timer.round, 2);

    final breakStart = firstMinuteDone.timer.tick(
      start.add(Duration(seconds: timer.leadSeconds + 120)),
    );
    expect(breakStart.timer.segment, TimerSegment.rest);

    final secondExercise = breakStart.timer.tick(
      start.add(Duration(seconds: timer.leadSeconds + 180)),
    );
    expect(secondExercise.timer.segment, TimerSegment.work);
    expect(secondExercise.timer.exercise, 2);
    expect(secondExercise.timer.round, 1);
  });

  test('each exercise can keep its own EMOM count', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .applyEmomPlan(
          counts: const <int>[1, 3],
          exerciseBreak: const Duration(seconds: 15),
        );
    expect(timer.emomMinuteTotal, 4);
    expect(timer.emomOverallMinute, 1);
    final secondMinute = timer.copyWith(exercise: 2, round: 2);
    expect(secondMinute.emomOverallMinute, 3);
    expect(timer.sessionLength, const Duration(minutes: 4, seconds: 15));
    expect(timer.emomsFor(1), 1);
    expect(timer.emomsFor(2), 3);

    final started = timer.start(start).timer;
    final secondExercise = started.tick(
      start.add(Duration(seconds: timer.leadSeconds + 60)),
    );
    expect(secondExercise.timer.segment, TimerSegment.rest);

    final work = secondExercise.timer.tick(
      start.add(Duration(seconds: timer.leadSeconds + 75)),
    );
    expect(work.timer.segment, TimerSegment.work);
    expect(work.timer.exercise, 2);
    expect(work.timer.round, 1);
    expect(work.timer.emomsFor(work.timer.exercise), 3);
  });

  test('EMOM without a break goes straight to the next exercise', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseCount(2)
        .changeEmomsPerExercise(1);
    final started = timer.start(start).timer;
    final next = started.tick(
      start.add(Duration(seconds: timer.leadSeconds + 60)),
    );
    expect(next.timer.segment, TimerSegment.work);
    expect(next.timer.exercise, 2);
    expect(next.timer.round, 1);
  });

  test('the last EMOM minute finishes the session with no cooldown', () {
    final timer = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseCount(1)
        .changeEmomsPerExercise(1);
    expect(timer.sessionLength, const Duration(minutes: 1));

    final started = timer.start(start).timer;
    final finished = started.tick(
      start.add(Duration(seconds: timer.leadSeconds + 60)),
    );
    expect(finished.timer.segment, TimerSegment.finished);
    expect(finished.timer.emomCooldown, isFalse);
    expect(finished.phrases, <String>['finish']);
    expect(finished.pieces, hasLength(1));
    expect(finished.pieces.single.work, isTrue);
    expect(finished.pieces.single.prescribedSeconds, 60);
  });

  test('a late wake does not push the next second', () {
    final ends = start.add(const Duration(seconds: 5));
    expect(
      AdvancedTimer.delayUntilNextSecond(start, ends),
      const Duration(seconds: 1),
    );
    expect(
      AdvancedTimer.delayUntilNextSecond(
        start.add(const Duration(milliseconds: 800)),
        ends,
      ),
      const Duration(milliseconds: 200),
    );
    expect(
      AdvancedTimer.delayUntilNextSecond(
        start.add(const Duration(seconds: 1)),
        ends,
      ),
      const Duration(seconds: 1),
    );
    expect(
      AdvancedTimer.delayUntilNextSecond(
        start.add(const Duration(seconds: 6)),
        ends,
      ),
      const Duration(milliseconds: 200),
    );
  });
}

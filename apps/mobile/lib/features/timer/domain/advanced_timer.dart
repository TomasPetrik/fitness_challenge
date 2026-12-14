enum AdvancedTimerMode { interval, countdown, stopwatch, emom, strength }

/// Sets of every lift, rest after each set except the last of a lift,
/// one rest between lifts, and a one-minute cooldown after the final set.
Duration strengthSessionLength({
  required int exercises,
  required int sets,
  required Duration setLength,
  required Duration setRest,
  required Duration exerciseRest,
}) {
  final setRests = sets > 1 ? sets - 1 : 0;
  final exerciseRests = exercises > 1 ? exercises - 1 : 0;
  return setLength * sets * exercises +
      setRest * setRests * exercises +
      exerciseRest * exerciseRests +
      AdvancedTimer.strengthCooldownLength;
}

enum TimerSegment { ready, intro, work, rest, finished }

/// Work and rest intervals, a single countdown, or a stopwatch.
///
/// Interval rounds follow the competition rule: rest sits between rounds,
/// and the last round does not add another rest.
final class AdvancedTimer {
  const AdvancedTimer({
    this.mode = AdvancedTimerMode.interval,
    this.work = const Duration(minutes: 2),
    this.rest = const Duration(minutes: 2),
    this.rounds = 6,
    this.restAfterLast = false,
    this.restFirst = false,
    this.sprintCues = false,
    this.tempoCues = false,
    this.cooldown = false,
    this.effortCooldown = false,
    this.exerciseCount = 1,
    this.emomsPerExercise = defaultEmomsPerExercise,
    this.emomCounts = const <int>[],
    this.exercise = 1,
    this.exerciseBreak = Duration.zero,
    this.leadSeconds = 5,
    this.round = 1,
    this.segment = TimerSegment.ready,
    this.running = false,
    this.segmentEndsAt,
    this.held = const Duration(minutes: 2),
    this.elapsed = Duration.zero,
    this.runningSince,
    this.sound = true,
    this.vibrate = false,
    this.spokenCues = const <String>[],
  });

  static const int minimumRounds = 1;
  static const int maximumRounds = 12;

  /// Cardio windows can fill 30 minutes down to a 1:30 repeat, which is 20.
  static const int maximumCardioRounds = 20;
  static const int defaultEmomsPerExercise = 10;
  static const int minimumExercises = 1;
  static const int maximumExercises = 12;
  static const int minimumEmoms = 1;
  static const int maximumEmoms = 20;
  static const Duration emomMinute = Duration(minutes: 1);
  static const Duration maximumExerciseBreak = Duration(minutes: 5);
  static const int minimumLead = 3;
  static const int maximumLead = 10;
  static const Duration step = Duration(seconds: 5);
  static const Duration minimumSpan = Duration(seconds: 5);
  static const Duration maximumSpan = Duration(minutes: 10);

  /// Work durations from 1:00 to 2:00. A longer step is a harder session.
  static const List<Duration> difficultyLadder = <Duration>[
    Duration(seconds: 60),
    Duration(seconds: 65),
    Duration(seconds: 70),
    Duration(seconds: 75),
    Duration(seconds: 80),
    Duration(seconds: 85),
    Duration(seconds: 90),
    Duration(seconds: 95),
    Duration(seconds: 100),
    Duration(seconds: 105),
    Duration(seconds: 110),
    Duration(seconds: 115),
    Duration(seconds: 120),
  ];

  final AdvancedTimerMode mode;
  final Duration work;
  final Duration rest;
  final int rounds;

  /// Cardio keeps the rest that finishes the last window. Other intervals
  /// end when the last work ends.
  final bool restAfterLast;

  /// Cardio starts each window easy. The sprint or the effort comes at the end.
  final bool restFirst;

  /// A 10 s sprint speaks go, sprint, and easy, and stays quiet at halfway.
  final bool sprintCues;

  /// Tempo speaks easy, then go, and stays quiet at halfway.
  final bool tempoCues;

  /// The minute after the last sprint or tempo effort. The round stays put.
  final bool cooldown;

  /// Gold, silver, and bronze keep one more rest after the last effort,
  /// as long as the rests between exercises, so the pulse drop is recorded.
  final bool effortCooldown;
  final int exerciseCount;
  final int emomsPerExercise;

  /// Minutes for each exercise, in order. Empty keeps one count for every exercise.
  final List<int> emomCounts;
  final int exercise;
  final Duration exerciseBreak;
  final int leadSeconds;
  final int round;
  final TimerSegment segment;
  final bool running;
  final DateTime? segmentEndsAt;
  final Duration held;
  final Duration elapsed;
  final DateTime? runningSince;
  final bool sound;
  final bool vibrate;
  final List<String> spokenCues;

  bool get canEdit => !running && segment == TimerSegment.ready;

  /// Exercises in this EMOM. A custom list replaces the single exercise count.
  int get emomExerciseTotal =>
      emomCounts.isEmpty ? exerciseCount : emomCounts.length;

  /// Minutes of one exercise. [exerciseNumber] starts at 1.
  int emomsFor(int exerciseNumber) {
    final index = exerciseNumber - 1;
    if (index >= 0 && index < emomCounts.length) {
      return emomCounts[index];
    }
    return emomsPerExercise;
  }

  int get emomMinuteTotal {
    if (emomCounts.isEmpty) {
      return exerciseCount * emomsPerExercise;
    }
    var sum = 0;
    for (final count in emomCounts) {
      sum += count;
    }
    return sum;
  }

  /// Minutes from the first exercise through [exerciseNumber], inclusive.
  int emomMinutesThrough(int exerciseNumber) {
    var sum = 0;
    final last = exerciseNumber.clamp(0, emomExerciseTotal);
    for (var number = 1; number <= last; number++) {
      sum += emomsFor(number);
    }
    return sum;
  }

  /// The minute now playing, counted from the start of the session.
  int get emomOverallMinute {
    final minute = emomMinutesThrough(exercise - 1) + round;
    final total = emomMinuteTotal;
    if (minute < 1) {
      return 1;
    }
    if (total > 0 && minute > total) {
      return total;
    }
    return minute;
  }

  /// Work for every round, rest only between rounds.
  Duration get sessionLength {
    if (mode == AdvancedTimerMode.emom) {
      final breaks = emomExerciseTotal > 1 ? emomExerciseTotal - 1 : 0;
      return Duration(minutes: emomMinuteTotal) +
          (exerciseBreak * breaks) +
          emomMinute;
    }
    if (mode == AdvancedTimerMode.strength) {
      return strengthSessionLength(
        exercises: exerciseCount,
        sets: rounds,
        setLength: work,
        setRest: rest,
        exerciseRest: exerciseBreak,
      );
    }
    final rests = restAfterLast || restFirst
        ? rounds
        : rounds > 1
        ? rounds - 1
        : 0;
    final intervals = Duration(
      microseconds: work.inMicroseconds * rounds + rest.inMicroseconds * rests,
    );
    if (sprintCues || tempoCues) {
      return intervals + cardioCooldownLength;
    }
    if (effortCooldown) {
      return intervals + rest;
    }
    return intervals;
  }

  /// True while the rest after the last set of an exercise is running.
  bool get strengthBetweenExercises =>
      mode == AdvancedTimerMode.strength &&
      segment == TimerSegment.rest &&
      round >= rounds &&
      exercise < exerciseCount;

  /// True during the minute after the final set, kept for the pulse drop.
  bool get strengthCooldown =>
      mode == AdvancedTimerMode.strength &&
      segment == TimerSegment.rest &&
      round >= rounds &&
      exercise >= exerciseCount;

  /// The minute after the last sprint or tempo effort.
  bool get cardioCooldown =>
      cooldown && segment == TimerSegment.rest && (sprintCues || tempoCues);

  /// The minute after the last gold, silver, or bronze effort.
  bool get standardCooldown =>
      cooldown &&
      effortCooldown &&
      segment == TimerSegment.rest &&
      !sprintCues &&
      !tempoCues;

  /// The minute after the last EMOM effort, kept for the pulse drop.
  bool get emomCooldown =>
      mode == AdvancedTimerMode.emom &&
      cooldown &&
      segment == TimerSegment.rest;

  /// Share of [sessionLength] already spent. The opening countdown stays at 0.
  double sessionProgress(DateTime now) {
    final total = sessionLength.inMicroseconds;
    if (total <= 0 ||
        (mode != AdvancedTimerMode.interval &&
            mode != AdvancedTimerMode.emom &&
            mode != AdvancedTimerMode.strength)) {
      return 0;
    }
    final elapsed = _sessionElapsed(now).inMicroseconds;
    if (elapsed <= 0) {
      return 0;
    }
    if (elapsed >= total) {
      return 1;
    }
    return elapsed / total;
  }

  /// A strength set stays open until the lifter marks it done.
  bool get strengthSetOpen =>
      mode == AdvancedTimerMode.strength &&
      segment == TimerSegment.work &&
      segmentEndsAt == null;

  /// Share of the current minute, break, or countdown already spent.
  double segmentProgress(DateTime now) {
    if (mode == AdvancedTimerMode.stopwatch && segment != TimerSegment.intro) {
      return running || elapsed > Duration.zero ? 1 : 0;
    }
    if (strengthSetOpen) {
      return 0;
    }
    if (segment == TimerSegment.finished) {
      return 1;
    }
    final span = _segmentSpan();
    if (span <= Duration.zero) {
      return 0;
    }
    final remaining = display(now);
    if (remaining >= span) {
      return 0;
    }
    if (remaining <= Duration.zero) {
      return 1;
    }
    return (span - remaining).inMicroseconds / span.inMicroseconds;
  }

  Duration _segmentSpan() {
    switch (segment) {
      case TimerSegment.work:
        return mode == AdvancedTimerMode.emom ? emomMinute : work;
      case TimerSegment.rest:
        if (cardioCooldown) {
          return cardioCooldownLength;
        }
        if (standardCooldown) {
          return rest;
        }
        if (emomCooldown) {
          return emomMinute;
        }
        if (mode == AdvancedTimerMode.emom) {
          return exerciseBreak;
        }
        if (mode == AdvancedTimerMode.strength) {
          return _strengthRestSpan();
        }
        return rest;
      case TimerSegment.intro:
        return Duration(seconds: leadSeconds);
      case TimerSegment.ready:
      case TimerSegment.finished:
        return Duration.zero;
    }
  }

  Duration _sessionElapsed(DateTime now) {
    if (mode == AdvancedTimerMode.emom) {
      return _emomElapsed(now);
    }
    if (mode == AdvancedTimerMode.strength) {
      return _strengthElapsed(now);
    }
    if (segment == TimerSegment.finished) {
      return sessionLength;
    }
    if (segment != TimerSegment.work && segment != TimerSegment.rest) {
      return Duration.zero;
    }
    final before = Duration(
      microseconds: (work.inMicroseconds + rest.inMicroseconds) * (round - 1),
    );
    final remaining = display(now);
    if (cardioCooldown || standardCooldown) {
      final rests = restFirst || restAfterLast
          ? rounds
          : rounds > 1
          ? rounds - 1
          : 0;
      final block = Duration(
        microseconds:
            work.inMicroseconds * rounds + rest.inMicroseconds * rests,
      );
      final cooldown = standardCooldown ? rest : cardioCooldownLength;
      final into = cooldown - remaining;
      return block + (into.isNegative ? Duration.zero : into);
    }
    if (segment == TimerSegment.work) {
      final done = work - remaining;
      return before + (done.isNegative ? Duration.zero : done);
    }
    final restDone = rest - remaining;
    return before + work + (restDone.isNegative ? Duration.zero : restDone);
  }

  Duration _emomElapsed(DateTime now) {
    if (segment == TimerSegment.finished) {
      return sessionLength;
    }
    if (segment != TimerSegment.work && segment != TimerSegment.rest) {
      return Duration.zero;
    }
    final previous = exercise - 1;
    var elapsed =
        (emomMinute * emomMinutesThrough(previous)) +
        (exerciseBreak * previous);
    final remaining = display(now);
    if (segment == TimerSegment.work) {
      final intoMinute = emomMinute - remaining;
      elapsed += emomMinute * (round - 1);
      return elapsed + (intoMinute.isNegative ? Duration.zero : intoMinute);
    }
    elapsed += emomMinute * emomsFor(exercise);
    final span = emomCooldown ? emomMinute : exerciseBreak;
    final intoRest = span - remaining;
    return elapsed + (intoRest.isNegative ? Duration.zero : intoRest);
  }

  Duration _strengthElapsed(DateTime now) {
    if (segment == TimerSegment.finished) {
      return sessionLength;
    }
    if (segment != TimerSegment.work && segment != TimerSegment.rest) {
      return Duration.zero;
    }
    final setRests = rounds > 1 ? rounds - 1 : 0;
    final setBlock = work * rounds + rest * setRests;
    final completed = exercise - 1;
    var elapsed = setBlock * completed + exerciseBreak * completed;
    elapsed += (work + rest) * (round - 1);
    final remaining = display(now);
    if (segment == TimerSegment.work) {
      if (strengthSetOpen) {
        return elapsed + remaining;
      }
      final done = work - remaining;
      return elapsed + (done.isNegative ? Duration.zero : done);
    }
    elapsed += work;
    final span = _strengthRestSpan();
    final intoRest = span - remaining;
    return elapsed + (intoRest.isNegative ? Duration.zero : intoRest);
  }

  /// Rest after a set, the longer break after a lift, or the final cooldown.
  Duration _strengthRestSpan() {
    if (round >= rounds && exercise >= exerciseCount) {
      return strengthCooldownLength;
    }
    if (round >= rounds) {
      return exerciseBreak;
    }
    return rest;
  }

  Duration display(DateTime now) {
    if (strengthSetOpen) {
      return Duration.zero;
    }
    if (mode == AdvancedTimerMode.stopwatch && segment == TimerSegment.intro) {
      if (running && segmentEndsAt != null) {
        final left = segmentEndsAt!.difference(now);
        return left.isNegative ? Duration.zero : left;
      }
      return held;
    }
    if (mode == AdvancedTimerMode.stopwatch) {
      if (!running || runningSince == null) {
        return elapsed;
      }
      return elapsed + now.difference(runningSince!);
    }
    if (running && segmentEndsAt != null) {
      final left = segmentEndsAt!.difference(now);
      return left.isNegative ? Duration.zero : left;
    }
    return held;
  }

  /// Whole seconds a countdown shows. 4.2 s left stays on 5 until it hits 4.
  Duration shown(DateTime now) {
    if ((mode == AdvancedTimerMode.stopwatch &&
            segment != TimerSegment.intro) ||
        strengthSetOpen) {
      return display(now);
    }
    return Duration(seconds: _secondsLeft(now));
  }

  /// The face is moving, so paint it from the wall clock.
  bool get followsWallClock {
    if (!running || strengthSetOpen) {
      return false;
    }
    if (mode == AdvancedTimerMode.stopwatch) {
      if (segment == TimerSegment.intro) {
        return segmentEndsAt != null;
      }
      return runningSince != null;
    }
    return segmentEndsAt != null;
  }

  /// Time until the next whole second of a segment that ends at [segmentEndsAt].
  ///
  /// Measured from [now], so a late wake does not push the ones after it.
  /// An exact whole second waits for the following one: that boundary was
  /// just handled.
  static Duration delayUntilNextSecond(DateTime now, DateTime segmentEndsAt) {
    final left = segmentEndsAt.difference(now).inMicroseconds;
    if (left <= 0) {
      return const Duration(milliseconds: 200);
    }
    final intoSecond = left % Duration.microsecondsPerSecond;
    if (intoSecond == 0) {
      return const Duration(seconds: 1);
    }
    return Duration(microseconds: intoSecond);
  }

  AdvancedTimer changeMode(AdvancedTimerMode next) {
    if (!canEdit || next == mode) {
      return this;
    }
    return AdvancedTimer(
      mode: next,
      work: work,
      rest: rest,
      rounds: rounds,
      exerciseCount: exerciseCount,
      emomsPerExercise: emomsPerExercise,
      exerciseBreak: exerciseBreak,
      leadSeconds: leadSeconds,
      sound: sound,
      vibrate: vibrate,
      held:
          next == AdvancedTimerMode.stopwatch ||
              next == AdvancedTimerMode.strength
          ? Duration.zero
          : next == AdvancedTimerMode.emom
          ? emomMinute
          : work,
    );
  }

  AdvancedTimer changeWork(Duration next) {
    if (!canEdit) {
      return this;
    }
    final duration = _clampSpan(next);
    return copyWith(work: duration, held: duration);
  }

  AdvancedTimer changeRest(Duration next) {
    if (!canEdit) {
      return this;
    }
    return copyWith(rest: _clampSpan(next));
  }

  AdvancedTimer changeRounds(int next) {
    if (!canEdit) {
      return this;
    }
    return copyWith(rounds: next.clamp(minimumRounds, maximumRounds));
  }

  AdvancedTimer changeLead(int seconds) {
    if (!canEdit) {
      return this;
    }
    return copyWith(leadSeconds: seconds.clamp(minimumLead, maximumLead));
  }

  AdvancedTimer changeExerciseCount(int next) {
    if (!canEdit || mode != AdvancedTimerMode.emom) {
      return this;
    }
    return copyWith(
      exerciseCount: next.clamp(minimumExercises, maximumExercises),
      emomCounts: const <int>[],
    );
  }

  /// One EMOM count per exercise, in the chosen order, plus the shared break.
  AdvancedTimer applyEmomPlan({
    required List<int> counts,
    required Duration exerciseBreak,
  }) {
    if (!canEdit || mode != AdvancedTimerMode.emom || counts.isEmpty) {
      return this;
    }
    final clean = <int>[
      for (final count in counts.take(maximumExercises))
        count.clamp(minimumEmoms, maximumEmoms),
    ];
    var peak = clean.first;
    for (final count in clean) {
      if (count > peak) {
        peak = count;
      }
    }
    return copyWith(
      exerciseCount: clean.length,
      emomsPerExercise: peak,
      emomCounts: clean,
    ).changeExerciseBreak(exerciseBreak);
  }

  AdvancedTimer changeEmomsPerExercise(int next) {
    if (!canEdit || mode != AdvancedTimerMode.emom) {
      return this;
    }
    return copyWith(
      emomsPerExercise: next.clamp(minimumEmoms, maximumEmoms),
      emomCounts: const <int>[],
    );
  }

  AdvancedTimer changeExerciseBreak(Duration next) {
    if (!canEdit || mode != AdvancedTimerMode.emom) {
      return this;
    }
    if (next <= Duration.zero) {
      return copyWith(exerciseBreak: Duration.zero);
    }
    final stepSeconds = step.inSeconds;
    var seconds = next.inSeconds.clamp(
      minimumSpan.inSeconds,
      maximumExerciseBreak.inSeconds,
    );
    seconds -= seconds % stepSeconds;
    if (seconds < minimumSpan.inSeconds) {
      seconds = minimumSpan.inSeconds;
    }
    return copyWith(exerciseBreak: Duration(seconds: seconds));
  }

  /// Three lifts, each with [sets] of [setLength], then the two rests.
  AdvancedTimer applyStrengthPlan({
    required int sets,
    required Duration setLength,
    required Duration setRest,
    required Duration exerciseRest,
  }) {
    if (!canEdit || mode != AdvancedTimerMode.strength) {
      return this;
    }
    final cleanSets = sets.clamp(minimumRounds, maximumRounds);
    final lifting = _clampSpan(setLength);
    return copyWith(
      exerciseCount: strengthExerciseCount,
      rounds: cleanSets,
      work: lifting,
      rest: _clampSpan(setRest),
      exerciseBreak: _clampSpan(exerciseRest),
      exercise: 1,
      round: 1,
      held: Duration.zero,
    );
  }

  AdvancedTimer toggleSound() => copyWith(sound: !sound);

  AdvancedTimer toggleVibrate() => copyWith(vibrate: !vibrate);

  AdvancedTimer applyPreset({required Duration work, required Duration rest}) {
    if (!canEdit || mode != AdvancedTimerMode.interval) {
      return this;
    }
    final active = _clampSpan(work);
    return copyWith(
      work: active,
      rest: _clampSpan(rest),
      held: active,
      rounds: 6,
    );
  }

  TimerStep start(DateTime now, {bool countIn = true}) {
    if (running) {
      return TimerStep(this);
    }
    if (mode == AdvancedTimerMode.stopwatch) {
      if (segment == TimerSegment.intro) {
        final resumed = copyWith(running: true, segmentEndsAt: now.add(held));
        return _withCues(resumed, now);
      }
      if (segment == TimerSegment.work) {
        return TimerStep(
          copyWith(
            running: true,
            runningSince: now,
            segment: TimerSegment.work,
          ),
        );
      }
      if (!countIn) {
        return TimerStep(
          copyWith(
            running: true,
            segment: TimerSegment.work,
            round: 1,
            runningSince: now,
            elapsed: Duration.zero,
            held: Duration.zero,
            clearSegmentEndsAt: true,
            spokenCues: const <String>[],
          ),
        );
      }
      final lead = Duration(seconds: leadSeconds);
      final started = copyWith(
        running: true,
        segment: TimerSegment.intro,
        round: 1,
        held: lead,
        segmentEndsAt: now.add(lead),
        elapsed: Duration.zero,
        clearRunningSince: true,
        spokenCues: const <String>[],
      );
      return _withCues(started, now);
    }
    if (mode == AdvancedTimerMode.strength && segment == TimerSegment.work) {
      return _withCues(
        copyWith(running: true, runningSince: now, clearSegmentEndsAt: true),
        now,
      );
    }
    if (segment == TimerSegment.intro ||
        segment == TimerSegment.work ||
        segment == TimerSegment.rest) {
      final resumed = copyWith(running: true, segmentEndsAt: now.add(held));
      return _withCues(resumed, now);
    }
    if (mode == AdvancedTimerMode.strength) {
      return _withCues(_openStrengthSet(at: now, exercise: 1, round: 1), now);
    }
    final lead = Duration(seconds: leadSeconds);
    final started = copyWith(
      running: true,
      segment: TimerSegment.intro,
      round: 1,
      held: lead,
      segmentEndsAt: now.add(lead),
      elapsed: Duration.zero,
      spokenCues: const <String>[],
    );
    return _withCues(started, now);
  }

  TimerStep pause(DateTime now) {
    if (!running) {
      return TimerStep(this);
    }
    final List<TimedPiece> pieces = _closed(<TimedPiece?>[closingPiece(now)]);
    if ((mode == AdvancedTimerMode.stopwatch &&
            segment != TimerSegment.intro) ||
        strengthSetOpen) {
      return TimerStep(
        copyWith(
          running: false,
          elapsed: display(now),
          clearRunningSince: true,
        ),
        pieces: pieces,
      );
    }
    return TimerStep(
      copyWith(running: false, held: display(now), clearSegmentEndsAt: true),
      pieces: pieces,
    );
  }

  /// Ends the strength set and starts the rest, or the final cooldown.
  ///
  /// The set itself has no clock. From the opening screen this goes straight
  /// to the rest countdown. The last set keeps one minute so the pulse drop
  /// still has a window.
  TimerStep completeStrengthSet(DateTime now) {
    if (mode != AdvancedTimerMode.strength) {
      return TimerStep(this);
    }
    final open = strengthSetOpen
        ? this
        : segment == TimerSegment.ready
        ? _openStrengthSet(at: now, exercise: 1, round: 1)
        : null;
    if (open == null) {
      return TimerStep(this);
    }
    return open._withCues(
      open._advanceStrength(now),
      now,
      pieces: _closed(<TimedPiece?>[open.closingPiece(now)]),
    );
  }

  /// Leaves the strength rest early and opens the next set.
  TimerStep skipStrengthRest(DateTime now) {
    if (mode != AdvancedTimerMode.strength || segment != TimerSegment.rest) {
      return TimerStep(this);
    }
    return _withCues(
      _advanceStrength(now),
      now,
      pieces: _closed(<TimedPiece?>[closingPiece(now)]),
    );
  }

  AdvancedTimer applyCardioPlan({
    required Duration work,
    required Duration rest,
    required int rounds,
    bool sprint = false,
    bool tempo = false,
  }) {
    if (!canEdit) {
      return this;
    }
    final cleanWork = _clampSpan(work);
    return copyWith(
      mode: AdvancedTimerMode.interval,
      work: cleanWork,
      rest: _clampSpan(rest),
      rounds: rounds.clamp(minimumRounds, maximumCardioRounds),
      held: cleanWork,
      restAfterLast: false,
      restFirst: true,
      sprintCues: sprint,
      tempoCues: tempo && !sprint,
      cooldown: false,
      effortCooldown: false,
    );
  }

  /// Drops the cardio-only interval marks. Gold, silver, and bronze share the
  /// interval mode, so a previous sprint would otherwise stay on the dial.
  AdvancedTimer withoutCardioMarks() {
    if (!canEdit) {
      return this;
    }
    return copyWith(
      restFirst: false,
      restAfterLast: false,
      sprintCues: false,
      tempoCues: false,
      cooldown: false,
    );
  }

  AdvancedTimer reset() {
    return AdvancedTimer(
      mode: mode,
      work: work,
      rest: rest,
      rounds: rounds,
      restAfterLast: restAfterLast,
      restFirst: restFirst,
      sprintCues: sprintCues,
      tempoCues: tempoCues,
      effortCooldown: effortCooldown,
      exerciseCount: exerciseCount,
      emomsPerExercise: emomsPerExercise,
      emomCounts: emomCounts,
      exerciseBreak: exerciseBreak,
      leadSeconds: leadSeconds,
      sound: sound,
      vibrate: vibrate,
      held:
          mode == AdvancedTimerMode.stopwatch ||
              mode == AdvancedTimerMode.strength
          ? Duration.zero
          : mode == AdvancedTimerMode.emom
          ? emomMinute
          : work,
    );
  }

  TimerStep tick(DateTime now) {
    if (!running ||
        (mode == AdvancedTimerMode.stopwatch &&
            segment != TimerSegment.intro)) {
      return TimerStep(this);
    }
    var current = this;
    final List<TimedPiece> pieces = <TimedPiece>[];
    var guard = 0;
    final guardLimit = switch (mode) {
      AdvancedTimerMode.emom => emomMinuteTotal + emomExerciseTotal + 4,
      AdvancedTimerMode.strength =>
        exerciseCount * rounds * 2 + exerciseCount + 4,
      _ => rounds * 2 + 6,
    };
    while (current.segmentEndsAt != null &&
        !now.isBefore(current.segmentEndsAt!) &&
        guard < guardLimit) {
      final TimedPiece? piece = current.closingPiece(current.segmentEndsAt!);
      if (piece != null) {
        pieces.add(piece);
      }
      current = current._advance();
      guard++;
    }
    return _withCues(current, now, pieces: pieces);
  }

  /// The work or rest that is running now, closed at [endedAt].
  ///
  /// A pause or an early skip passes the current time. A finished minute
  /// passes the instant the timer reached.
  TimedPiece? closingPiece(DateTime endedAt) {
    if (segment != TimerSegment.work && segment != TimerSegment.rest) {
      return null;
    }
    final DateTime? started = _pieceStarted();
    if (started == null || !endedAt.isAfter(started)) {
      return null;
    }
    final bool station = mode == AdvancedTimerMode.interval;
    final int exerciseIndex = station ? round - 1 : exercise - 1;
    final int roundIndex = station ? 0 : round - 1;
    return TimedPiece(
      work: segment == TimerSegment.work,
      exercise: exerciseIndex < 0 ? 0 : exerciseIndex,
      round: roundIndex < 0 ? 0 : roundIndex,
      startedAt: started,
      endedAt: endedAt,
      prescribedSeconds: strengthSetOpen
          ? endedAt.difference(started).inSeconds
          : _segmentSpan().inSeconds,
    );
  }

  DateTime? _pieceStarted() {
    if (strengthSetOpen) {
      return runningSince;
    }
    final DateTime? ends = segmentEndsAt;
    if (ends == null) {
      return null;
    }
    return ends.subtract(held);
  }

  AdvancedTimer _advance() {
    final endedAt = segmentEndsAt!;
    if (mode == AdvancedTimerMode.emom) {
      return _advanceEmom(endedAt);
    }
    if (mode == AdvancedTimerMode.strength) {
      return _advanceStrength(endedAt);
    }
    if (mode == AdvancedTimerMode.stopwatch && segment == TimerSegment.intro) {
      return copyWith(
        running: true,
        segment: TimerSegment.work,
        elapsed: Duration.zero,
        runningSince: endedAt,
        held: Duration.zero,
        clearSegmentEndsAt: true,
        spokenCues: const <String>[],
      );
    }
    if (segment == TimerSegment.intro) {
      if (restFirst && rest > Duration.zero) {
        return copyWith(
          segment: TimerSegment.rest,
          round: 1,
          held: rest,
          segmentEndsAt: endedAt.add(rest),
          spokenCues: const <String>[],
        );
      }
      return copyWith(
        segment: TimerSegment.work,
        round: 1,
        held: work,
        segmentEndsAt: endedAt.add(work),
        spokenCues: const <String>[],
      );
    }
    if (restFirst && segment == TimerSegment.rest) {
      if (cardioCooldown) {
        return copyWith(
          running: false,
          segment: TimerSegment.finished,
          held: Duration.zero,
          clearSegmentEndsAt: true,
          spokenCues: const <String>[],
        );
      }
      return copyWith(
        segment: TimerSegment.work,
        held: work,
        segmentEndsAt: endedAt.add(work),
        spokenCues: const <String>[],
      );
    }
    if (restFirst && segment == TimerSegment.work) {
      if (round >= rounds) {
        if (sprintCues || tempoCues) {
          return copyWith(
            segment: TimerSegment.rest,
            cooldown: true,
            held: cardioCooldownLength,
            segmentEndsAt: endedAt.add(cardioCooldownLength),
            spokenCues: const <String>[],
          );
        }
        return copyWith(
          running: false,
          segment: TimerSegment.finished,
          held: Duration.zero,
          clearSegmentEndsAt: true,
          spokenCues: const <String>[],
        );
      }
      return copyWith(
        segment: TimerSegment.rest,
        round: round + 1,
        held: rest,
        segmentEndsAt: endedAt.add(rest),
        spokenCues: const <String>[],
      );
    }
    if (segment == TimerSegment.work &&
        round >= rounds &&
        effortCooldown &&
        !cooldown) {
      return copyWith(
        segment: TimerSegment.rest,
        cooldown: true,
        held: rest,
        segmentEndsAt: endedAt.add(rest),
        spokenCues: const <String>[],
      );
    }
    if (segment == TimerSegment.work &&
        round >= rounds &&
        restAfterLast &&
        rest > Duration.zero) {
      return copyWith(
        segment: TimerSegment.rest,
        held: rest,
        segmentEndsAt: endedAt.add(rest),
        spokenCues: const <String>[],
      );
    }
    if (mode == AdvancedTimerMode.countdown || round >= rounds) {
      return copyWith(
        running: false,
        segment: TimerSegment.finished,
        held: Duration.zero,
        clearSegmentEndsAt: true,
        spokenCues: const <String>[],
      );
    }
    if (segment == TimerSegment.work) {
      return copyWith(
        segment: TimerSegment.rest,
        held: rest,
        segmentEndsAt: endedAt.add(rest),
        spokenCues: const <String>[],
      );
    }
    return copyWith(
      segment: TimerSegment.work,
      round: round + 1,
      held: work,
      segmentEndsAt: endedAt.add(work),
      spokenCues: const <String>[],
    );
  }

  AdvancedTimer _advanceEmom(DateTime endedAt) {
    if (segment == TimerSegment.intro) {
      return copyWith(
        segment: TimerSegment.work,
        exercise: 1,
        round: 1,
        held: emomMinute,
        segmentEndsAt: endedAt.add(emomMinute),
        spokenCues: const <String>[],
      );
    }
    if (segment == TimerSegment.rest) {
      if (cooldown) {
        return copyWith(
          running: false,
          segment: TimerSegment.finished,
          held: Duration.zero,
          clearSegmentEndsAt: true,
          spokenCues: const <String>[],
        );
      }
      return copyWith(
        segment: TimerSegment.work,
        exercise: exercise + 1,
        round: 1,
        held: emomMinute,
        segmentEndsAt: endedAt.add(emomMinute),
        spokenCues: const <String>[],
      );
    }
    if (round < emomsFor(exercise)) {
      return copyWith(
        round: round + 1,
        held: emomMinute,
        segmentEndsAt: endedAt.add(emomMinute),
        spokenCues: const <String>[],
      );
    }
    if (exercise >= emomExerciseTotal) {
      return copyWith(
        segment: TimerSegment.rest,
        cooldown: true,
        held: emomMinute,
        segmentEndsAt: endedAt.add(emomMinute),
        spokenCues: const <String>[],
      );
    }
    if (exerciseBreak > Duration.zero) {
      return copyWith(
        segment: TimerSegment.rest,
        held: exerciseBreak,
        segmentEndsAt: endedAt.add(exerciseBreak),
        spokenCues: const <String>[],
      );
    }
    return copyWith(
      segment: TimerSegment.work,
      exercise: exercise + 1,
      round: 1,
      held: emomMinute,
      segmentEndsAt: endedAt.add(emomMinute),
      spokenCues: const <String>[],
    );
  }

  AdvancedTimer _openStrengthSet({
    required DateTime at,
    required int exercise,
    required int round,
  }) {
    return copyWith(
      running: true,
      segment: TimerSegment.work,
      exercise: exercise,
      round: round,
      held: Duration.zero,
      elapsed: Duration.zero,
      runningSince: at,
      clearSegmentEndsAt: true,
      spokenCues: const <String>[],
    );
  }

  AdvancedTimer _advanceStrength(DateTime endedAt) {
    if (segment == TimerSegment.intro) {
      return _openStrengthSet(at: endedAt, exercise: 1, round: 1);
    }
    if (segment == TimerSegment.rest) {
      if (round < rounds) {
        return _openStrengthSet(
          at: endedAt,
          exercise: exercise,
          round: round + 1,
        );
      }
      if (exercise >= exerciseCount) {
        return copyWith(
          running: false,
          segment: TimerSegment.finished,
          held: Duration.zero,
          clearSegmentEndsAt: true,
          spokenCues: const <String>[],
        );
      }
      return _openStrengthSet(at: endedAt, exercise: exercise + 1, round: 1);
    }
    final lastSet = round >= rounds;
    final lastExercise = exercise >= exerciseCount;
    if (lastSet && lastExercise) {
      return copyWith(
        running: true,
        segment: TimerSegment.rest,
        held: strengthCooldownLength,
        segmentEndsAt: endedAt.add(strengthCooldownLength),
        clearRunningSince: true,
        spokenCues: const <String>[],
      );
    }
    final pause = lastSet ? exerciseBreak : rest;
    return copyWith(
      running: true,
      segment: TimerSegment.rest,
      held: pause,
      segmentEndsAt: endedAt.add(pause),
      clearRunningSince: true,
      spokenCues: const <String>[],
    );
  }

  TimerStep _withCues(
    AdvancedTimer timer,
    DateTime now, {
    List<TimedPiece> pieces = const <TimedPiece>[],
  }) {
    if (timer.segment == TimerSegment.finished) {
      return TimerStep(
        timer,
        phrases: const <String>['finish'],
        pieces: pieces,
      );
    }
    final due = timer._dueCues(now);
    if (due.isEmpty) {
      return TimerStep(timer, pieces: pieces);
    }
    return TimerStep(
      timer.copyWith(
        spokenCues: <String>[
          ...timer.spokenCues,
          for (final cue in due) cue.id,
        ],
      ),
      phrases: <String>[for (final cue in due) cue.phrase],
      pieces: pieces,
    );
  }

  List<_Cue> _dueCues(DateTime now) {
    if (!running ||
        (mode == AdvancedTimerMode.stopwatch &&
            segment != TimerSegment.intro)) {
      return const <_Cue>[];
    }
    if (strengthSetOpen) {
      return _unspoken('go-$exercise-$round', 'go');
    }
    final second = _secondsLeft(now);
    if (segment == TimerSegment.intro && second >= 1) {
      return _unspoken('intro-$second', _numberWord(second));
    }
    if (segment == TimerSegment.rest) {
      if (cardioCooldown || standardCooldown || emomCooldown) {
        final span = standardCooldown
            ? rest
            : emomCooldown
            ? emomMinute
            : cardioCooldownLength;
        if (second == span.inSeconds) {
          return _unspoken('cooldown', 'cooldown');
        }
        return const <_Cue>[];
      }
      final span = switch (mode) {
        AdvancedTimerMode.emom => exerciseBreak,
        AdvancedTimerMode.strength => _strengthRestSpan(),
        _ => rest,
      };
      if (second == span.inSeconds) {
        if (sprintCues) {
          final opening = round <= 1;
          return _unspoken(
            opening ? 'go-easy-$round' : 'easy-$round',
            opening ? 'go' : 'easy',
          );
        }
        if (tempoCues) {
          return _unspoken('easy-$round', 'easy');
        }
        return _unspoken('relax-$exercise-$round', 'relax');
      }
      if (second >= 1 && second <= leadSeconds && second < span.inSeconds) {
        return _unspoken('rest-$exercise-$round-$second', _numberWord(second));
      }
      return const <_Cue>[];
    }
    if (segment != TimerSegment.work) {
      return const <_Cue>[];
    }
    if (mode == AdvancedTimerMode.emom) {
      if (second == emomMinute.inSeconds) {
        return _unspoken('go-$exercise-$round', 'go');
      }
      if (second >= 1 && second <= 3) {
        return _unspoken('end-$exercise-$round-$second', _numberWord(second));
      }
      return const <_Cue>[];
    }
    if (second == work.inSeconds) {
      if (sprintCues) {
        return _unspoken('sprint-$round', 'sprint');
      }
      return _unspoken('go-$round', 'go');
    }
    if (second >= 1 && second <= 3) {
      return _unspoken('end-$round-$second', _numberWord(second));
    }
    if (sprintCues || tempoCues) {
      return const <_Cue>[];
    }
    final half = Duration(microseconds: work.inMicroseconds ~/ 2);
    if (display(now) <= half) {
      return _unspoken('half-$round', 'half way');
    }
    return const <_Cue>[];
  }

  List<_Cue> _unspoken(String id, String phrase) {
    if (spokenCues.contains(id)) {
      return const <_Cue>[];
    }
    return <_Cue>[_Cue(id, phrase)];
  }

  int _secondsLeft(DateTime now) {
    final left = display(now);
    if (left <= Duration.zero) {
      return 0;
    }
    return (left.inMilliseconds + 999) ~/ 1000;
  }

  static String _numberWord(int second) {
    return const <int, String>{
      1: 'one',
      2: 'two',
      3: 'three',
      4: 'four',
      5: 'five',
      6: 'six',
      7: 'seven',
      8: 'eight',
      9: 'nine',
      10: 'ten',
    }[second]!;
  }

  /// Pull-up, dip, and one lower-body lift.
  static const int strengthExerciseCount = 3;

  /// Kept after the final set so the last pulse drop still has a minute.
  static const Duration strengthCooldownLength = Duration(minutes: 1);

  /// The quiet minute after the last sprint or tempo effort.
  static const Duration cardioCooldownLength = Duration(minutes: 1);

  static Duration _clampSpan(Duration value) {
    if (value < minimumSpan) {
      return minimumSpan;
    }
    if (value > maximumSpan) {
      return maximumSpan;
    }
    return value;
  }

  AdvancedTimer copyWith({
    AdvancedTimerMode? mode,
    Duration? work,
    Duration? rest,
    int? rounds,
    bool? restAfterLast,
    bool? restFirst,
    bool? sprintCues,
    bool? tempoCues,
    bool? cooldown,
    bool? effortCooldown,
    int? exerciseCount,
    int? emomsPerExercise,
    List<int>? emomCounts,
    int? exercise,
    Duration? exerciseBreak,
    int? leadSeconds,
    int? round,
    TimerSegment? segment,
    bool? running,
    DateTime? segmentEndsAt,
    bool clearSegmentEndsAt = false,
    Duration? held,
    Duration? elapsed,
    DateTime? runningSince,
    bool clearRunningSince = false,
    bool? sound,
    bool? vibrate,
    List<String>? spokenCues,
  }) {
    return AdvancedTimer(
      mode: mode ?? this.mode,
      work: work ?? this.work,
      rest: rest ?? this.rest,
      rounds: rounds ?? this.rounds,
      restAfterLast: restAfterLast ?? this.restAfterLast,
      restFirst: restFirst ?? this.restFirst,
      sprintCues: sprintCues ?? this.sprintCues,
      tempoCues: tempoCues ?? this.tempoCues,
      cooldown: cooldown ?? this.cooldown,
      effortCooldown: effortCooldown ?? this.effortCooldown,
      exerciseCount: exerciseCount ?? this.exerciseCount,
      emomsPerExercise: emomsPerExercise ?? this.emomsPerExercise,
      emomCounts: emomCounts ?? this.emomCounts,
      exercise: exercise ?? this.exercise,
      exerciseBreak: exerciseBreak ?? this.exerciseBreak,
      leadSeconds: leadSeconds ?? this.leadSeconds,
      round: round ?? this.round,
      segment: segment ?? this.segment,
      running: running ?? this.running,
      segmentEndsAt: clearSegmentEndsAt
          ? null
          : segmentEndsAt ?? this.segmentEndsAt,
      held: held ?? this.held,
      elapsed: elapsed ?? this.elapsed,
      runningSince: clearRunningSince
          ? null
          : runningSince ?? this.runningSince,
      sound: sound ?? this.sound,
      vibrate: vibrate ?? this.vibrate,
      spokenCues: spokenCues ?? this.spokenCues,
    );
  }
}

final class _Cue {
  const _Cue(this.id, this.phrase);

  final String id;
  final String phrase;
}

final class TimerStep {
  const TimerStep(
    this.timer, {
    this.phrases = const <String>[],
    this.pieces = const <TimedPiece>[],
  });

  final AdvancedTimer timer;
  final List<String> phrases;

  /// Work and rest stretches that closed during this step.
  final List<TimedPiece> pieces;
}

/// One closed work or rest stretch. Indexes are zero-based.
final class TimedPiece {
  const TimedPiece({
    required this.work,
    required this.exercise,
    required this.round,
    required this.startedAt,
    required this.endedAt,
    required this.prescribedSeconds,
  });

  final bool work;
  final int exercise;
  final int round;
  final DateTime startedAt;
  final DateTime endedAt;
  final int prescribedSeconds;
}

List<TimedPiece> _closed(List<TimedPiece?> pieces) {
  return <TimedPiece>[for (final TimedPiece? piece in pieces) ?piece];
}

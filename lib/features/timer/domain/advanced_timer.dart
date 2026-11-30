enum AdvancedTimerMode { interval, countdown, stopwatch, emom }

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
    this.exerciseCount = 1,
    this.emomsPerExercise = defaultEmomsPerExercise,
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
  final int exerciseCount;
  final int emomsPerExercise;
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

  /// Work for every round, rest only between rounds.
  Duration get sessionLength {
    if (mode == AdvancedTimerMode.emom) {
      final minutes = exerciseCount * emomsPerExercise;
      final breaks = exerciseCount > 1 ? exerciseCount - 1 : 0;
      return Duration(minutes: minutes) + (exerciseBreak * breaks);
    }
    final rests = rounds > 1 ? rounds - 1 : 0;
    return Duration(
      microseconds: work.inMicroseconds * rounds + rest.inMicroseconds * rests,
    );
  }

  /// Share of [sessionLength] already spent. The opening countdown stays at 0.
  double sessionProgress(DateTime now) {
    final total = sessionLength.inMicroseconds;
    if (total <= 0 ||
        (mode != AdvancedTimerMode.interval &&
            mode != AdvancedTimerMode.emom)) {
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

  /// Share of the current minute, break, or countdown already spent.
  double segmentProgress(DateTime now) {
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
        return mode == AdvancedTimerMode.emom ? exerciseBreak : rest;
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
        (emomMinute * (emomsPerExercise * previous)) +
        (exerciseBreak * previous);
    final remaining = display(now);
    if (segment == TimerSegment.work) {
      final intoMinute = emomMinute - remaining;
      elapsed += emomMinute * (round - 1);
      return elapsed + (intoMinute.isNegative ? Duration.zero : intoMinute);
    }
    elapsed += emomMinute * emomsPerExercise;
    final intoBreak = exerciseBreak - remaining;
    return elapsed + (intoBreak.isNegative ? Duration.zero : intoBreak);
  }

  Duration display(DateTime now) {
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
    if (mode == AdvancedTimerMode.stopwatch) {
      return display(now);
    }
    return Duration(seconds: _secondsLeft(now));
  }

  /// The face is moving, so paint it from the wall clock.
  bool get followsWallClock {
    if (!running) {
      return false;
    }
    if (mode == AdvancedTimerMode.stopwatch) {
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
      held: next == AdvancedTimerMode.stopwatch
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
    );
  }

  AdvancedTimer changeEmomsPerExercise(int next) {
    if (!canEdit || mode != AdvancedTimerMode.emom) {
      return this;
    }
    return copyWith(emomsPerExercise: next.clamp(minimumEmoms, maximumEmoms));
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

  TimerStep start(DateTime now) {
    if (running) {
      return TimerStep(this);
    }
    if (mode == AdvancedTimerMode.stopwatch) {
      return TimerStep(
        copyWith(running: true, runningSince: now, segment: TimerSegment.work),
      );
    }
    if (segment == TimerSegment.intro ||
        segment == TimerSegment.work ||
        segment == TimerSegment.rest) {
      final resumed = copyWith(running: true, segmentEndsAt: now.add(held));
      return _withCues(resumed, now);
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
    if (mode == AdvancedTimerMode.stopwatch) {
      return TimerStep(
        copyWith(
          running: false,
          elapsed: display(now),
          clearRunningSince: true,
        ),
      );
    }
    return TimerStep(
      copyWith(running: false, held: display(now), clearSegmentEndsAt: true),
    );
  }

  AdvancedTimer reset() {
    return AdvancedTimer(
      mode: mode,
      work: work,
      rest: rest,
      rounds: rounds,
      exerciseCount: exerciseCount,
      emomsPerExercise: emomsPerExercise,
      exerciseBreak: exerciseBreak,
      leadSeconds: leadSeconds,
      sound: sound,
      vibrate: vibrate,
      held: mode == AdvancedTimerMode.stopwatch
          ? Duration.zero
          : mode == AdvancedTimerMode.emom
          ? emomMinute
          : work,
    );
  }

  TimerStep tick(DateTime now) {
    if (!running || mode == AdvancedTimerMode.stopwatch) {
      return TimerStep(this);
    }
    var current = this;
    var guard = 0;
    final guardLimit = mode == AdvancedTimerMode.emom
        ? exerciseCount * emomsPerExercise + exerciseCount + 4
        : maximumRounds * 2 + 4;
    while (current.segmentEndsAt != null &&
        !now.isBefore(current.segmentEndsAt!) &&
        guard < guardLimit) {
      current = current._advance();
      guard++;
    }
    return _withCues(current, now);
  }

  AdvancedTimer _advance() {
    final endedAt = segmentEndsAt!;
    if (mode == AdvancedTimerMode.emom) {
      return _advanceEmom(endedAt);
    }
    if (segment == TimerSegment.intro) {
      return copyWith(
        segment: TimerSegment.work,
        round: 1,
        held: work,
        segmentEndsAt: endedAt.add(work),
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
      return copyWith(
        segment: TimerSegment.work,
        exercise: exercise + 1,
        round: 1,
        held: emomMinute,
        segmentEndsAt: endedAt.add(emomMinute),
        spokenCues: const <String>[],
      );
    }
    if (round < emomsPerExercise) {
      return copyWith(
        round: round + 1,
        held: emomMinute,
        segmentEndsAt: endedAt.add(emomMinute),
        spokenCues: const <String>[],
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

  TimerStep _withCues(AdvancedTimer timer, DateTime now) {
    if (timer.segment == TimerSegment.finished) {
      return TimerStep(timer, phrases: const <String>['finish']);
    }
    final due = timer._dueCues(now);
    if (due.isEmpty) {
      return TimerStep(timer);
    }
    return TimerStep(
      timer.copyWith(
        spokenCues: <String>[
          ...timer.spokenCues,
          for (final cue in due) cue.id,
        ],
      ),
      phrases: <String>[for (final cue in due) cue.phrase],
    );
  }

  List<_Cue> _dueCues(DateTime now) {
    if (!running || mode == AdvancedTimerMode.stopwatch) {
      return const <_Cue>[];
    }
    final second = _secondsLeft(now);
    if (segment == TimerSegment.intro && second >= 1) {
      return _unspoken('intro-$second', _numberWord(second));
    }
    if (segment == TimerSegment.rest) {
      final span = mode == AdvancedTimerMode.emom ? exerciseBreak : rest;
      if (second == span.inSeconds) {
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
      return _unspoken('go-$round', 'go');
    }
    if (second >= 1 && second <= 3) {
      return _unspoken('end-$round-$second', _numberWord(second));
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
    int? exerciseCount,
    int? emomsPerExercise,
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
      exerciseCount: exerciseCount ?? this.exerciseCount,
      emomsPerExercise: emomsPerExercise ?? this.emomsPerExercise,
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
  const TimerStep(this.timer, {this.phrases = const <String>[]});

  final AdvancedTimer timer;
  final List<String> phrases;
}

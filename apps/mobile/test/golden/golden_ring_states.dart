import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';

/// One thing the training ring can show.
class RingState {
  const RingState({
    required this.id,
    required this.kind,
    required this.phase,
    required this.timer,
    this.detail = '',
    this.emom,
    this.strength,
    this.loadKg,
    this.target,
  });

  final String id;
  final TrainingKind kind;

  /// Work, rest, and so on. Groups the states of a training.
  final String phase;

  /// Tells apart states of one phase, such as the exercise.
  final String detail;
  final AdvancedTimer timer;
  final EmomPlan? emom;
  final StrengthPlan? strength;
  final double? loadKg;
  final Duration? target;
}

const Duration _lead = Duration(seconds: 5);
const Duration _minute = Duration(minutes: 1);
const Duration _longest = AdvancedTimer.maximumSpan;

/// Every state the session screen can put in the ring, with the usual numbers
/// and with the largest ones the setup allows.
///
/// Speed Fit has no ring. A paused timer changes only the button below it.
List<RingState> ringStates() {
  return <RingState>[
    for (final StandardLevel level in StandardLevel.values) ..._standard(level),
    for (final StandardLevel level in StandardLevel.values) ..._emom(level),
    ..._strength(),
    ..._cardio(),
    ..._lightCardio(),
  ];
}

List<RingState> _standard(StandardLevel level) {
  RingState state(
    String phase,
    TimerSegment segment, {
    int round = 1,
    Duration held = const Duration(minutes: 2),
    bool cooldown = false,
    String detail = '',
  }) {
    return RingState(
      id: '${level.name}_${phase}_$detail',
      kind: level.kind,
      phase: phase,
      detail: detail,
      timer: AdvancedTimer(
        round: round,
        segment: segment,
        running: segment != TimerSegment.finished,
        held: held,
        cooldown: cooldown,
        effortCooldown: true,
      ),
    );
  }

  final List<StandardMove> moves = level.moves;
  return <RingState>[
    state('intro', TimerSegment.intro, held: _lead),
    for (var index = 0; index < moves.length; index++)
      state(
        'work',
        TimerSegment.work,
        round: index + 1,
        detail: moves[index].name,
      ),
    state('work', TimerSegment.work, held: _longest, detail: 'longestTime'),
    // A rest names the exercise after it, so the first one never appears.
    for (var index = 1; index < moves.length; index++)
      state('rest', TimerSegment.rest, round: index, detail: moves[index].name),
    state('rest', TimerSegment.rest, held: _longest, detail: 'longestTime'),
    state('cooldown', TimerSegment.rest, round: 6, cooldown: true),
    state('finished', TimerSegment.finished, round: 6, held: Duration.zero),
  ];
}

List<RingState> _emom(StandardLevel level) {
  final List<StandardMove> moves = level.moves;
  RingState state(
    String phase,
    TimerSegment segment, {
    int exercise = 1,
    int round = 1,
    int minutes = AdvancedTimer.defaultEmomsPerExercise,
    int? repetitions,
    Duration held = _minute,
    String detail = '',
  }) {
    return RingState(
      id: 'emom_${level.name}_${phase}_$detail',
      kind: TrainingKind.emom,
      phase: phase,
      detail: detail,
      emom: EmomPlan(
        level: level,
        exerciseBreak: _minute,
        slots: <EmomSlot>[
          for (final StandardMove move in moves)
            EmomSlot(move: move, emoms: minutes, repetitions: repetitions),
        ],
      ),
      timer: AdvancedTimer(
        mode: AdvancedTimerMode.emom,
        exerciseCount: moves.length,
        emomsPerExercise: minutes,
        exercise: exercise,
        round: round,
        segment: segment,
        running: segment != TimerSegment.finished,
        held: held,
        exerciseBreak: _minute,
      ),
    );
  }

  return <RingState>[
    for (var index = 0; index < moves.length; index++)
      state(
        'work',
        TimerSegment.work,
        exercise: index + 1,
        round: 4,
        repetitions: 12,
        detail: moves[index].name,
      ),
    state(
      'work',
      TimerSegment.work,
      exercise: moves.length,
      round: AdvancedTimer.maximumEmoms,
      minutes: AdvancedTimer.maximumEmoms,
      repetitions: EmomSlot.maximumRepetitions,
      detail: 'largestNumbers',
    ),
    // The other states do not name an exercise, so one level is enough.
    if (level == StandardLevel.gold) ...<RingState>[
      state('intro', TimerSegment.intro, held: _lead),
      state('rest', TimerSegment.rest, round: 10),
      state(
        'rest',
        TimerSegment.rest,
        exercise: 5,
        round: 10,
        held: AdvancedTimer.maximumExerciseBreak,
        detail: 'longestTime',
      ),
      state('finished', TimerSegment.finished, held: Duration.zero),
    ],
  ];
}

List<RingState> _strength() {
  RingState state(
    String phase,
    TimerSegment segment, {
    StandardMove third = StandardMove.strengthDeadlift,
    int exercise = 1,
    int round = 4,
    int sets = StrengthPlan.defaultSets,
    Duration held = StrengthPlan.defaultRest,
    double? loadKg,
    String detail = '',
  }) {
    return RingState(
      id: 'strength_${phase}_$detail',
      kind: TrainingKind.strength,
      phase: phase,
      detail: detail,
      loadKg: loadKg,
      strength: StrengthPlan(
        third: third,
        sets: sets,
        setLength: StrengthPlan.defaultSetLength,
        setRest: StrengthPlan.defaultRest,
        exerciseRest: StrengthPlan.defaultRest,
      ),
      timer: AdvancedTimer(
        mode: AdvancedTimerMode.strength,
        exerciseCount: StrengthPlan.exerciseCount,
        rounds: sets,
        exercise: exercise,
        round: round,
        segment: segment,
        running: segment != TimerSegment.finished,
        held: held,
      ),
    );
  }

  const int most = AdvancedTimer.maximumRounds;
  return <RingState>[
    for (final StandardMove move in strengthMoves) ...<RingState>[
      for (final (String name, double? kg) in <(String, double?)>[
        ('noLoad', null),
        ('load', move == StandardMove.strengthChin ? 35 : 80),
        ('longLoad', 162.5),
      ])
        state(
          'work',
          TimerSegment.work,
          third: move == StandardMove.strengthSquat
              ? move
              : StandardMove.strengthDeadlift,
          exercise: switch (move) {
            StandardMove.strengthChin => 1,
            StandardMove.strengthDip => 2,
            _ => 3,
          },
          loadKg: kg,
          detail: '${move.name}_$name',
        ),
    ],
    state(
      'work',
      TimerSegment.work,
      exercise: 3,
      round: most,
      sets: most,
      loadKg: 162.5,
      detail: 'largestNumbers',
    ),
    state('rest', TimerSegment.rest, detail: 'betweenSets'),
    state(
      'rest',
      TimerSegment.rest,
      exercise: 3,
      round: most - 1,
      sets: most,
      held: _longest,
      detail: 'largestNumbers',
    ),
    for (final StandardMove next in strengthMoves.skip(1))
      state(
        'restBetweenLifts',
        TimerSegment.rest,
        third: next == StandardMove.strengthSquat
            ? next
            : StandardMove.strengthDeadlift,
        exercise: next == StandardMove.strengthDip ? 1 : 2,
        round: StrengthPlan.defaultSets,
        detail: next.name,
      ),
    state(
      'cooldown',
      TimerSegment.rest,
      exercise: 3,
      round: StrengthPlan.defaultSets,
      held: _minute,
    ),
    state(
      'finished',
      TimerSegment.finished,
      exercise: 3,
      round: StrengthPlan.defaultSets,
      held: Duration.zero,
    ),
  ];
}

List<RingState> _cardio() {
  RingState state(
    String phase,
    TimerSegment segment, {
    bool tempo = false,
    bool cooldown = false,
    int round = 3,
    int rounds = 5,
    Duration held = const Duration(minutes: 2, seconds: 50),
    String detail = '',
  }) {
    return RingState(
      id: 'cardio_${phase}_$detail',
      kind: TrainingKind.cardio,
      phase: phase,
      detail: detail,
      timer: AdvancedTimer(
        round: round,
        rounds: rounds,
        segment: segment,
        running:
            segment != TimerSegment.finished && segment != TimerSegment.ready,
        held: held,
        restFirst: true,
        sprintCues: !tempo,
        tempoCues: tempo,
        cooldown: cooldown,
      ),
    );
  }

  return <RingState>[
    state('tapToStart', TimerSegment.ready, round: 1),
    state('intro', TimerSegment.intro, round: 1, held: _lead),
    state('easy', TimerSegment.rest),
    state(
      'easy',
      TimerSegment.rest,
      round: AdvancedTimer.maximumCardioRounds,
      rounds: AdvancedTimer.maximumCardioRounds,
      detail: 'largestNumbers',
    ),
    state('sprint', TimerSegment.work, held: const Duration(seconds: 10)),
    state(
      'tempo',
      TimerSegment.work,
      tempo: true,
      held: const Duration(seconds: 30),
    ),
    state('cooldown', TimerSegment.rest, cooldown: true, held: _minute),
    state('finished', TimerSegment.finished, held: Duration.zero),
  ];
}

List<RingState> _lightCardio() {
  RingState state(String detail, Duration elapsed, Duration target) {
    return RingState(
      id: 'light_cardio_$detail',
      kind: TrainingKind.lightCardio,
      phase: 'work',
      detail: detail,
      target: target,
      timer: AdvancedTimer(
        mode: AdvancedTimerMode.stopwatch,
        segment: TimerSegment.work,
        elapsed: elapsed,
        held: Duration.zero,
      ),
    );
  }

  return <RingState>[
    state('minutes', const Duration(minutes: 7), const Duration(minutes: 45)),
    state(
      'tensOfMinutes',
      const Duration(minutes: 38, seconds: 24),
      const Duration(minutes: 45),
    ),
    state(
      'overAnHour',
      const Duration(hours: 1, minutes: 8, seconds: 24),
      const Duration(hours: 1),
    ),
  ];
}

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';

/// Machine or effort chosen before a cardio interval session.
enum CardioModality { airBike, skiErg, rowing, running, bike, jumpRope }

/// Work, rest, and round count for a standard or a cardio session.
class IntervalPlan {
  const IntervalPlan({
    required this.work,
    required this.rest,
    required this.rounds,
    this.modality,
    this.moves = const <StandardMove>[],
  });

  final Duration work;
  final Duration rest;
  final int rounds;

  /// Set only for cardio. Standards leave this empty.
  final CardioModality? modality;

  /// Exercise of each round when the training program shortens a standard.
  /// Empty means the usual six.
  final List<StandardMove> moves;

  /// Keeps [moves] of the previous setup while every round still has one.
  IntervalPlan keepingMovesOf(List<StandardMove> previous) {
    return IntervalPlan(
      work: work,
      rest: rest,
      rounds: rounds,
      modality: modality,
      moves: previous.length == rounds ? previous : const <StandardMove>[],
    );
  }

  /// Six rounds of 2:00 / 2:00, or eight rounds of 0:45 / 0:15 for cardio.
  static IntervalPlan defaults(TrainingKind kind) {
    if (kind == TrainingKind.cardio) {
      return const IntervalPlan(
        work: Duration(seconds: 45),
        rest: Duration(seconds: 15),
        rounds: 8,
        modality: CardioModality.airBike,
      );
    }
    return const IntervalPlan(
      work: Duration(minutes: 2),
      rest: Duration(minutes: 2),
      rounds: 6,
    );
  }

  /// Work for every round, rest only between rounds.
  Duration get length {
    final rests = rounds > 1 ? rounds - 1 : 0;
    return work * rounds + rest * rests;
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'workSeconds': work.inSeconds,
      'restSeconds': rest.inSeconds,
      'rounds': rounds,
      'modality': modality?.name,
      if (moves.isNotEmpty)
        'moves': <String>[for (final StandardMove move in moves) move.name],
    };
  }

  /// Null when a span or the round count is missing or not a whole number.
  static IntervalPlan? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final json = Map<String, dynamic>.from(raw);
    final workSeconds = json['workSeconds'];
    final restSeconds = json['restSeconds'];
    final rounds = json['rounds'];
    if (workSeconds is! int || restSeconds is! int || rounds is! int) {
      return null;
    }
    final timer = const AdvancedTimer()
        .changeWork(Duration(seconds: workSeconds))
        .changeRest(Duration(seconds: restSeconds))
        .changeRounds(rounds);
    return IntervalPlan(
      work: timer.work,
      rest: timer.rest,
      rounds: timer.rounds,
      modality: _modalityNamed(json['modality']),
    ).keepingMovesOf(_moves(json['moves']));
  }
}

CardioModality? _modalityNamed(Object? name) {
  if (name is! String) {
    return null;
  }
  for (final CardioModality modality in CardioModality.values) {
    if (modality.name == name) {
      return modality;
    }
  }
  return null;
}

/// Empty when any name is unknown, so rounds never show a wrong exercise.
List<StandardMove> _moves(Object? raw) {
  if (raw is! List) {
    return const <StandardMove>[];
  }
  final Map<String, StandardMove> known = StandardMove.values.asNameMap();
  final List<StandardMove> moves = <StandardMove>[
    for (final Object? name in raw) ?known[name],
  ];
  return moves.length == raw.length ? moves : const <StandardMove>[];
}

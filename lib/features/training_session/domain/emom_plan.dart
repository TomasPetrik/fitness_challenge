import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';

/// One exercise in an EMOM, with its own minute count.
class EmomSlot {
  const EmomSlot({required this.move, required this.emoms});

  final StandardMove move;
  final int emoms;

  EmomSlot copyWith({int? emoms}) {
    return EmomSlot(move: move, emoms: emoms ?? this.emoms);
  }
}

/// Standard, exercise order, and the break chosen before the session starts.
class EmomPlan {
  const EmomPlan({
    required this.level,
    required this.slots,
    required this.exerciseBreak,
  });

  final StandardLevel level;
  final List<EmomSlot> slots;
  final Duration exerciseBreak;

  List<int> get counts => <int>[for (final slot in slots) slot.emoms];

  StandardMove? moveAt(int exerciseNumber) {
    final index = exerciseNumber - 1;
    if (index < 0 || index >= slots.length) {
      return null;
    }
    return slots[index].move;
  }

  static EmomPlan standard(StandardLevel level) {
    return EmomPlan(
      level: level,
      slots: <EmomSlot>[
        for (final move in level.moves)
          EmomSlot(move: move, emoms: AdvancedTimer.defaultEmomsPerExercise),
      ],
      exerciseBreak: Duration.zero,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'level': level.name,
      'breakSeconds': exerciseBreak.inSeconds,
      'slots': <Object?>[
        for (final slot in slots)
          <String, Object?>{'move': slot.move.name, 'emoms': slot.emoms},
      ],
    };
  }

  /// Null when the saved plan is missing a level or has no usable exercises.
  static EmomPlan? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final json = Map<String, dynamic>.from(raw);
    final level = _levelNamed(json['level']);
    final slotsRaw = json['slots'];
    if (level == null || slotsRaw is! List) {
      return null;
    }
    final allowed = level.moves.toSet();
    final seen = <StandardMove>{};
    final slots = <EmomSlot>[];
    for (final item in slotsRaw) {
      if (item is! Map) {
        continue;
      }
      final entry = Map<String, dynamic>.from(item);
      final move = _moveNamed(entry['move']);
      final emoms = entry['emoms'];
      if (move == null || !allowed.contains(move) || seen.contains(move)) {
        continue;
      }
      if (emoms is! int) {
        continue;
      }
      seen.add(move);
      slots.add(
        EmomSlot(
          move: move,
          emoms: emoms.clamp(
            AdvancedTimer.minimumEmoms,
            AdvancedTimer.maximumEmoms,
          ),
        ),
      );
    }
    if (slots.isEmpty) {
      return null;
    }
    final breakSeconds = json['breakSeconds'];
    final exerciseBreak = breakSeconds is int && breakSeconds > 0
        ? const AdvancedTimer()
              .changeMode(AdvancedTimerMode.emom)
              .changeExerciseBreak(Duration(seconds: breakSeconds))
              .exerciseBreak
        : Duration.zero;
    return EmomPlan(level: level, slots: slots, exerciseBreak: exerciseBreak);
  }
}

StandardLevel? _levelNamed(Object? name) {
  if (name is! String) {
    return null;
  }
  for (final level in StandardLevel.values) {
    if (level.name == name) {
      return level;
    }
  }
  return null;
}

StandardMove? _moveNamed(Object? name) {
  if (name is! String) {
    return null;
  }
  for (final move in StandardMove.values) {
    if (move.name == name) {
      return move;
    }
  }
  return null;
}

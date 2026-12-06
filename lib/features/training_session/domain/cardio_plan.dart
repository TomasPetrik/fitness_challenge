import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';

/// The three cardio works that share one training.
enum CardioMode { sprint, steady, zone2 }

/// Work inside a repeating window, on one activity.
class CardioIntervals {
  const CardioIntervals({
    required this.work,
    required this.window,
    required this.modality,
  });

  final Duration work;
  final Duration window;
  final CardioModality modality;

  Duration get rest {
    final gap = window - work;
    if (gap < Duration.zero) {
      return Duration.zero;
    }
    return gap;
  }

  /// Whole windows that fit in [block]. A leftover shorter than one window
  /// does not start another effort.
  int roundsIn(Duration block) {
    final windowSeconds = window.inSeconds;
    if (windowSeconds <= 0) {
      return 1;
    }
    final count = block.inSeconds ~/ windowSeconds;
    if (count < 1) {
      return 1;
    }
    if (count > AdvancedTimer.maximumCardioRounds) {
      return AdvancedTimer.maximumCardioRounds;
    }
    return count;
  }

  Duration lengthIn(Duration block) => window * roundsIn(block);

  CardioIntervals copyWith({
    Duration? work,
    Duration? window,
    CardioModality? modality,
  }) {
    return CardioIntervals(
      work: work ?? this.work,
      window: window ?? this.window,
      modality: modality ?? this.modality,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'workSeconds': work.inSeconds,
      'windowSeconds': window.inSeconds,
      'modality': modality.name,
    };
  }
}

/// Open zone-2 time. The athlete stops the timer when the session is done.
class CardioZone {
  const CardioZone({required this.minutes, required this.modality});

  final int minutes;
  final CardioModality modality;

  Duration get length => Duration(minutes: minutes);

  CardioZone copyWith({int? minutes, CardioModality? modality}) {
    return CardioZone(
      minutes: minutes ?? this.minutes,
      modality: modality ?? this.modality,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{'minutes': minutes, 'modality': modality.name};
  }
}

/// The last choice of each cardio type, and which type opens next.
class CardioSetup {
  const CardioSetup({
    required this.mode,
    required this.sprint,
    required this.steady,
    required this.zone,
  });

  /// Hard sprints fill about 15 minutes. Only whole windows count.
  static const Duration sprintBlock = Duration(minutes: 15);

  /// Moderate intervals fill about 30 minutes.
  static const Duration steadyBlock = Duration(minutes: 30);

  static const Duration sprintWork = Duration(seconds: 10);
  static const List<int> sprintWindows = <int>[120, 135, 150, 165, 180];
  static const List<int> steadyWorks = <int>[15, 20, 25, 30];
  static const List<int> steadyWindows = <int>[
    90,
    105,
    120,
    135,
    150,
    165,
    180,
  ];
  static const int shortestZoneMinutes = 30;
  static const int longestZoneMinutes = 60;
  static const int zoneMinuteStep = 5;

  final CardioMode mode;
  final CardioIntervals sprint;
  final CardioIntervals steady;
  final CardioZone zone;

  /// First step of each ladder: 10 s every 3:00, 15 s every 3:00, 45 min.
  static CardioSetup standard({
    CardioModality modality = CardioModality.airBike,
  }) {
    return CardioSetup(
      mode: CardioMode.sprint,
      sprint: CardioIntervals(
        work: sprintWork,
        window: const Duration(minutes: 3),
        modality: modality,
      ),
      steady: CardioIntervals(
        work: const Duration(seconds: 15),
        window: const Duration(minutes: 3),
        modality: modality,
      ),
      zone: CardioZone(minutes: 45, modality: modality),
    );
  }

  Duration get length => switch (mode) {
    CardioMode.sprint => sprint.lengthIn(sprintBlock),
    CardioMode.steady => steady.lengthIn(steadyBlock),
    CardioMode.zone2 => zone.length,
  };

  /// Null for zone 2, which is an open timer rather than work and rest.
  IntervalPlan? get interval {
    return switch (mode) {
      CardioMode.zone2 => null,
      CardioMode.sprint => IntervalPlan(
        work: sprint.work,
        rest: sprint.rest,
        rounds: sprint.roundsIn(sprintBlock),
        modality: sprint.modality,
      ),
      CardioMode.steady => IntervalPlan(
        work: steady.work,
        rest: steady.rest,
        rounds: steady.roundsIn(steadyBlock),
        modality: steady.modality,
      ),
    };
  }

  CardioSetup copyWith({
    CardioMode? mode,
    CardioIntervals? sprint,
    CardioIntervals? steady,
    CardioZone? zone,
  }) {
    return CardioSetup(
      mode: mode ?? this.mode,
      sprint: sprint ?? this.sprint,
      steady: steady ?? this.steady,
      zone: zone ?? this.zone,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'mode': mode.name,
      'sprint': sprint.toJson(),
      'steady': steady.toJson(),
      'zone2': zone.toJson(),
    };
  }

  /// A cardio plan from before the three types becomes the standard ladders,
  /// keeping the activity when it is one this app knows.
  static CardioSetup? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final json = Map<String, dynamic>.from(raw);
    if (json['mode'] == null) {
      if (json['workSeconds'] is! int) {
        return null;
      }
      return CardioSetup.standard(
        modality: _modalityNamed(json['modality']) ?? CardioModality.airBike,
      );
    }
    final mode = _modeNamed(json['mode']);
    final sprint = _intervals(
      json['sprint'],
      workChoices: const <int>[10],
      windowChoices: sprintWindows,
    );
    final steady = _intervals(
      json['steady'],
      workChoices: steadyWorks,
      windowChoices: steadyWindows,
    );
    final zone = _zone(json['zone2']);
    if (mode == null || sprint == null || steady == null || zone == null) {
      return null;
    }
    return CardioSetup(mode: mode, sprint: sprint, steady: steady, zone: zone);
  }
}

CardioMode? _modeNamed(Object? name) {
  return switch (name) {
    'sprint' => CardioMode.sprint,
    'steady' => CardioMode.steady,
    'zone2' => CardioMode.zone2,
    _ => null,
  };
}

CardioIntervals? _intervals(
  Object? raw, {
  required List<int> workChoices,
  required List<int> windowChoices,
}) {
  if (raw is! Map) {
    return null;
  }
  final json = Map<String, dynamic>.from(raw);
  final work = json['workSeconds'];
  final window = json['windowSeconds'];
  if (work is! int || window is! int) {
    return null;
  }
  final snappedWork = _nearest(work, workChoices);
  final snappedWindow = _nearest(window, windowChoices);
  if (snappedWindow <= snappedWork) {
    return null;
  }
  return CardioIntervals(
    work: Duration(seconds: snappedWork),
    window: Duration(seconds: snappedWindow),
    modality: _modalityNamed(json['modality']) ?? CardioModality.airBike,
  );
}

CardioZone? _zone(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  final json = Map<String, dynamic>.from(raw);
  final minutes = json['minutes'];
  if (minutes is! int) {
    return null;
  }
  final snapped = _nearest(minutes, <int>[
    for (
      var value = CardioSetup.shortestZoneMinutes;
      value <= CardioSetup.longestZoneMinutes;
      value += CardioSetup.zoneMinuteStep
    )
      value,
  ]);
  return CardioZone(
    minutes: snapped,
    modality: _modalityNamed(json['modality']) ?? CardioModality.airBike,
  );
}

int _nearest(int value, List<int> choices) {
  var best = choices.first;
  var distance = (value - best).abs();
  for (final choice in choices) {
    final next = (value - choice).abs();
    if (next < distance) {
      best = choice;
      distance = next;
    }
  }
  return best;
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

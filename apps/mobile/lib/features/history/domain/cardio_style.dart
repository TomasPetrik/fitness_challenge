import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// Sprint intervals, tempo at 70–80%, or easy zone 2.
enum CardioStyle { sprint, steady, zone2 }

CardioStyle? cardioStyleNamed(String? raw) {
  return switch (raw) {
    'sprint' => CardioStyle.sprint,
    'steady' => CardioStyle.steady,
    'zone2' => CardioStyle.zone2,
    _ => null,
  };
}

/// A stored type wins. Otherwise sprint work is 5–10 s and tempo work is 15–30 s.
CardioStyle? cardioStyleOf(SavedTraining training) {
  if (training.kind != TrainingKind.cardio &&
      training.kind != TrainingKind.lightCardio) {
    return null;
  }
  final CardioStyle? stored = cardioStyleNamed(training.cardioMode);
  if (stored != null) {
    return stored;
  }
  if (training.kind == TrainingKind.lightCardio) {
    return CardioStyle.zone2;
  }
  for (final EffortSpan span in training.effortSpans) {
    if (!span.isWork || span.prescribedSeconds <= 0) {
      continue;
    }
    final int seconds = span.prescribedSeconds;
    if (seconds <= 10) {
      return CardioStyle.sprint;
    }
    if (seconds >= 15) {
      return CardioStyle.steady;
    }
    return null;
  }
  return null;
}

/// Chip on the history card and the progress card.
String cardioBadge(CardioStyle style) {
  return switch (style) {
    CardioStyle.sprint => 'SPRINTS',
    CardioStyle.steady => '70-80% · intervals',
    CardioStyle.zone2 => 'Z2 light · easy',
  };
}

/// Name under that chip.
String cardioName(CardioStyle style) {
  return switch (style) {
    CardioStyle.sprint => 'Sprint · intervals',
    CardioStyle.steady => '70-80% · intervals',
    CardioStyle.zone2 => 'Z2 light · easy',
  };
}

String trainingDisplayName(SavedTraining training) {
  final CardioStyle? style = cardioStyleOf(training);
  if (style == null) {
    return training.name;
  }
  return cardioName(style);
}

/// The latest earlier session of the same cardio type.
SavedTraining? previousSameCardio(
  List<SavedTraining> history,
  SavedTraining current,
) {
  final CardioStyle? style = cardioStyleOf(current);
  if (style == null) {
    return null;
  }
  SavedTraining? best;
  for (final SavedTraining other in history) {
    if (other.id == current.id ||
        other.isDeleted ||
        cardioStyleOf(other) != style ||
        !other.startedAt.isBefore(current.startedAt)) {
      continue;
    }
    if (best == null || other.startedAt.isAfter(best.startedAt)) {
      best = other;
    }
  }
  return best;
}

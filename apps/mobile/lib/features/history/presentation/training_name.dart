import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/l10n/l10n.dart';

/// Name of a training in the language of the app. EMOM, SpeedFIT, and the
/// Fitness Challenge levels are called the same in every language.
String trainingKindName(AppLocalizations l10n, TrainingKind kind) {
  return switch (kind) {
    TrainingKind.cardio => l10n.cardioSessionTitle,
    TrainingKind.lightCardio => l10n.lightCardioSessionTitle,
    TrainingKind.strength => l10n.strengthTitle,
    _ => kind.label,
  };
}

/// Name of one cardio type, the same as on its session screen.
String cardioStyleName(AppLocalizations l10n, CardioStyle style) {
  return switch (style) {
    CardioStyle.sprint => l10n.cardioSprintSession,
    CardioStyle.steady => l10n.cardioSteadySession,
    CardioStyle.zone2 => l10n.lightCardioSessionTitle,
  };
}

/// Name of a stored training. Cardio is named by its type when it is known.
String trainingDisplayName(AppLocalizations l10n, SavedTraining training) {
  final CardioStyle? style = cardioStyleOf(training);
  return style == null
      ? trainingKindName(l10n, training.kind)
      : cardioStyleName(l10n, style);
}

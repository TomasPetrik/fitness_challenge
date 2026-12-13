import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/l10n/l10n.dart';

String standardName(AppLocalizations l10n, TrainingStandard standard) {
  return switch (standard) {
    TrainingStandard.gold => l10n.standardGold,
    TrainingStandard.silver => l10n.standardSilver,
    TrainingStandard.bronze => l10n.standardBronze,
  };
}

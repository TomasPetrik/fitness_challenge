import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';

String cardioModalityName(AppLocalizations l10n, CardioModality modality) {
  return switch (modality) {
    CardioModality.airBike => l10n.cardioAirBike,
    CardioModality.skiErg => l10n.cardioSkiErg,
    CardioModality.rowing => l10n.cardioRowing,
    CardioModality.running => l10n.cardioRunning,
    CardioModality.bike => l10n.cardioBike,
    CardioModality.crossCountry => l10n.cardioCrossCountry,
    CardioModality.jumpRope => l10n.cardioJumpRope,
  };
}

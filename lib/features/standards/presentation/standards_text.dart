import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/l10n/l10n.dart';

/// Two lines inside the strength ring. The exercise name stays whole.
String strengthDialTitle(AppLocalizations l10n, StandardMove move) {
  final title = switch (move) {
    StandardMove.strengthChin => l10n.stdStrengthChinDial,
    StandardMove.strengthDip => l10n.stdStrengthDipDial,
    StandardMove.strengthDeadlift => l10n.stdStrengthDeadliftDial,
    StandardMove.strengthSquat => l10n.stdStrengthSquatDial,
    _ => standardMoveTitle(l10n, move),
  };
  return title.replaceAll('-', '\u2011');
}

String standardMoveTitle(AppLocalizations l10n, StandardMove move) {
  return switch (move) {
    StandardMove.goldChin => l10n.stdGoldChinTitle,
    StandardMove.goldSquatPull => l10n.stdGoldSquatPullTitle,
    StandardMove.goldDips => l10n.stdGoldDipsTitle,
    StandardMove.goldLunge => l10n.stdGoldLungeTitle,
    StandardMove.goldToes => l10n.stdGoldToesTitle,
    StandardMove.goldBurpee => l10n.stdGoldBurpeeTitle,
    StandardMove.silverRow => l10n.stdSilverRowTitle,
    StandardMove.silverHexSquat => l10n.stdSilverHexTitle,
    StandardMove.silverBenchDip => l10n.stdSilverBenchTitle,
    StandardMove.silverLunge => l10n.stdSilverLungeTitle,
    StandardMove.silverSitUp => l10n.stdSilverSitTitle,
    StandardMove.silverSnatch => l10n.stdSilverSnatchTitle,
    StandardMove.bronzeChin => l10n.stdBronzeChinTitle,
    StandardMove.bronzeSquat => l10n.stdBronzeSquatTitle,
    StandardMove.bronzePushUp => l10n.stdBronzePushTitle,
    StandardMove.bronzeLunge => l10n.stdBronzeLungeTitle,
    StandardMove.bronzeSitUp => l10n.stdBronzeSitTitle,
    StandardMove.bronzeSwing => l10n.stdBronzeSwingTitle,
    StandardMove.strengthChin => l10n.stdStrengthChinTitle,
    StandardMove.strengthDip => l10n.stdStrengthDipTitle,
    StandardMove.strengthDeadlift => l10n.stdStrengthDeadliftTitle,
    StandardMove.strengthSquat => l10n.stdStrengthSquatTitle,
    StandardMove.speedFitBurpee => l10n.speedFitCourseBurpees,
    StandardMove.speedFitPullUp => l10n.speedFitCoursePullUps,
    StandardMove.speedFitLunge => l10n.speedFitCourseLunges,
  };
}

String standardMoveBody(AppLocalizations l10n, StandardMove move) {
  return switch (move) {
    StandardMove.goldChin => l10n.stdGoldChinBody,
    StandardMove.goldSquatPull => l10n.stdGoldSquatPullBody,
    StandardMove.goldDips => l10n.stdGoldDipsBody,
    StandardMove.goldLunge => l10n.stdGoldLungeBody,
    StandardMove.goldToes => l10n.stdGoldToesBody,
    StandardMove.goldBurpee => l10n.stdGoldBurpeeBody,
    StandardMove.silverRow => l10n.stdSilverRowBody,
    StandardMove.silverHexSquat => l10n.stdSilverHexBody,
    StandardMove.silverBenchDip => l10n.stdSilverBenchBody,
    StandardMove.silverLunge => l10n.stdSilverLungeBody,
    StandardMove.silverSitUp => l10n.stdSilverSitBody,
    StandardMove.silverSnatch => l10n.stdSilverSnatchBody,
    StandardMove.bronzeChin => l10n.stdBronzeChinBody,
    StandardMove.bronzeSquat => l10n.stdBronzeSquatBody,
    StandardMove.bronzePushUp => l10n.stdBronzePushBody,
    StandardMove.bronzeLunge => l10n.stdBronzeLungeBody,
    StandardMove.bronzeSitUp => l10n.stdBronzeSitBody,
    StandardMove.bronzeSwing => l10n.stdBronzeSwingBody,
    StandardMove.strengthChin => l10n.stdStrengthChinBody,
    StandardMove.strengthDip => l10n.stdStrengthDipBody,
    StandardMove.strengthDeadlift => l10n.stdStrengthDeadliftBody,
    StandardMove.strengthSquat => l10n.stdStrengthSquatBody,
    StandardMove.speedFitBurpee => l10n.stdSpeedFitBurpeeBody,
    StandardMove.speedFitPullUp => l10n.stdSpeedFitPullUpBody,
    StandardMove.speedFitLunge => l10n.stdSpeedFitLungeBody,
  };
}

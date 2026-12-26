import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/training_name.dart';
import 'package:fitness_challenge/features/profile/presentation/standard_name.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Names and numbers of the progress lines in the language and units chosen.
final class ProgressText {
  ProgressText(BuildContext context, this.units)
    : l10n = context.l10n,
      _locale = Localizations.localeOf(context).toString();

  final AppLocalizations l10n;
  final MeasurementSystem units;
  final String _locale;

  late final NumberFormat _number = NumberFormat.decimalPatternDigits(
    locale: _locale,
    decimalDigits: 1,
  )..minimumFractionDigits = 0;

  String date(DateTime at) => DateFormat.MMMd(_locale).format(at.toLocal());

  /// What the line belongs to: an exercise, or a whole training.
  String name(ProgressMetric metric) {
    if (metric.key.isNotEmpty && metric.topic != ProgressTopic.speedFitTime) {
      return _exercise(metric.key);
    }
    return trainingName(metric.kind, metric.cardio);
  }

  /// Exercise as the weekly advice names it. A lift to be made easier says by
  /// how much, and an EMOM exercise says where it comes from.
  String advised(ProgressMetric metric, {bool isReduced = false}) {
    if (metric.topic == ProgressTopic.emomReps) {
      return '${name(metric)} (${metric.kind.label})';
    }
    final double? step = isReduced
        ? strengthLiftOf(metric.key)?.weeklyStepKg
        : null;
    if (step == null) {
      return name(metric);
    }
    final double shownStep = shown(ProgressTopic.strengthVolume, step);
    final String amount = units == MeasurementSystem.imperial
        ? _number.format(shownStep)
        : _weight(shownStep);
    return '${name(metric)} (−$amount ${BodyWeight.unit(units)})';
  }

  String trainingName(TrainingKind kind, CardioStyle? cardio) {
    if (cardio != null) {
      return cardioStyleName(l10n, cardio);
    }
    return switch (kind) {
      TrainingKind.strength => l10n.programPartStrength,
      TrainingKind.gold ||
      TrainingKind.silver ||
      TrainingKind.bronze => l10n.progressSimulationOf(
        standardName(l10n, TrainingStandardLabel.parse(kind.name)),
      ),
      _ => kind.label,
    };
  }

  String _exercise(String key) {
    final StandardMove? move = StandardMove.values.asNameMap()[key];
    if (move != null) {
      return standardMoveTitle(l10n, move);
    }
    final int? index = int.tryParse(
      key.replaceFirst(RegExp(r'^(?:exercise|lift)'), ''),
    );
    return index == null ? key : l10n.exerciseNumber(index + 1);
  }

  /// Repetitions a Speed Fit line belongs to.
  String repetitions(ProgressMetric metric) {
    final int? count = int.tryParse(metric.key);
    return count == null
        ? l10n.progressRepetitionsUnknown
        : l10n.progressRepetitionCount(count);
  }

  /// Title of the chart.
  String title(ProgressMetric metric) => switch (metric.topic) {
    ProgressTopic.estimatedMax => l10n.progressEstimatedMax,
    ProgressTopic.strengthVolume => l10n.progressVolume,
    ProgressTopic.emomReps => l10n.progressionRepetitions,
    ProgressTopic.stationPace => l10n.progressStationPace,
    ProgressTopic.stationTotal => l10n.progressStationTotal,
    ProgressTopic.sessionLength => l10n.progressSessionLength,
    ProgressTopic.speedFitTime => repetitions(metric),
    ProgressTopic.recovery =>
      metric.kind == TrainingKind.emom
          ? l10n.progressDropEmom
          : l10n.progressDrop,
    ProgressTopic.peakPulse ||
    ProgressTopic.recoveredPulse => l10n.progressionHeart,
  };

  /// One line that explains the chart.
  String? hint(ProgressMetric metric) => switch (metric.topic) {
    ProgressTopic.estimatedMax => l10n.progressEstimatedMaxHint,
    ProgressTopic.strengthVolume => l10n.progressionStrengthHint(
      BodyWeight.unit(units),
    ),
    ProgressTopic.emomReps => l10n.progressEmomHint,
    ProgressTopic.stationPace => l10n.progressStationPaceHint,
    ProgressTopic.speedFitTime => l10n.progressSpeedFitHint,
    ProgressTopic.recovery =>
      metric.kind == TrainingKind.emom
          ? l10n.progressDropEmomHint
          : l10n.progressDropHint,
    _ => null,
  };

  /// The hint, and with a plan also how the plan was made.
  String? explanation(ProgressMetric metric) {
    final String? hint = this.hint(metric);
    final String? band = _bandHint(metric);
    if (hint == null || band == null) {
      return hint ?? band;
    }
    return hint.endsWith('.') ? '$hint $band' : '$hint. $band';
  }

  String? _bandHint(ProgressMetric metric) => metric.band.isEmpty
      ? null
      : switch (metric.topic) {
          ProgressTopic.estimatedMax => l10n.progressStrengthBand,
          ProgressTopic.emomReps => l10n.progressEmomBand,
          _ => null,
        };

  String unit(ProgressMetric metric) => switch (metric.topic) {
    ProgressTopic.estimatedMax ||
    ProgressTopic.strengthVolume => BodyWeight.unit(units),
    ProgressTopic.recovery ||
    ProgressTopic.peakPulse ||
    ProgressTopic.recoveredPulse => l10n.bpm,
    _ => '',
  };

  /// The stored value in the units shown.
  double shown(ProgressTopic topic, double value) {
    return topic.isKilograms && units == MeasurementSystem.imperial
        ? value * BodyWeight.poundsPerKilogram
        : value;
  }

  String value(ProgressTopic topic, double value) => switch (topic) {
    ProgressTopic.recovery => _signed(-value.round(), '${value.round().abs()}'),
    _ => _plain(topic, value),
  };

  String _plain(ProgressTopic topic, double value) {
    final double shown = this.shown(topic, value);
    return switch (topic) {
      // An estimate has no better precision than half a kilogram.
      ProgressTopic.estimatedMax => _number.format((shown * 2).round() / 2),
      ProgressTopic.stationPace => _number.format(shown),
      ProgressTopic.sessionLength => _clock(shown.round()),
      ProgressTopic.speedFitTime => _tenths(shown),
      _ => _number.format(shown.round()),
    };
  }

  /// Value with its unit.
  String full(ProgressMetric metric, double value) {
    final String unit = this.unit(metric);
    final String number = this.value(metric.topic, value);
    return unit.isEmpty ? number : '$number $unit';
  }

  /// Difference from the first training. Null after a single one.
  String? change(ProgressMetric metric) {
    final double? change = metric.change;
    if (change == null) {
      return null;
    }
    final String amount = switch (metric.topic) {
      ProgressTopic.speedFitTime =>
        '${_number.format((change.abs() * 10).round() / 10)} s',
      _ => _plain(metric.topic, change.abs()),
    };
    return _signed(change, amount);
  }

  /// "35–48".
  String range(ProgressTopic topic, ProgressTarget target) {
    return '${_plain(topic, target.low)}–${_plain(topic, target.high)}';
  }

  /// "80 kg · 5, 5, 4". Null for a value without sets.
  String? sets(ProgressPoint point) {
    final double? load = point.loadKg;
    if (load == null || point.sets.isEmpty) {
      return null;
    }
    final double shownLoad = shown(ProgressTopic.strengthVolume, load);
    return '${_weight(shownLoad)} ${BodyWeight.unit(units)} · '
        '${point.sets.join(', ')}';
  }

  /// Plates come in quarters of a kilogram, so a load keeps two decimals.
  String _weight(double value) {
    return (NumberFormat.decimalPatternDigits(
      locale: _locale,
      decimalDigits: 2,
    )..minimumFractionDigits = 0).format(value);
  }

  /// Number of the vertical axis. Steps closer than one keep a decimal.
  String axis(ProgressTopic topic, double value, {required bool isFine}) {
    return switch (topic) {
      ProgressTopic.sessionLength || ProgressTopic.speedFitTime => _clock(
        value.round(),
      ),
      _ => _number.format(isFine ? value : value.round()),
    };
  }

  static String _signed(num value, String amount) {
    return value > 0
        ? '+$amount'
        : value < 0
        ? '−$amount'
        : amount;
  }

  static String _clock(int seconds) {
    final Duration time = Duration(seconds: seconds);
    final String rest = '${time.inSeconds.remainder(60)}'.padLeft(2, '0');
    return time.inHours == 0
        ? '${time.inMinutes}:$rest'
        : '${time.inHours}:'
              '${'${time.inMinutes.remainder(60)}'.padLeft(2, '0')}:$rest';
  }

  static String _tenths(double seconds) {
    final int tenths = (seconds * 10).floor();
    return '${_clock(tenths ~/ 10)}.${tenths % 10}';
  }
}

/// Smallest height of a chart in its own units, so that a change of one beat
/// or of half a percent stays a small one.
double smallestSpan(ProgressTopic topic, double highest) => switch (topic) {
  ProgressTopic.recovery ||
  ProgressTopic.peakPulse ||
  ProgressTopic.recoveredPulse => 12,
  _ => highest.abs() * 0.08,
};

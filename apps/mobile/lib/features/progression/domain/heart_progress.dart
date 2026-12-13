part of 'training_progress.dart';

/// Two lines for the whole session: the mean peak, and the mean pulse after rest.
///
/// EMOM reads the pulse at the start of the next minute. Strength and the
/// standards read the pulse when the rest ends, including a final cooldown.
/// Older sessions have no stretches, so they add no point. Volume stays.
List<ProgressChart> _heartCharts(
  TrainingKind kind,
  List<SavedTraining> sessions,
) {
  final List<ProgressPoint> peaks = <ProgressPoint>[];
  final List<ProgressPoint> afterRest = <ProgressPoint>[];
  for (final SavedTraining session in sessions) {
    final List<BoutPulse> pulses = boutPulses(session).toList()
      ..sort((BoutPulse a, BoutPulse b) => a.startedAt.compareTo(b.startedAt));
    if (pulses.isNotEmpty) {
      var peakSum = 0;
      for (final BoutPulse pulse in pulses) {
        peakSum += pulse.peak;
      }
      peaks.add(
        ProgressPoint(
          sessionId: session.id,
          at: session.startedAt,
          value: peakSum / pulses.length,
        ),
      );
      var floorSum = 0;
      var floorCount = 0;
      for (var index = 0; index < pulses.length; index++) {
        final int? drop = pulses[index].drop;
        if (drop == null) {
          continue;
        }
        final bool last = index == pulses.length - 1;
        if (kind == TrainingKind.emom && last) {
          continue;
        }
        floorSum += pulses[index].peak - drop;
        floorCount += 1;
      }
      if (floorCount > 0) {
        afterRest.add(
          ProgressPoint(
            sessionId: session.id,
            at: session.startedAt,
            value: floorSum / floorCount,
          ),
        );
      }
    }
  }
  final String floorKey = kind == TrainingKind.emom
      ? 'meanBeforeMinute'
      : 'meanAfterRest';
  return _present(<ProgressChart?>[
    if (peaks.isNotEmpty || afterRest.isNotEmpty)
      ProgressChart(
        measure: ProgressMeasure.sessionHeart,
        series: <ProgressSeries>[
          if (peaks.isNotEmpty) ProgressSeries(key: 'meanPeak', points: peaks),
          if (afterRest.isNotEmpty)
            ProgressSeries(key: floorKey, points: afterRest),
        ],
      ),
  ]);
}

int? _prescribed(SavedTraining session, EffortPhase phase) {
  for (final EffortSpan span in session.effortSpans) {
    if (span.phase == phase && span.prescribedSeconds > 0) {
      return span.prescribedSeconds;
    }
  }
  return null;
}

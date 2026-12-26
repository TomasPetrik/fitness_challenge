part of 'training_progress.dart';

/// Mean drop of the heart rate in the minute after each effort, with the mean
/// peak and the mean recovered pulse under it.
///
/// EMOM reads the pulse before the next minute, see [BoutPulse]. Sessions
/// without a strap or without stored stretches add no point.
ProgressMetric? _recovery(
  List<SavedTraining> sessions,
  TrainingKind kind, {
  CardioStyle? style,
}) {
  final Map<String, List<BoutPulse>> measured = <String, List<BoutPulse>>{
    for (final SavedTraining session in sessions)
      session.id: <BoutPulse>[
        for (final BoutPulse pulse in boutPulses(session))
          if (pulse.drop != null) pulse,
      ],
  };
  ProgressMetric? line(
    ProgressTopic topic,
    int Function(BoutPulse pulse) read, {
    List<ProgressMetric> more = const <ProgressMetric>[],
  }) {
    return _session(
      topic,
      kind,
      sessions,
      (SavedTraining session) {
        final List<BoutPulse> pulses = measured[session.id]!;
        if (pulses.isEmpty) {
          return null;
        }
        var sum = 0;
        for (final BoutPulse pulse in pulses) {
          sum += read(pulse);
        }
        return sum / pulses.length;
      },
      cardio: style,
      more: more,
    );
  }

  return line(
    ProgressTopic.recovery,
    (BoutPulse pulse) => pulse.drop!,
    more: <ProgressMetric>[
      ?line(ProgressTopic.peakPulse, (BoutPulse pulse) => pulse.peak),
      ?line(
        ProgressTopic.recoveredPulse,
        (BoutPulse pulse) => pulse.peak - pulse.drop!,
      ),
    ],
  );
}

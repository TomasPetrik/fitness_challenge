/// Reference maximum and the five training zones derived from it.
///
/// Maximum heart rate uses the Tanaka formula, 208 − 0.7 × age. Zone edges
/// are fixed fractions of that maximum: 50, 60, 70, 80, 90 and 100 percent.
/// A known resting heart rate switches the same fractions onto heart-rate
/// reserve (Karvonen), while the top of zone 5 stays the reference maximum.
final class HeartRateZoneScale {
  const HeartRateZoneScale({required this.maxBpm, required this.zones});

  final int maxBpm;

  /// Zone 1 is first, zone 5 is last.
  final List<HeartRateZone> zones;

  HeartRateZone get zone1 => zones[0];

  factory HeartRateZoneScale.fromProfile(HeartRateProfile profile) {
    final maxBpm = referenceMaxBpm(profile.ageYears);
    final restingBpm = profile.restingBpm;
    final int reserveBase;
    final int reserveSpan;
    if (restingBpm != null && restingBpm > 30 && restingBpm < maxBpm) {
      reserveBase = restingBpm;
      reserveSpan = maxBpm - restingBpm;
    } else {
      reserveBase = 0;
      reserveSpan = maxBpm;
    }

    int edge(double fraction) {
      return (reserveBase + reserveSpan * fraction).round();
    }

    final bounds = <int>[
      for (final fraction in _fractions) edge(fraction),
      maxBpm,
    ];
    return HeartRateZoneScale(
      maxBpm: maxBpm,
      zones: <HeartRateZone>[
        for (var index = 0; index < 5; index++)
          HeartRateZone(
            number: index + 1,
            lowerBpm: bounds[index],
            upperBpm: bounds[index + 1],
          ),
      ],
    );
  }

  /// Null when the pulse is below zone 1 and must not be drawn.
  HeartRateZone? zoneFor(int bpm) {
    if (bpm < zone1.lowerBpm) {
      return null;
    }
    for (final zone in zones) {
      final isTop = zone.number == 5;
      final inside =
          bpm >= zone.lowerBpm &&
          (isTop ? bpm <= zone.upperBpm : bpm < zone.upperBpm);
      if (inside) {
        return zone;
      }
    }
    return zones.last;
  }
}

final class HeartRateZone {
  const HeartRateZone({
    required this.number,
    required this.lowerBpm,
    required this.upperBpm,
  });

  final int number;
  final int lowerBpm;
  final int upperBpm;
}

final class HeartRateProfile {
  const HeartRateProfile({required this.ageYears, this.restingBpm});

  final int ageYears;
  final int? restingBpm;
}

/// Tanaka, 2001. Tenths stay integer: 208.0 − 0.7 × age.
int referenceMaxBpm(int ageYears) {
  return (2080 - (7 * ageYears)) ~/ 10;
}

const List<double> _fractions = <double>[0.5, 0.6, 0.7, 0.8, 0.9];

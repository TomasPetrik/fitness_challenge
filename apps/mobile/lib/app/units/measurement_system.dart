/// Kilograms or pounds. Body weight is always stored in kilograms.
enum MeasurementSystem { metric, imperial }

abstract final class BodyWeight {
  static const double poundsPerKilogram = 2.2046226218;

  static String unit(MeasurementSystem system) {
    return system == MeasurementSystem.metric ? 'kg' : 'lb';
  }

  static int display(int kilograms, MeasurementSystem system) {
    if (system == MeasurementSystem.metric) {
      return kilograms;
    }
    return (kilograms * poundsPerKilogram).round();
  }

  /// The stored kilogram weight, or null when [shown] is outside the range.
  static int? kilograms(
    int shown,
    MeasurementSystem system, {
    required int minimumKg,
    required int maximumKg,
  }) {
    final kilograms = system == MeasurementSystem.metric
        ? shown
        : (shown / poundsPerKilogram).round();
    if (kilograms < minimumKg || kilograms > maximumKg) {
      return null;
    }
    return kilograms;
  }

  /// Adds the current unit to a plain number. Notes such as "BW+10" stay as written.
  static String stamp(String raw, MeasurementSystem system) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || !RegExp(r'^\d+([.,]\d+)?$').hasMatch(trimmed)) {
      return trimmed;
    }
    return '$trimmed ${unit(system)}';
  }
}

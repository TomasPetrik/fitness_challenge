/// Parses a logged lift weight into kilograms.
double? strengthWeightKilograms(String raw) {
  final RegExpMatch? match = RegExp(
    r'^(\d+(?:[.,]\d+)?)\s*(kg|lb)?$',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (match == null) {
    return null;
  }
  final double? number = double.tryParse(match.group(1)!.replaceAll(',', '.'));
  if (number == null || number <= 0) {
    return null;
  }
  if ((match.group(2) ?? '').toLowerCase() == 'lb') {
    return number / 2.2046226218;
  }
  return number;
}
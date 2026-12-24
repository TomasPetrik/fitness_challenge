/// One training row returned from POST /api/v1/trainings.
final class TrainingUploadOutcome {
  const TrainingUploadOutcome({
    required this.id,
    required this.updatedAt,
    required this.accepted,
  });

  final String id;
  final DateTime updatedAt;
  final bool accepted;
}

List<TrainingUploadOutcome> uploadOutcomesFromResponse(
  Map<String, Object?> response,
) {
  final Object? raw = response['results'];
  if (raw is! List) {
    return const <TrainingUploadOutcome>[];
  }
  final List<TrainingUploadOutcome> outcomes = <TrainingUploadOutcome>[];
  for (final Object? item in raw) {
    if (item is! Map) {
      continue;
    }
    final Map<String, Object?> row = Map<String, Object?>.from(item);
    final Object? id = row['id'];
    final Object? updated = row['updated_at'];
    final Object? accepted = row['accepted'];
    if (id is! String || updated is! String) {
      continue;
    }
    outcomes.add(
      TrainingUploadOutcome(
        id: id,
        updatedAt: DateTime.parse(updated).toUtc(),
        accepted: accepted == true,
      ),
    );
  }
  return outcomes;
}
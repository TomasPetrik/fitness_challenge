import 'package:drift/native.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/data/drift_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HistoryDatabase database;
  late DriftTrainingHistoryRepository repository;

  setUp(() {
    database = HistoryDatabase(NativeDatabase.memory());
    repository = DriftTrainingHistoryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('each training kind round-trips without losing fields', () async {
    for (final TrainingKind kind in TrainingKind.values) {
      final SavedTraining training = _training(
        kind,
        startedAt: DateTime.utc(2026, 6, 1, 8, kind.index),
      );
      await repository.save(training);
      final SavedTraining? loaded = await repository.load(training.id);
      expect(loaded, isNotNull, reason: kind.name);
      _expectSame(loaded!, training);
    }
  });

  test('summary list hides samples and skips deleted rows', () async {
    final SavedTraining kept = _training(TrainingKind.gold);
    final SavedTraining removed = _training(
      TrainingKind.emom,
      startedAt: DateTime.utc(2026, 6, 2, 8),
    );
    await repository.save(kept);
    await repository.save(removed);
    await repository.delete(removed.id);

    final List<TrainingSummary> summaries = await repository
        .watchSummaries()
        .first;
    expect(summaries, hasLength(1));
    expect(summaries.single.id, kept.id);
    expect(summaries.single.averageBpm, kept.averageBpm);
    expect(summaries.single.maxBpm, kept.maxBpm);
    expect(summaries.single.sampleCount, kept.samples.length);

    await database.customStatement('DELETE FROM heart_rate_samples');
    final List<TrainingSummary> after = await repository.watchSummaries().first;
    expect(after.single.sampleCount, kept.samples.length);
    expect(after.single.averageBpm, kept.averageBpm);
  });

  test('two samples with the same timestamp keep their order', () async {
    final DateTime at = DateTime.utc(2026, 6, 1, 8, 0, 0, 0, 40);
    final SavedTraining training = SavedTraining(
      id: 'same-time',
      startedAt: DateTime.utc(2026, 6, 1, 8),
      endedAt: DateTime.utc(2026, 6, 1, 8, 5),
      samples: <HeartRateMeasurement>[
        HeartRateMeasurement(bpm: 120, timestamp: at),
        HeartRateMeasurement(bpm: 121, timestamp: at),
      ],
    );
    await repository.save(training);
    final SavedTraining loaded = (await repository.load(training.id))!;
    expect(loaded.samples.map((HeartRateMeasurement s) => s.bpm), <int>[
      120,
      121,
    ]);
    expect(loaded.samples.first.timestamp.isUtc, isTrue);
    expect(loaded.samples.first.timestamp.microsecond, 40);
  });

  test(
    'an active training stays out of history until it is completed',
    () async {
      final DateTime started = DateTime.utc(2026, 6, 1, 8);
      final String id = started.millisecondsSinceEpoch.toString();
      await repository.beginActive(
        id: id,
        startedAt: started,
        kind: TrainingKind.emom,
      );
      await repository.appendActiveSamples(id, <HeartRateMeasurement>[
        HeartRateMeasurement(
          bpm: 130,
          timestamp: started.add(const Duration(seconds: 2, microseconds: 11)),
        ),
      ]);
      await repository.saveActiveDetails(
        SavedTraining(
          id: id,
          startedAt: started,
          endedAt: started,
          samples: const <HeartRateMeasurement>[],
          kind: TrainingKind.emom,
          effortSpans: <EffortSpan>[
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 0,
              round: 0,
              startedAt: started,
              endedAt: started.add(const Duration(seconds: 40)),
              prescribedSeconds: 40,
            ),
          ],
        ),
      );

      expect(await repository.loadAll(), isEmpty);
      expect(await repository.load(id), isNull);
      final SavedTraining? active = await repository.loadActive();
      expect(active?.samples.single.bpm, 130);
      expect(active?.samples.single.timestamp.microsecond, 11);
      expect(active?.effortSpans, hasLength(1));
      expect(await repository.pendingUploads(), isEmpty);

      await repository.save(
        SavedTraining(
          id: id,
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 3)),
          samples: active!.samples,
          effortSpans: active.effortSpans,
          kind: TrainingKind.emom,
        ),
      );
      expect(await repository.loadActive(), isNull);
      expect((await repository.loadAll()).single.id, id);
    },
  );

  test('discarding an interrupted training removes the active row', () async {
    final DateTime started = DateTime.utc(2026, 6, 1, 9);
    await repository.beginActive(
      id: started.millisecondsSinceEpoch.toString(),
      startedAt: started,
      kind: TrainingKind.gold,
    );
    await repository.discardActive();
    expect(await repository.loadActive(), isNull);
    expect(await repository.loadAll(), isEmpty);
  });

  test('a blank later save keeps logged work', () async {
    final SavedTraining logged = _training(TrainingKind.strength);
    await repository.save(logged);
    await repository.save(
      SavedTraining(
        id: logged.id,
        startedAt: logged.startedAt,
        endedAt: logged.endedAt,
        samples: logged.samples,
        kind: logged.kind,
      ),
    );
    final SavedTraining loaded = (await repository.load(logged.id))!;
    expect(loaded.exerciseWeights, logged.exerciseWeights);
    expect(loaded.exerciseSetReps, logged.exerciseSetReps);
  });
}

SavedTraining _training(TrainingKind kind, {DateTime? startedAt}) {
  final DateTime started = startedAt ?? DateTime.utc(2026, 6, 1, 8, 0, 0, 0, 7);
  return SavedTraining(
    id: started.millisecondsSinceEpoch.toString(),
    startedAt: started,
    endedAt: started.add(const Duration(minutes: 12)),
    kind: kind,
    cardioMode: kind == TrainingKind.cardio ? 'sprint' : null,
    exerciseReps: kind == TrainingKind.emom ? const <int?>[8, null] : const [],
    exerciseWeights: kind == TrainingKind.strength
        ? const <String>['20', '']
        : const <String>[],
    exerciseSetReps: kind == TrainingKind.strength
        ? const <List<int?>>[
            <int?>[5, null],
          ]
        : const <List<int?>>[],
    emomCounts: kind == TrainingKind.emom ? const <int>[4] : const <int>[],
    exerciseMoves: kind == TrainingKind.emom
        ? const <String>['goldChin']
        : const <String>[],
    effortSpans: <EffortSpan>[
      EffortSpan(
        phase: EffortPhase.work,
        exercise: 0,
        round: 0,
        startedAt: started,
        endedAt: started.add(const Duration(seconds: 20)),
        prescribedSeconds: 20,
      ),
    ],
    samples: <HeartRateMeasurement>[
      HeartRateMeasurement(
        bpm: 118,
        timestamp: started.subtract(const Duration(microseconds: 250)),
      ),
      HeartRateMeasurement(
        bpm: 132,
        timestamp: started.add(const Duration(seconds: 1, microseconds: 9)),
      ),
    ],
  );
}

void _expectSame(SavedTraining loaded, SavedTraining original) {
  expect(loaded.id, original.id);
  expect(loaded.startedAt.isAtSameMomentAs(original.startedAt), isTrue);
  expect(loaded.endedAt.isAtSameMomentAs(original.endedAt), isTrue);
  expect(loaded.startedAt.isUtc, isTrue);
  expect(loaded.kind, original.kind);
  expect(loaded.cardioMode, original.cardioMode);
  expect(loaded.exerciseReps, original.exerciseReps);
  expect(loaded.exerciseWeights, original.exerciseWeights);
  expect(loaded.exerciseSetReps, original.exerciseSetReps);
  expect(loaded.emomCounts, original.emomCounts);
  expect(loaded.exerciseMoves, original.exerciseMoves);
  expect(loaded.effortSpans, hasLength(original.effortSpans.length));
  expect(loaded.samples, hasLength(original.samples.length));
  for (var index = 0; index < original.samples.length; index++) {
    expect(loaded.samples[index].bpm, original.samples[index].bpm);
    expect(
      loaded.samples[index].timestamp.isAtSameMomentAs(
        original.samples[index].timestamp,
      ),
      isTrue,
    );
  }
  expect(loaded.averageBpm, original.averageBpm);
  expect(loaded.maxBpm, original.maxBpm);
}

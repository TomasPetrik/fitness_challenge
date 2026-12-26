import 'dart:io';

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_device_config.dart';
import 'golden_screen_registry.dart';
import 'golden_test_app.dart';
import 'golden_test_data.dart';

void main() {
  test('every training kind has eight deterministic sessions', () {
    expect(TrainingKind.values, hasLength(8));
    final Set<String> ids = <String>{};
    for (final TrainingKind kind in TrainingKind.values) {
      final rows = GoldenTestData.ofKind(kind);
      expect(rows, hasLength(8), reason: kind.name);
      for (final row in rows) {
        expect(ids.add(row.id), isTrue, reason: row.id);
        expect(row.endedAt.isAfter(row.startedAt), isTrue, reason: row.id);
        expect(row.samples, isNotEmpty, reason: row.id);
        expect(row.isDeleted, isFalse);
      }
    }
    expect(GoldenTestData.trainings, hasLength(64));
    expect(GoldenTestData.few, hasLength(3));

    final strength = GoldenTestData.ofKind(TrainingKind.strength).first;
    expect(
      strength.exerciseWeights.where((String w) => w.isNotEmpty),
      hasLength(3),
    );
    expect(strength.exerciseSetReps, hasLength(3));

    final gold = GoldenTestData.newest(TrainingKind.gold);
    expect(gold.exerciseReps.whereType<int>(), hasLength(6));
    expect(gold.exerciseMoves, hasLength(6));

    final emom = GoldenTestData.newest(TrainingKind.emom);
    expect(emom.emomCounts, isNotEmpty);
    expect(emom.exerciseSetReps, isNotEmpty);
  });

  test('device profiles keep physical size equal to logical times ratio', () {
    expect(GoldenDeviceConfig.all, hasLength(5));
    for (final GoldenDeviceConfig device in GoldenDeviceConfig.all) {
      expect(
        device.logicalWidth * device.devicePixelRatio,
        closeTo(device.physicalWidth, 0.05),
        reason: device.id,
      );
      expect(
        device.logicalHeight * device.devicePixelRatio,
        closeTo(device.physicalHeight, 0.05),
        reason: device.id,
      );
      expect(device.exportWidth, device.physicalWidth.round());
      expect(device.exportHeight, device.physicalHeight.round());
    }
  });

  test('the registry names every shot once', () {
    final List<GoldenShot> shots = goldenScreenRegistry();
    final Set<String> ids = <String>{};
    for (final GoldenShot shot in shots) {
      expect(ids.add(shot.id), isTrue, reason: shot.id);
      expect(shot.location.startsWith('/'), isTrue, reason: shot.id);
    }
    expect(shots.length, greaterThan(40));
  });

  testWidgets('premium and free accounts show different plan access', (
    tester,
  ) async {
    final Directory sandbox =
        await tester.runAsync(
              () => Directory.systemTemp.createTemp('fch-golden-check'),
            )
            as Directory;
    addTearDown(() {
      if (sandbox.existsSync()) {
        sandbox.deleteSync(recursive: true);
      }
    });
    Future<void> show(String id) async {
      final GoldenShot shot = goldenScreenRegistry().firstWhere(
        (GoldenShot item) => item.id == id,
      );
      await tester.pumpWidget(goldenTestApp(shot: shot, sandbox: sandbox));
      await tester.pump();
      await tester.pump();
    }

    await show('dashboard');
    expect(find.text('PROGRAM'), findsWidgets);
    expect(find.text('CVIKY'), findsNothing);

    await show('dashboard_free');
    expect(find.text('CVIKY'), findsWidgets);
    expect(find.text('PROGRAM'), findsNothing);

    await show('my_plans');
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('Otvoriť program'), findsOneWidget);
    expect(find.text('Získať program'), findsNWidgets(2));
    expect(find.text('€49.00'), findsNothing);
    expect(find.text('€29.00'), findsOneWidget);
    expect(find.text('€39.00'), findsOneWidget);

    await show('my_plans_free');
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('Získať program'), findsNWidgets(3));
    expect(find.text('€49.00'), findsOneWidget);
  });

  test('memory history does not touch a backend', () async {
    final MemoryTrainingHistoryRepository repository =
        MemoryTrainingHistoryRepository(GoldenTestData.trainings);
    final loaded = await repository.loadAll();
    expect(loaded, hasLength(64));
    expect(loaded.first.startedAt.isAfter(loaded.last.startedAt), isTrue);
    expect(await repository.load(loaded.first.id), isNotNull);
  });
}

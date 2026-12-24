import 'dart:io';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('program_inputs');
  });

  tearDown(() => directory.delete(recursive: true));

  final ProgramInputs changed =
      const ProgramInputs(
            length: PreparationLength.fourMonthsOrMore,
            longPreparationMonths: 7,
            level: StandardLevel.bronze,
            sex: Sex.female,
            bodyWeightKg: 62.5,
            maxEntryMode: MaxEntryMode.repetitionTest,
          )
          .withLift(
            StrengthLift.squat,
            const LiftResult(loadKg: 82.5, repetitions: 3),
          )
          .withTestResult(ProgramExercise.lunge, 12)
          .withVerifiedStart(ProgramExercise.lunge, 3)
          .normalized();

  test('every input comes back after a restart', () async {
    expect(await ProgramInputsStore(() async => directory).load(), isNull);

    await ProgramInputsStore(() async => directory).save(changed);

    expect(await ProgramInputsStore(() async => directory).load(), changed);
  });

  test('quick edits keep the last value', () async {
    final ProgramInputsStore store = ProgramInputsStore(() async => directory);
    await Future.wait(<Future<void>>[
      for (var weight = 60; weight <= 90; weight++)
        store.save(ProgramInputs(bodyWeightKg: weight.toDouble())),
    ]);

    expect((await store.load())?.bodyWeightKg, 90);
  });

  test('deleted and broken files start from scratch', () async {
    final ProgramInputsStore store = ProgramInputsStore(() async => directory);
    await store.save(changed);
    await store.delete();
    expect(await store.load(), isNull);

    await File(
      '${directory.path}/training_program_inputs.json',
    ).writeAsString('{broken');
    expect(await store.load(), isNull);
  });

  test('one bad value does not lose the rest', () {
    final Map<String, Object?> json = changed.toJson()..['level'] = 'platinum';

    final ProgramInputs? parsed = ProgramInputs.tryParse(json);

    expect(parsed, changed.copyWith(level: StandardLevel.gold));
    expect(ProgramInputs.tryParse('nope'), isNull);
  });
}

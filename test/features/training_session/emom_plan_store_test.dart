import 'dart:io';

import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the last EMOM order and counts come back next time', () async {
    final directory = await Directory.systemTemp.createTemp('emom_plan');
    addTearDown(() => directory.delete(recursive: true));
    final store = EmomPlanStore(() async => directory);

    expect(await store.load(), isNull);

    const plan = EmomPlan(
      level: StandardLevel.silver,
      slots: <EmomSlot>[
        EmomSlot(move: StandardMove.silverSnatch, emoms: 8),
        EmomSlot(move: StandardMove.silverRow, emoms: 12),
      ],
      exerciseBreak: Duration(seconds: 15),
    );
    await store.save(plan);

    final stored = await store.load();
    expect(stored?.level, StandardLevel.silver);
    expect(stored?.exerciseBreak, const Duration(seconds: 15));
    expect(stored?.slots.map((EmomSlot slot) => slot.move), <StandardMove>[
      StandardMove.silverSnatch,
      StandardMove.silverRow,
    ]);
    expect(stored?.counts, <int>[8, 12]);
  });

  test('a broken saved plan is ignored', () {
    expect(EmomPlan.tryParse('nope'), isNull);
    expect(
      EmomPlan.tryParse(<String, Object?>{
        'level': 'gold',
        'slots': <Object?>[
          <String, Object?>{'move': 'silverRow', 'emoms': 10},
        ],
      }),
      isNull,
    );
  });
}

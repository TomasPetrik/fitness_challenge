import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a broken plan is left out and the others stay', () {
    final TrainingPlans plans = TrainingPlans.fromApi(<String, Object?>{
      'emom': 'nope',
      'speedFit': <String, Object?>{'seen': true},
      'gold': <String, Object?>{
        'workSeconds': 90,
        'restSeconds': 30,
        'rounds': 8,
        'modality': null,
      },
      'cardio': <String, Object?>{
        'workSeconds': 45,
        'restSeconds': 15,
        'rounds': 8,
        'modality': 'rowing',
      },
    });

    expect(plans.emom, isNull);
    expect(plans.has(TrainingKind.speedFit), isFalse);
    expect(
      plans.intervals[TrainingKind.gold]?.work,
      const Duration(seconds: 90),
    );
    expect(plans.intervals.containsKey(TrainingKind.cardio), isFalse);
    expect(plans.cardio?.sprint.modality, CardioModality.rowing);
    expect(plans.cardio?.mode, CardioMode.sprint);
  });

  test('a download fills only the trainings this phone has not saved', () {
    const TrainingPlans local = TrainingPlans(
      emom: EmomPlan(
        level: StandardLevel.silver,
        slots: <EmomSlot>[EmomSlot(move: StandardMove.silverRow, emoms: 8)],
        exerciseBreak: Duration(seconds: 15),
      ),
    );
    final TrainingPlans remote = TrainingPlans.fromApi(<String, Object?>{
      'emom': <String, Object?>{
        'level': 'gold',
        'breakSeconds': 0,
        'slots': <Object?>[
          <String, Object?>{'move': 'goldChin', 'emoms': 10},
        ],
      },
      'gold': <String, Object?>{
        'workSeconds': 120,
        'restSeconds': 120,
        'rounds': 6,
      },
    });

    final TrainingPlans missing = plansToApply(local: local, remote: remote);

    expect(missing.emom, isNull);
    expect(missing.intervals.containsKey(TrainingKind.gold), isTrue);
    expect(local.emom?.level, StandardLevel.silver);
  });

  test('each cardio type is kept and an older interval plan still loads', () {
    final CardioSetup? setup = CardioSetup.tryParse(<String, Object?>{
      'mode': 'zone2',
      'sprint': <String, Object?>{
        'workSeconds': 10,
        'windowSeconds': 150,
        'modality': 'bike',
      },
      'steady': <String, Object?>{
        'workSeconds': 20,
        'windowSeconds': 165,
        'modality': 'rowing',
      },
      'zone2': <String, Object?>{'minutes': 60, 'modality': 'running'},
    });

    expect(setup?.mode, CardioMode.zone2);
    expect(setup?.sprint.rounds, 6);
    expect(setup?.sprint.roundsIn(CardioSetup.sprintBlock), 6);
    expect(setup?.steady.roundsIn(CardioSetup.steadyBlock), 10);
    expect(setup?.zone.minutes, 60);
    expect(setup?.interval, isNull);

    final CardioSetup? older = CardioSetup.tryParse(<String, Object?>{
      'workSeconds': 45,
      'restSeconds': 15,
      'rounds': 8,
      'modality': 'skiErg',
    });
    expect(older?.sprint.modality, CardioModality.skiErg);
    expect(older?.sprint.window, const Duration(minutes: 3));
  });
}

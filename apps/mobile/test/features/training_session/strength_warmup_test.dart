import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_warmup.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_warmup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pull-up warmups round added load to 5 kg steps', () {
    final sets = strengthWarmupSets(StandardMove.strengthChin, 35);
    expect(sets, <StrengthWarmupSet>[
      const StrengthWarmupSet(repetitions: 3),
      const StrengthWarmupSet(repetitions: 3, addedLoadKg: 20),
    ]);
  });

  test('dip warmups use quarter and half of planned load', () {
    final sets = strengthWarmupSets(StandardMove.strengthDip, 80);
    expect(sets, <StrengthWarmupSet>[
      const StrengthWarmupSet(repetitions: 5),
      const StrengthWarmupSet(repetitions: 5, addedLoadKg: 20),
      const StrengthWarmupSet(repetitions: 3, addedLoadKg: 40),
    ]);
  });

  test('deadlift warmups round to 10 kg', () {
    final sets = strengthWarmupSets(StandardMove.strengthDeadlift, 150);
    expect(sets, <StrengthWarmupSet>[
      const StrengthWarmupSet(repetitions: 5, addedLoadKg: 50),
      const StrengthWarmupSet(repetitions: 4, addedLoadKg: 100),
    ]);
  });

  test('squat warmups match deadlift rounding', () {
    expect(strengthWarmupRoundKg(67, StandardMove.strengthSquat), 70);
    expect(strengthWarmupRoundKg(12, StandardMove.strengthChin), 10);
  });

  testWidgets('a program load keeps its quarter kilograms', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [measurementSystemProvider.overrideWith(_FixedUnits.new)],
        child: MaterialApp(
          locale: const Locale('sk'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          home: Scaffold(
            body: StrengthWarmupCard(
              move: StandardMove.strengthChin,
              initialPlannedKg: 16.25,
              onPlannedKg: (_) {},
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('16,25'), findsOneWidget);
    expect(find.textContaining('10 kg'), findsOneWidget);
  });

  testWidgets('warmup lists numbered sets and the rest between them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [measurementSystemProvider.overrideWith(_FixedUnits.new)],
        child: MaterialApp(
          locale: const Locale('sk'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          home: Scaffold(
            body: StrengthWarmupCard(
              move: StandardMove.strengthDip,
              initialPlannedKg: 80,
              onPlannedKg: (_) {},
              onClose: () {},
            ),
          ),
        ),
      ),
    );

    expect(
      find.text('Pred pracovnými sériami sa rozcvič s týmito váhami.'),
      findsNothing,
    );
    expect(
      find.text('Medzi rozcvikovacími sériami oddychuj 1–2 minúty.'),
      findsOneWidget,
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('5 × na prázdno'), findsOneWidget);
    expect(find.text('5 × 20 kg'), findsOneWidget);
    expect(find.text('3 × 40 kg'), findsOneWidget);
    expect(find.byIcon(Icons.fitness_center), findsNWidgets(3));
  });
}

class _FixedUnits extends MeasurementSystemController {
  @override
  MeasurementSystem build() => MeasurementSystem.metric;
}

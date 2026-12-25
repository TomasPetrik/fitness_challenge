import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_setup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every lift has a figure and the third one can be changed', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    StrengthPlan? chosen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sk'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async {
              chosen = await showStrengthSetupDialog(context);
            },
            child: const Text('OPEN'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    List<StandardMove> figures() => <StandardMove>[
      for (final ExerciseFigure figure in tester.widgetList<ExerciseFigure>(
        find.byType(ExerciseFigure),
      ))
        figure.moves.single,
    ];
    expect(figures(), StrengthPlan.standard().moves);
    expect(find.text('5 × 3-5 opakovaní'), findsNWidgets(3));

    // The figure of the squat is drawn and never settles.
    Future<void> settle() => tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Drep'));
    await settle();
    expect(figures().last, StandardMove.strengthSquat);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.remove).first);
    await settle();
    expect(find.text('4 × 3-5 opakovaní'), findsNWidgets(3));

    await tester.tap(find.text('NASTAV'));
    await settle();
    await settle();
    expect(chosen?.third, StandardMove.strengthSquat);
    expect(chosen?.sets, 4);
  });
}

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_end_screen.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final started = DateTime.utc(2026, 11, 29, 15, 23);

  testWidgets('a finished training uses the history detail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'gold',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 12, seconds: 4)),
          samples: const [],
        ),
        const Locale('sk'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KONIEC TRÉNINGU'), findsOneWidget);
    expect(find.text('DETAIL'), findsNothing);
    expect(find.text('FITNESS CHALLENGE GOLD'), findsOneWidget);
    expect(find.text('12:04'), findsOneWidget);
  });

  testWidgets('speed fit ends on the same summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'sprint',
          startedAt: started,
          endedAt: started.add(const Duration(seconds: 48, milliseconds: 300)),
          samples: const [],
          kind: TrainingKind.speedFit,
        ),
        const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('END OF TRAINING'), findsOneWidget);
    expect(find.text('SPEED FIT'), findsWidgets);
    expect(find.text('00:48.3'), findsOneWidget);
  });
}

Widget _host(SavedTraining training, Locale locale) {
  return ProviderScope(
    overrides: [athleteProfileProvider.overrideWith(_ReadyProfile.new)],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: TrainingEndScreen(training: training),
    ),
  );
}

class _ReadyProfile extends AthleteProfileController {
  @override
  AthleteProfileState build() {
    return const AthleteProfileReady(
      AthleteProfile(
        ageYears: 30,
        sex: Sex.male,
        standards: <TrainingStandard>[TrainingStandard.gold],
      ),
    );
  }
}

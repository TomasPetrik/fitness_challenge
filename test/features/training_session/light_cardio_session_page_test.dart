import 'dart:io';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/locale/locale_preference_store.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cues;
  late _MemoryHistory history;
  late FakeHeartRateRepository heart;

  setUp(() {
    cues = Directory.systemTemp.createTempSync('light-cardio');
    history = _MemoryHistory();
    heart = FakeHeartRateRepository();
  });

  tearDown(() async {
    if (cues.existsSync()) {
      cues.deleteSync(recursive: true);
    }
    await heart.close();
  });

  testWidgets('light cardio explains the session, then times it', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(cues, history, heart));
    await tester.pump();

    expect(find.text('ĽAHKÉ KARDIO'), findsOneWidget);
    expect(find.textContaining('druhej srdcovej zóne'), findsOneWidget);
    expect(find.text('ŠTART'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.byType(SessionHeartCard), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('00:00')).dy,
      lessThan(tester.getTopLeft(find.byType(SessionHeartCard)).dy),
    );
  });

  testWidgets('stopping light cardio saves the training', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(cues, history, heart));
    await tester.pump();

    await tester.tap(find.text('ŠTART'));
    await tester.pump();
    expect(find.text('STOP'), findsOneWidget);

    await tester.tap(find.text('STOP'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Uložiť tento tréning?'), findsOneWidget);
    await tester.tap(find.text('Uložiť'));
    await tester.pump();
    await tester.pump();

    expect(history.items, hasLength(1));
    expect(history.items.single.kind, TrainingKind.lightCardio);
    expect(find.text('KONIEC TRÉNINGU'), findsOneWidget);
    expect(find.text('Z2 LIGHT · EASY'), findsWidgets);
  });
}

Widget _host(
  Directory cues,
  TrainingHistoryRepository history,
  FakeHeartRateRepository heart,
) {
  return ProviderScope(
    overrides: [
      heartRateRepositoryProvider.overrideWithValue(heart),
      trainingHistoryRepositoryProvider.overrideWithValue(history),
      timerCuePreferenceStoreProvider.overrideWithValue(
        TimerCuePreferenceStore(() async => cues),
      ),
      localePreferenceStoreProvider.overrideWithValue(
        LocalePreferenceStore(() async => cues),
      ),
      heartRateZonesProvider.overrideWithValue(
        HeartRateZoneScale.fromProfile(const HeartRateProfile(ageYears: 30)),
      ),
      heartRateMonitorProvider.overrideWith(() => _FixedHeart()),
      athleteProfileProvider.overrideWith(_ReadyProfile.new),
    ],
    child: MaterialApp(
      locale: const Locale('sk'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: const TrainingSessionPage(kind: TrainingKind.lightCardio),
    ),
  );
}

class _FixedHeart extends HeartRateMonitorController {
  @override
  HeartRateMonitorState build() => const HeartRateMonitorReady();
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

final class _MemoryHistory implements TrainingHistoryRepository {
  final List<SavedTraining> items = <SavedTraining>[];

  @override
  Future<List<SavedTraining>> loadAll() async => items;

  @override
  Future<List<SavedTraining>> loadDeleted() async => const <SavedTraining>[];

  @override
  Future<SavedTraining?> load(String id) async {
    for (final SavedTraining item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    items.add(training);
  }

  @override
  Future<void> delete(String id) async {}
}

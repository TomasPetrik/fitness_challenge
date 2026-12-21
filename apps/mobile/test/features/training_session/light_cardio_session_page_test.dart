import 'dart:io';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/locale/locale_preference_store.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cues;
  late _MemoryHistory history;
  late FakeHeartRateRepository heart;
  late ProviderContainer container;
  void Function(FlutterErrorDetails)? priorFlutterError;

  setUp(() {
    priorFlutterError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception is MissingPluginException) {
        return;
      }
      priorFlutterError?.call(details);
    };
    cues = Directory.systemTemp.createTempSync('light-cardio');
    history = _MemoryHistory();
    heart = FakeHeartRateRepository();
    container = ProviderContainer(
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
    );
  });

  tearDown(() async {
    FlutterError.onError = priorFlutterError;
    container.dispose();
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

    await tester.pumpWidget(_sessionView(cues, heart));
    await tester.pump();

    expect(find.textContaining('TEMPO'), findsOneWidget);
    expect(find.text('ŠTART'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.byType(HeartRateChart), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('0:00')).dy,
      lessThan(tester.getTopLeft(find.byType(HeartRateChart)).dy),
    );
  });

  testWidgets('stopping light cardio saves the training', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(container));
    await tester.pump();
    await tester.pump();

    container.read(advancedTimerProvider.notifier).start(immediate: true);
    container.read(trainingSessionProvider.notifier).start();
    await tester.pump();
    expect(find.text('PAUZA'), findsOneWidget);

    await tester.tap(find.text('STOP'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Uložiť tento tréning?'), findsOneWidget);
    await tester.tap(find.text('Uložiť'));
    await tester.pumpAndSettle();

    expect(history.items, hasLength(1));
    expect(history.items.single.kind, TrainingKind.lightCardio);
    expect(find.textContaining('Z2 LIGHT'), findsWidgets);
  });
}

Widget _sessionView(Directory cues, FakeHeartRateRepository heart) {
  return ProviderScope(
    overrides: [
      heartRateRepositoryProvider.overrideWithValue(heart),
      heartRateZonesProvider.overrideWithValue(
        HeartRateZoneScale.fromProfile(const HeartRateProfile(ageYears: 30)),
      ),
      heartRateMonitorProvider.overrideWith(() => _FixedHeart()),
    ],
    child: MaterialApp(
      locale: const Locale('sk'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: EmomSessionView(
            kind: TrainingKind.lightCardio,
            timer: const AdvancedTimer(mode: AdvancedTimerMode.stopwatch),
            heart: const HeartRateMonitorReady(),
            onStartOrPause: () {},
            onReset: () {},
            chartFrom: DateTime(2026, 1, 1),
          ),
        ),
      ),
    ),
  );
}

Widget _app(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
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
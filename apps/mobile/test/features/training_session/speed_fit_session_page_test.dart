import 'dart:io';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_recovery.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../history/memory_local_history.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cues;
  late Directory intro;

  setUp(() {
    cues = Directory.systemTemp.createTempSync('speed-fit-cues');
    intro = Directory.systemTemp.createTempSync('speed-fit-intro');
    File('${intro.path}/speed_fit_intro_seen.txt').writeAsStringSync('1');
  });

  tearDown(() {
    if (cues.existsSync()) {
      cues.deleteSync(recursive: true);
    }
    if (intro.existsSync()) {
      intro.deleteSync(recursive: true);
    }
  });

  testWidgets('Speed Fit shows the heart readout beside the start circle', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(const HeartRateMonitorReady(), cues, intro));
    await tester.pump();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
    expect(find.textContaining('LIVE TELEMETRIA'), findsNothing);
    expect(find.text('PRIPOJ HRUDNÝ PÁS'), findsOneWidget);
    _expectChipUnderTheBar(tester);

    final heart = tester.getCenter(find.byIcon(Icons.favorite));
    final start = tester.getCenter(find.text('ŠTART'));
    expect(heart.dx, lessThan(start.dx));
  });

  testWidgets('a live strap is named under the Speed Fit app bar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final beat = HeartRateMeasurement(
      bpm: 168,
      timestamp: DateTime.now().add(const Duration(seconds: 5)),
    );
    await tester.pumpWidget(
      _host(
        HeartRateMonitorLive(
          device: const HeartRateDevice(
            id: 'polar-h10',
            name: 'Polar H10',
            connectionStatus: HeartRateConnectionStatus.connected,
          ),
          session: HeartRateSession(
            chartSamples: <HeartRateMeasurement>[beat],
            sampleCount: 1,
            bpmSum: 168,
            latest: beat,
            minBpm: 168,
            maxBpm: 168,
          ),
          connectedAt: DateTime.now(),
        ),
        cues,
        intro,
      ),
    );
    await tester.pump();

    expect(find.text('168'), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.text('POLAR H10 · LIVE TELEMETRIA'), findsOneWidget);
    _expectChipUnderTheBar(tester);
    expect(
      tester.getBottomLeft(find.byType(SessionTelemetryChip)).dy,
      lessThan(tester.getTopLeft(find.byType(SessionHeartCard)).dy),
    );
  });

  testWidgets('after a stopped attempt the recovery minute counts down', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var skipped = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          home: SpeedFitRecovery(
            title: 'SpeedFIT',
            time: const Duration(seconds: 62, milliseconds: 400),
            endsAt: DateTime.now().add(const Duration(seconds: 60)),
            heart: const HeartRateMonitorReady(),
            zones: HeartRateZoneScale.fromProfile(
              const HeartRateProfile(ageYears: 30),
            ),
            chartFrom: DateTime.now(),
            onBack: () {},
            onSkip: () => skipped = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('01:02.4'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^(1:00|0:59|60|59)$')), findsOneWidget);
    await tester.tap(find.text('Skip'));
    expect(skipped, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

void _expectChipUnderTheBar(WidgetTester tester) {
  final gap =
      tester.getTopLeft(find.byType(SessionTelemetryChip)).dy -
      tester.getBottomLeft(find.byType(AppBar)).dy;
  expect(gap, 8);
}

Widget _host(HeartRateMonitorState heart, Directory cues, Directory intro) {
  return ProviderScope(
    overrides: [
      speedFitIntroStoreProvider.overrideWithValue(
        SpeedFitIntroStore(() async => intro),
      ),
      speedFitPlanStoreProvider.overrideWithValue(SpeedFitPlanStore.memory()),
      timerCuePreferenceStoreProvider.overrideWithValue(
        TimerCuePreferenceStore(() async => cues),
      ),
      heartRateZonesProvider.overrideWithValue(
        HeartRateZoneScale.fromProfile(const HeartRateProfile(ageYears: 30)),
      ),
      heartRateMonitorProvider.overrideWith(() => _FixedHeart(heart)),
      localTrainingHistoryRepositoryProvider.overrideWithValue(
        MemoryLocalTrainingHistoryRepository(),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('sk'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: const TrainingSessionPage(kind: TrainingKind.speedFit),
    ),
  );
}

class _FixedHeart extends HeartRateMonitorController {
  _FixedHeart(this.value);

  final HeartRateMonitorState value;

  @override
  HeartRateMonitorState build() => value;
}

import 'package:fitness_challenge/app/app.dart';
import 'package:fitness_challenge/features/backend/app_startup.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/heart_rate_monitor/fake_heart_rate_repository.dart';
import 'features/history/memory_local_history.dart';

void main() {
  testWidgets('shows each feature on the dashboard', (
    WidgetTester tester,
  ) async {
    final repository = FakeHeartRateRepository();
    addTearDown(repository.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          heartRateRepositoryProvider.overrideWithValue(repository),
          savedStrapsStoreProvider.overrideWithValue(MemorySavedStrapsStore()),
          installationIdProvider.overrideWith(
            (Ref ref) async => 'installation',
          ),
          appVersionProvider.overrideWith((Ref ref) async => '1.0.0 (1)'),
          appBootstrapProvider.overrideWith((Ref ref) => () async {}),
          entryStoreProvider.overrideWithValue(_GuestEntryStore()),
          entryRecordProvider.overrideWith(_GuestEntry.new),
          athleteProfileProvider.overrideWith(_ReadyAthleteProfile.new),
          localTrainingHistoryRepositoryProvider.overrideWithValue(
            MemoryLocalTrainingHistoryRepository(),
          ),
        ],
        child: const FitnessChallengeApp(),
      ),
    );
    repository.adapter.add(HeartRateAdapterStatus.on);
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pump();

    expect(find.text('PETRIK FITNESS'), findsOneWidget);
    expect(find.text('FITNESS CHALLENGE GOLD'), findsOneWidget);
    expect(find.text('FITNESS CHALLENGE SILVER'), findsOneWidget);
    expect(find.text('FITNESS CHALLENGE BRONZE'), findsOneWidget);
    expect(find.text('EMOM'), findsOneWidget);
    expect(find.text('ENDURANCE'), findsOneWidget);
    expect(find.text('11-22 MIN'), findsNWidgets(3));
    expect(find.text('30-60 MIN'), findsOneWidget);
    expect(find.text('90 MIN'), findsOneWidget);
    expect(find.text('1 MIN'), findsOneWidget);
    expect(find.text('15-60 MIN'), findsOneWidget);
    expect(find.text('SPEED FIT'), findsOneWidget);
    expect(find.text('CARDIO'), findsOneWidget);
    expect(find.text('CARDIO INTERVALS'), findsNothing);
    expect(find.text('LIGHT CARDIO'), findsNothing);
    expect(find.text('Open'), findsNothing);
    expect(find.text('START TRAINING'), findsNothing);
    expect(find.text('TRAINING'), findsNWidgets(2));
    expect(find.text('HISTORY'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);

    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('PREFERENCES'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PREFERENCES'), findsOneWidget);
    expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);
    expect(find.text('CHANGE'), findsOneWidget);
    expect(find.text('United Kingdom'), findsOneWidget);
    expect(find.text('Phone language'), findsOneWidget);
    await tester.tap(find.text('CHANGE'));
    await tester.pumpAndSettle();
    expect(find.text('Slovensko'), findsOneWidget);
    expect(find.text('Россия'), findsOneWidget);
    expect(find.text('السعودية'), findsOneWidget);
    expect(find.text('Slovenčina'), findsNothing);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.text('Sound'), findsOneWidget);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    final settings = tester.element(find.text('PREFERENCES'));
    expect(Theme.of(settings).brightness, Brightness.light);
    expect(Theme.of(settings).scaffoldBackgroundColor, const Color(0xFFF8FAFC));
    expect(find.textContaining('Start countdown'), findsOneWidget);
    await tester.drag(find.text('Sound'), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Environment'), findsOneWidget);
    expect(find.text('dev'), findsOneWidget);
    expect(find.text('API'), findsOneWidget);
    expect(find.text('Device ID'), findsOneWidget);
    expect(find.text('installation'), findsOneWidget);
    expect(find.text('App version'), findsOneWidget);
    expect(find.text('1.0.0 (1)'), findsOneWidget);
  });
}

class _GuestEntryStore extends EntryStore {
  _GuestEntryStore() : super(() async => throw StateError('unused'));

  @override
  Future<EntryRecord> load() async => const EntryRecord(guest: true);
}

class _GuestEntry extends EntryRecordController {
  @override
  Future<EntryRecord> build() async => const EntryRecord(guest: true);
}

class _ReadyAthleteProfile extends AthleteProfileController {
  @override
  AthleteProfileState build() {
    return const AthleteProfileReady(
      AthleteProfile(
        ageYears: 30,
        sex: Sex.male,
        standards: <TrainingStandard>[
          TrainingStandard.bronze,
          TrainingStandard.silver,
          TrainingStandard.gold,
        ],
        weightKg: 80,
      ),
    );
  }
}

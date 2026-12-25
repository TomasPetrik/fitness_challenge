import 'dart:async';

import 'package:fitness_challenge/app/app.dart';
import 'package:fitness_challenge/app/app_audio.dart';
import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/core/storage/reinstall_session_reset.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/api_athlete_profile_sync.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppOrientation.lockPortrait();
  await allowMixedAppAudio();
  await resetUserSessionAfterReinstall();
  runApp(
    ProviderScope(
      overrides: [
        athleteProfileSyncProvider.overrideWith(
          (Ref ref) => ApiAthleteProfileSync(ref.watch(fitnessApiProvider)),
        ),
        appSettingsPublisherProvider.overrideWith((Ref ref) {
          return (AppSettings settings) {
            unawaited(_uploadSettingsIfAllowed(ref, settings));
          };
        }),
      ],
      child: const FitnessChallengeApp(),
    ),
  );
}

Future<void> _uploadSettingsIfAllowed(Ref ref, AppSettings settings) async {
  final EntryRecord record = await ref.read(entryStoreProvider).load();
  final String? email = ref
      .read(accountControllerProvider)
      .asData
      ?.value
      ?.email;
  if (record.blocksTrainingUpload(email)) {
    return;
  }
  try {
    await ref.read(fitnessApiProvider).uploadSettings(settings);
  } on Object {
    // The phone keeps the choice and uploads it on the next start.
  }
}

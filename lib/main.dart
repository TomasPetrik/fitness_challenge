import 'dart:async';

import 'package:fitness_challenge/app/app.dart';
import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/api_athlete_profile_sync.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppOrientation.lockPortrait();
  runApp(
    ProviderScope(
      overrides: [
        athleteProfileSyncProvider.overrideWith(
          (Ref ref) => ApiAthleteProfileSync(ref.watch(fitnessApiProvider)),
        ),
        appSettingsPublisherProvider.overrideWith((Ref ref) {
          final FitnessApi api = ref.watch(fitnessApiProvider);
          return (AppSettings settings) {
            unawaited(_uploadSettings(api, settings));
          };
        }),
      ],
      child: const FitnessChallengeApp(),
    ),
  );
}

Future<void> _uploadSettings(FitnessApi api, AppSettings settings) async {
  try {
    await api.uploadSettings(settings);
  } on Object {
    // The phone keeps the choice and uploads it on the next start.
  }
}

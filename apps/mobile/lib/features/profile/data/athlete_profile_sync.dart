import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Moves the onboarding profile to and from the server.
///
/// The default does nothing, so widget tests stay on disk. The running app
/// overrides this with the API.
abstract interface class AthleteProfileSync {
  /// The profile stored for this device, or null when the server has none.
  ///
  /// Throws when the server cannot be read. That is not the same as an empty
  /// profile: a failed read must not open a new onboarding form.
  Future<AthleteProfile?> download();

  Future<void> upload(
    AthleteProfile profile, {
    bool replaceUser = false,
    bool reportFailure = false,
  });
}

final class OfflineAthleteProfileSync implements AthleteProfileSync {
  const OfflineAthleteProfileSync();

  @override
  Future<AthleteProfile?> download() async => null;

  @override
  Future<void> upload(
    AthleteProfile profile, {
    bool replaceUser = false,
    bool reportFailure = false,
  }) async {}
}

final athleteProfileSyncProvider = Provider<AthleteProfileSync>((Ref ref) {
  return const OfflineAthleteProfileSync();
});

import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_sync.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';

final class ApiAthleteProfileSync implements AthleteProfileSync {
  const ApiAthleteProfileSync(this._api);

  final FitnessApi _api;

  @override
  Future<AthleteProfile?> download() => _api.downloadProfile();

  @override
  Future<void> upload(AthleteProfile profile) async {
    try {
      await _api.uploadProfile(profile);
    } on Object {
      // The phone keeps the profile and tries again on the next launch.
    }
  }
}

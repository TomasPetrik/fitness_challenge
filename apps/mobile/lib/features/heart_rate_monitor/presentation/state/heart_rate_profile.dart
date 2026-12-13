import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final heartRateProfileProvider =
    NotifierProvider<HeartRateProfileController, HeartRateProfile>(
      HeartRateProfileController.new,
    );

final heartRateZonesProvider = Provider<HeartRateZoneScale>((Ref ref) {
  return HeartRateZoneScale.fromProfile(ref.watch(heartRateProfileProvider));
});

class HeartRateProfileController extends Notifier<HeartRateProfile> {
  @override
  HeartRateProfile build() {
    ref.listen(athleteProfileProvider, (
      AthleteProfileState? previous,
      AthleteProfileState next,
    ) {
      if (next is AthleteProfileReady) {
        state = next.profile.heartRate;
      }
    });
    final AthleteProfileState athlete = ref.read(athleteProfileProvider);
    if (athlete is AthleteProfileReady) {
      return athlete.profile.heartRate;
    }
    return const HeartRateProfile(ageYears: 30);
  }

  void setAge(int ageYears) {
    _publish(
      HeartRateProfile(
        ageYears: clampHeartRateAge(ageYears),
        sex: state.sex,
        restingBpm: state.restingBpm,
      ),
    );
  }

  void setRestingBpm(int? restingBpm) {
    _publish(
      HeartRateProfile(
        ageYears: state.ageYears,
        sex: state.sex,
        restingBpm: restingBpm,
      ),
    );
  }

  void _publish(HeartRateProfile next) {
    state = next;
    unawaited(ref.read(athleteProfileProvider.notifier).applyHeartRate(next));
  }
}

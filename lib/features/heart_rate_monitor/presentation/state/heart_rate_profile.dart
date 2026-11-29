import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final heartRateProfileProvider =
    NotifierProvider<HeartRateProfileController, HeartRateProfile>(
      HeartRateProfileController.new,
    );

final heartRateZonesProvider = Provider<HeartRateZoneScale>((Ref ref) {
  return HeartRateZoneScale.fromProfile(ref.watch(heartRateProfileProvider));
});

class HeartRateProfileController extends Notifier<HeartRateProfile> {
  static const int minimumAge = 15;
  static const int maximumAge = 90;

  @override
  HeartRateProfile build() {
    return const HeartRateProfile(ageYears: 30);
  }

  void setAge(int ageYears) {
    final clamped = ageYears.clamp(minimumAge, maximumAge);
    state = HeartRateProfile(ageYears: clamped, restingBpm: state.restingBpm);
  }

  void setRestingBpm(int? restingBpm) {
    state = HeartRateProfile(ageYears: state.ageYears, restingBpm: restingBpm);
  }
}

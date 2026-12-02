import 'dart:async';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/access/data/access_mode_store.dart';
import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:fitness_challenge/features/access/presentation/access_preview_controller.dart';
import 'package:fitness_challenge/features/app_update/data/update_policy_store.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

final updatePolicyStoreProvider = Provider<UpdatePolicyStore>((Ref ref) {
  return UpdatePolicyStore(getApplicationDocumentsDirectory);
});

final accessModeStoreProvider = Provider<AccessModeStore>((Ref ref) {
  return AccessModeStore(getApplicationDocumentsDirectory);
});

final fitnessApiProvider = Provider<FitnessApi>((Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return FitnessApi(
    baseUrl: AppConfig.current.apiBaseUrl,
    client: client,
    secureStore: SecureStore(),
    installation: DeviceInstallation(),
    deviceInfo: DeviceInfoSource(),
    packageInfo: PackageInfo.fromPlatform,
    onUpdateRequired: (UpdatePolicy policy) {
      ref.read(appUpdateControllerProvider.notifier).apply(policy);
      unawaited(ref.read(updatePolicyStoreProvider).write(policy));
    },
  );
});

final routerRefreshProvider = Provider<RouterRefresh>((Ref ref) {
  final refresh = RouterRefresh();
  ref.onDispose(refresh.dispose);
  ref.listen(accessPreviewProvider, (AccessMode? previous, AccessMode next) {
    if (previous != next) {
      refresh.ping();
    }
  });
  ref.listen(appUpdateControllerProvider, (
    AppUpdateState? previous,
    AppUpdateState next,
  ) {
    refresh.ping();
  });
  ref.listen(athleteProfileProvider, (
    AthleteProfileState? previous,
    AthleteProfileState next,
  ) {
    // Saving an existing profile stays on this side of the gate. Refreshing
    // the router there rebuilds the open profile page instead of leaving it.
    if (previous == null || _needsProfile(previous) != _needsProfile(next)) {
      refresh.ping();
    }
  });
  return refresh;
});

class RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

bool _needsProfile(AthleteProfileState state) {
  return state is AthleteProfileLoading || state is AthleteProfileNeeded;
}

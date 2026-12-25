import 'dart:async';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_dio.dart';
import 'package:fitness_challenge/core/network/fitness_rest_client.dart';
import 'package:fitness_challenge/core/network/user_dio.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/access/data/access_mode_store.dart';
import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:fitness_challenge/features/access/presentation/access_preview_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/app_update/data/update_policy_store.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

final updatePolicyStoreProvider = Provider<UpdatePolicyStore>((Ref ref) {
  return UpdatePolicyStore(getApplicationDocumentsDirectory);
});

final accessModeStoreProvider = Provider<AccessModeStore>((Ref ref) {
  return AccessModeStore(getApplicationDocumentsDirectory);
});

final fitnessApiProvider = Provider<FitnessApi>((Ref ref) {
  final SecureStore store = ref.watch(secureStoreProvider);
  final dio = createApiDio(
    baseUrl: AppConfig.current.apiBaseUrl,
    secureStore: store,
    packageInfo: PackageInfo.fromPlatform,
    onUpdateRequired: (UpdatePolicy policy) {
      ref.read(appUpdateControllerProvider.notifier).apply(policy);
      unawaited(ref.read(updatePolicyStoreProvider).write(policy));
    },
  );
  final SessionSignals signals = ref.watch(sessionSignalsProvider);
  final userDio = createUserDio(
    baseUrl: AppConfig.current.apiBaseUrl,
    secureStore: store,
    onSessionEnded: () => signals.onEnded?.call(),
  );
  userDio.interceptors.insert(
    0,
    AppHeadersInterceptor(PackageInfo.fromPlatform),
  );
  ref.onDispose(dio.close);
  ref.onDispose(userDio.close);
  return FitnessApi(
    client: FitnessRestClient(dio),
    userClient: FitnessRestClient(userDio),
    secureStore: store,
    installation: DeviceInstallation(),
    deviceInfo: DeviceInfoSource(),
    packageInfo: PackageInfo.fromPlatform,
  );
});

final routerRefreshProvider = Provider<RouterRefresh>((Ref ref) {
  final refresh = RouterRefresh();
  ref.onDispose(refresh.dispose);
  ref.listen(accessPreviewProvider, (AccessForce? previous, AccessForce next) {
    if (previous != next) {
      refresh.ping();
    }
  });
  ref.listen(featurePolicyProvider, (
    FeaturePolicy? previous,
    FeaturePolicy next,
  ) {
    if (previous?.premium != next.premium) {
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

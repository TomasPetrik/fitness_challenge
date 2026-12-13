import 'dart:io';
import 'dart:ui';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_dio.dart';
import 'package:fitness_challenge/core/network/auth_rest_client.dart';
import 'package:fitness_challenge/core/network/user_dio.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/access/presentation/access_preview_controller.dart';
import 'package:fitness_challenge/features/account/data/account_api.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

final secureStoreProvider = Provider<SecureStore>((Ref ref) {
  return SecureStore();
});

final class SessionSignals {
  void Function()? onEnded;
}

final sessionSignalsProvider = Provider<SessionSignals>((Ref ref) {
  return SessionSignals();
});

final accountApiProvider = Provider<AccountApi>((Ref ref) {
  final SecureStore store = ref.watch(secureStoreProvider);
  final SessionSignals signals = ref.watch(sessionSignalsProvider);
  final dio = createUserDio(
    baseUrl: AppConfig.current.apiBaseUrl,
    secureStore: store,
    onSessionEnded: () => signals.onEnded?.call(),
  );
  dio.interceptors.insert(0, AppHeadersInterceptor(PackageInfo.fromPlatform));
  ref.onDispose(dio.close);
  return AccountApi(
    dio: dio,
    client: AuthRestClient(dio),
    store: store,
    installation: DeviceInstallation(),
    deviceInfo: DeviceInfoSource(),
  );
});

final offerPaywallProvider = NotifierProvider<OfferPaywall, bool>(
  OfferPaywall.new,
);

class OfferPaywall extends Notifier<bool> {
  @override
  bool build() => false;

  void offer() => state = true;

  void clear() => state = false;
}

final featurePolicyProvider = Provider<FeaturePolicy>((Ref ref) {
  final AccountSession? session = ref
      .watch(accountControllerProvider)
      .asData
      ?.value;
  return FeaturePolicy.resolve(
    session: session,
    force: ref.watch(accessPreviewProvider),
  );
});

final accountControllerProvider =
    AsyncNotifierProvider<AccountController, AccountSession?>(
      AccountController.new,
    );

class AccountController extends AsyncNotifier<AccountSession?> {
  @override
  Future<AccountSession?> build() async {
    final SessionSignals signals = ref.read(sessionSignalsProvider);
    signals.onEnded = () {
      state = const AsyncData<AccountSession?>(null);
    };
    final String? refresh = await ref
        .read(secureStoreProvider)
        .readRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return null;
    }
    try {
      return await ref.read(accountApiProvider).current();
    } on Object {
      return null;
    }
  }

  Future<void> register(String email, String password) {
    return ref.read(accountApiProvider).register(email, password);
  }

  Future<void> signIn(String email, String password) async {
    await ref.read(accountApiProvider).login(email, password);
    state = AsyncData<AccountSession?>(
      await ref.read(accountApiProvider).current(),
    );
  }

  Future<void> forgotPassword(String email) {
    return ref.read(accountApiProvider).forgotPassword(email);
  }

  Future<void> resetPassword(String token, String password) {
    return ref.read(accountApiProvider).resetPassword(token, password);
  }

  Future<void> requestCode(String email, String purpose) {
    return ref.read(accountApiProvider).requestCode(email, purpose);
  }

  Future<void> verifyCode(String email, String code, String purpose) async {
    if (purpose == 'purchase_link') {
      final AccountSession? session = state.asData?.value;
      final String entered = email.trim().toLowerCase();
      final String? current = session?.email.trim().toLowerCase();
      if (current != null && current.isNotEmpty && current != entered) {
        await signOut();
      }
    }
    await ref.read(accountApiProvider).verifyCode(email, code, purpose);
    state = AsyncData<AccountSession?>(
      await ref.read(accountApiProvider).current(),
    );
  }

  Future<void> signOut() async {
    await ref.read(accountApiProvider).logout();
    state = const AsyncData<AccountSession?>(null);
  }

  Future<void> signOutEverywhere() async {
    await ref.read(accountApiProvider).logoutEverywhere();
    state = const AsyncData<AccountSession?>(null);
  }

  Future<void> deleteAccount() async {
    await ref.read(accountApiProvider).deleteAccount();
    state = const AsyncData<AccountSession?>(null);
  }

  Future<List<AccountDeviceSession>> sessions() {
    return ref.read(accountApiProvider).sessions();
  }

  Future<void> revokeSession(String id, {required bool current}) async {
    await ref.read(accountApiProvider).revokeSession(id);
    if (current) {
      await ref.read(secureStoreProvider).clearUserSession();
      state = const AsyncData<AccountSession?>(null);
    }
  }

  Future<TrainingPlanDocument> programPlan(String productId) {
    return ref.read(accountApiProvider).programPlan(productId);
  }

  Future<File> programPdf(String productId) {
    return ref.read(accountApiProvider).programPdf(productId);
  }

  Future<void> shareProgramFile(
    File file, {
    required String name,
    Rect? sharePositionOrigin,
  }) {
    return ref
        .read(accountApiProvider)
        .shareProgramFile(
          file,
          name: name,
          sharePositionOrigin: sharePositionOrigin,
        );
  }

  Future<void> refresh() async {
    final String? refreshToken = await ref
        .read(secureStoreProvider)
        .readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      state = const AsyncData<AccountSession?>(null);
      return;
    }
    try {
      state = AsyncData<AccountSession?>(
        await ref.read(accountApiProvider).current(),
      );
    } on Object {
      // A network miss keeps the session already on the phone.
    }
  }
}

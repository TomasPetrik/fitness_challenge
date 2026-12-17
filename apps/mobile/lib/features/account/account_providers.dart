import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_dio.dart';
import 'package:fitness_challenge/core/network/auth_rest_client.dart';
import 'package:fitness_challenge/core/network/user_dio.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/access/presentation/access_preview_controller.dart';
import 'package:fitness_challenge/features/account/data/account_api.dart';
import 'package:fitness_challenge/features/account/data/account_session_store.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

final secureStoreProvider = Provider<SecureStore>((Ref ref) {
  return SecureStore();
});

final accountSessionStoreProvider = Provider<AccountSessionStore>((Ref ref) {
  return AccountSessionStore(getApplicationDocumentsDirectory);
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
  static const Duration _refreshInterval = Duration(minutes: 5);

  DateTime? _lastRemoteRefresh;

  @override
  FutureOr<AccountSession?> build() async {
    final SessionSignals signals = ref.read(sessionSignalsProvider);
    signals.onEnded = () {
      unawaited(ref.read(accountSessionStoreProvider).clear());
      unawaited(ref.read(trainingPlanStoreProvider).clearAll());
      ref.read(trainingPlanCacheProvider.notifier).clear();
      state = const AsyncData<AccountSession?>(null);
    };
    final String? refresh = await ref
        .read(secureStoreProvider)
        .readRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      await ref.read(accountSessionStoreProvider).clear();
      return null;
    }
    // Bootstrap refresh loads the live session; until then show the disk copy.
    return ref.read(accountSessionStoreProvider).read();
  }

  Future<AccountSession?> _loadSession() async {
    final AccountSessionStore cache = ref.read(accountSessionStoreProvider);
    try {
      final AccountSession? live = await ref.read(accountApiProvider).current();
      if (live != null) {
        await cache.write(live);
        return live;
      }
      await cache.clear();
      return null;
    } on Object {
      return cache.read();
    }
  }

  Future<void> _forgetAccount() async {
    await ref.read(accountSessionStoreProvider).clear();
    await ref.read(trainingPlanStoreProvider).clearAll();
    ref.read(trainingPlanCacheProvider.notifier).clear();
    state = const AsyncData<AccountSession?>(null);
  }

  Future<void> register(String email, String password) {
    return ref.read(accountApiProvider).register(email, password);
  }

  Future<void> signIn(String email, String password) async {
    await ref.read(accountApiProvider).login(email, password);
    state = AsyncData<AccountSession?>(await _loadSession());
    _lastRemoteRefresh = DateTime.now();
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
    state = AsyncData<AccountSession?>(await _loadSession());
    _lastRemoteRefresh = DateTime.now();
  }

  Future<void> signOut() async {
    await ref.read(accountApiProvider).logout();
    await _forgetAccount();
  }

  Future<void> signOutEverywhere() async {
    await ref.read(accountApiProvider).logoutEverywhere();
    await _forgetAccount();
  }

  Future<void> deleteAccount() async {
    await ref.read(accountApiProvider).deleteAccount();
    await _forgetAccount();
  }

  Future<List<AccountDeviceSession>> sessions() {
    return ref.read(accountApiProvider).sessions();
  }

  Future<void> revokeSession(String id, {required bool current}) async {
    await ref.read(accountApiProvider).revokeSession(id);
    if (current) {
      await ref.read(secureStoreProvider).clearUserSession();
      await _forgetAccount();
    }
  }

  Future<TrainingPlanDocument> programPlan(String productId) async {
    final TrainingPlanMemoryCache memory =
        ref.read(trainingPlanCacheProvider.notifier);
    final TrainingPlanDocument? cached = memory.peek(productId);
    if (cached != null) {
      unawaited(_refreshProgramPlan(productId));
      return cached;
    }
    await memory.warmFromDisk(productId);
    final TrainingPlanDocument? disk = memory.peek(productId);
    if (disk != null) {
      unawaited(_refreshProgramPlan(productId));
      return disk;
    }
    return _refreshProgramPlan(productId);
  }

  Future<TrainingPlanDocument> _refreshProgramPlan(String productId) async {
    final ({TrainingPlanDocument document, Object? body}) fetched = await ref
        .read(accountApiProvider)
        .fetchProgramPlan(productId);
    await ref
        .read(trainingPlanStoreProvider)
        .writeRaw(productId, fetched.body);
    ref
        .read(trainingPlanCacheProvider.notifier)
        .remember(productId, fetched.document);
    return fetched.document;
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

  Future<void> refresh({bool force = false}) async {
    if (!force &&
        _lastRemoteRefresh != null &&
        DateTime.now().difference(_lastRemoteRefresh!) < _refreshInterval) {
      return;
    }
    final String? refreshToken = await ref
        .read(secureStoreProvider)
        .readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _forgetAccount();
      return;
    }
    try {
      state = AsyncData<AccountSession?>(await _loadSession());
      _lastRemoteRefresh = DateTime.now();
    } on Object {
      if (!state.hasValue) {
        state = AsyncData<AccountSession?>(
          await ref.read(accountSessionStoreProvider).read(),
        );
      }
    }
  }
}

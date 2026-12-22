import 'dart:async';

import 'package:fitness_challenge/features/access/presentation/access_preview_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/settings_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cold start runs the full bootstrap. Foreground resume uses a lighter path.
enum AppLaunchKind { coldStart, foreground }

const Duration _foregroundCooldown = Duration(minutes: 3);

final appLaunchSyncProvider = Provider<Future<void> Function(AppLaunchKind)>((
  Ref ref,
) {
  return (AppLaunchKind kind) => AppLaunchSync(ref).run(kind);
});

/// Kept for tests that override bootstrap with a no-op.
final appBootstrapProvider = Provider<Future<void> Function()>((Ref ref) {
  return () => ref.read(appLaunchSyncProvider)(AppLaunchKind.coldStart);
});

final class AppLaunchSync {
  AppLaunchSync(this._ref);

  final Ref _ref;
  static Future<void>? _inFlight;
  static DateTime? _lastForegroundBody;

  Future<void> run(AppLaunchKind kind) {
    final Future<void> started = _inFlight ??= _run(kind);
    return started.whenComplete(() {
      if (identical(_inFlight, started)) {
        _inFlight = null;
      }
    });
  }

  Future<void> _run(AppLaunchKind kind) async {
    void unlockEntryGate() {
      _ref.read(athleteProfileProvider.notifier).revealIfLoading();
    }

    final bool cold = kind == AppLaunchKind.coldStart;
    await _applyCachedPolicies();

    try {
      await _ref.read(accountControllerProvider.notifier).refresh(force: cold);
    } on Object {
      // The phone stays a guest when the account cannot be read.
    }
    unlockEntryGate();

    if (!cold) {
      await _refreshRemoteConfig(unlockEntryGate, refreshCatalog: true);
      if (_foregroundThrottled()) {
        return;
      }
      _lastForegroundBody = DateTime.now();
    }

    final AccountSession? session = _ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    EntryRecord record = const EntryRecord();
    try {
      record = await _ref.read(entryStoreProvider).load();
    } on Object {
      record = const EntryRecord();
    }
    final bool blocked = record.blocksTrainingUpload(session?.email);
    final FitnessApi api = _ref.read(fitnessApiProvider);
    final localHistory = _ref.read(localTrainingHistoryRepositoryProvider);
    if (cold && record.guest) {
      try {
        await localHistory.purgeGuestDeletedSamples(DateTime.now().toUtc());
      } on Object {
        // A later start tries the guest cleanup again.
      }
    }
    final Map<String, String> fingerprints = await localHistory
        .syncedFingerprints();
    final bool lightHistoryPull = fingerprints.isNotEmpty || !cold;

    if (session != null && !blocked) {
      try {
        await api.register();
      } on Object {
        // History and settings still try with any token already stored.
      }
      try {
        await syncTrainingHistoryWhenAllowed(
          record: record,
          signedInEmail: session.email,
          api: api,
          local: localHistory,
          preferLightPull: lightHistoryPull,
        );
      } on Object {
        // Registration and history upload retry on the next start.
      }
      try {
        await syncAppSettings(_ref, allowUpload: cold);
      } on Object {
        // Settings upload and download retry on the next start.
      }
      try {
        await _ref.read(trainingPlanSyncProvider).sync(force: cold);
      } on Object {
        // A plan that could not be sent stays on the phone until the next start.
      }
      if (cold) {
        final String? ownedPlanId = ownedProgramIdForTab(session);
        if (ownedPlanId != null) {
          try {
            await _ref
                .read(trainingPlanCacheProvider.notifier)
                .warmFromDisk(ownedPlanId);
          } on Object {
            // The tab still tries when opened.
          }
        }
      }
    }

    if (cold && session != null) {
      try {
        await _ref.read(entryFlowProvider).reconcile();
      } on Object {
        // The phone keeps its copy and the next start tries again.
      }
    }

    if (cold) {
      try {
        await _ref.read(athleteProfileProvider.notifier).syncFromServer();
      } on Object {
        // A profile that could not be read stays until the next start.
      }
    }

    if (cold) {
      await _refreshRemoteConfig(unlockEntryGate, refreshCatalog: true);
    }
  }

  bool _foregroundThrottled() {
    final DateTime? last = _lastForegroundBody;
    if (last == null) {
      return false;
    }
    return DateTime.now().difference(last) < _foregroundCooldown;
  }

  Future<void> _applyCachedPolicies() async {
    final updates = _ref.read(appUpdateControllerProvider.notifier);
    final store = _ref.read(updatePolicyStoreProvider);
    final cached = await store.read();
    if (cached != null && cached.status == UpdateStatus.required) {
      updates.apply(cached);
    }
    final cachedAccess = await _ref.read(accessModeStoreProvider).read();
    if (cachedAccess != null) {
      _ref.read(accessPreviewProvider.notifier).apply(cachedAccess);
    }
  }

  Future<void> _refreshRemoteConfig(
    void Function() unlockEntryGate, {
    required bool refreshCatalog,
  }) async {
    final updates = _ref.read(appUpdateControllerProvider.notifier);
    final store = _ref.read(updatePolicyStoreProvider);
    final FitnessApi api = _ref.read(fitnessApiProvider);
    try {
      final RemoteAppConfig remote = await api.fetchRemoteConfig();
      await store.write(remote.update);
      updates.apply(remote.update);
      await _ref.read(accessModeStoreProvider).write(remote.access);
      _ref.read(accessPreviewProvider.notifier).apply(remote.access);
      if (refreshCatalog) {
        unawaited(
          _ref
              .read(catalogProductsProvider.notifier)
              .refreshOnColdStartIfNeeded(
                configCatalogEpoch: remote.catalogEpoch,
              ),
        );
      }
    } on Object {
      // A cached required update stays in place.
    } finally {
      unlockEntryGate();
    }
  }
}

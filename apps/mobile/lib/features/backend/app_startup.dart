import 'dart:async';

import 'package:fitness_challenge/features/access/presentation/access_preview_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/settings_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appBootstrapProvider = Provider<Future<void> Function()>((Ref ref) {
  return () async {
    void unlockEntryGate() {
      ref.read(athleteProfileProvider.notifier).revealIfLoading();
    }

    final updates = ref.read(appUpdateControllerProvider.notifier);
    final store = ref.read(updatePolicyStoreProvider);
    final cached = await store.read();
    if (cached != null && cached.status == UpdateStatus.required) {
      updates.apply(cached);
    }
    final cachedAccess = await ref.read(accessModeStoreProvider).read();
    if (cachedAccess != null) {
      ref.read(accessPreviewProvider.notifier).apply(cachedAccess);
    }
    final api = ref.read(fitnessApiProvider);
    try {
      await ref.read(accountControllerProvider.notifier).refresh();
    } on Object {
      // The phone stays a guest when the account cannot be read.
    }
    unlockEntryGate();
    final AccountSession? session = ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    EntryRecord record = const EntryRecord();
    try {
      record = await ref.read(entryStoreProvider).load();
    } on Object {
      record = const EntryRecord();
    }
    final bool blocked = record.blocksTrainingUpload(session?.email);
    if (session != null && !blocked) {
      try {
        await syncTrainingHistoryWhenAllowed(
          record: record,
          signedInEmail: session.email,
          api: api,
          local: ref.read(localTrainingHistoryRepositoryProvider),
        );
      } on Object {
        // Registration and history upload retry on the next start.
      }
    }
    if (session != null && !blocked) {
      try {
        await syncAppSettings(ref);
      } on Object {
        // Settings upload and download retry on the next start.
      }
      try {
        await ref.read(trainingPlanSyncProvider).sync();
      } on Object {
        // A plan that could not be sent stays on the phone until the next start.
      }
      final String? ownedPlanId = ownedProgramIdForTab(session);
      if (ownedPlanId != null) {
        try {
          await ref
              .read(trainingPlanCacheProvider.notifier)
              .warmFromDisk(ownedPlanId);
          unawaited(
            ref
                .read(accountControllerProvider.notifier)
                .programPlan(ownedPlanId),
          );
        } on Object {
          // The tab still tries when opened.
        }
      }
    }
    if (session != null) {
      try {
        await ref.read(entryFlowProvider).reconcile();
      } on Object {
        // The phone keeps its copy and the next start tries again.
      }
      final EntryRecord after = ref.read(entryRecordProvider).asData?.value ?? record;
      if (!after.blocksTrainingUpload(session.email)) {
        try {
          await syncTrainingHistoryWhenAllowed(
            record: after,
            signedInEmail: session.email,
            api: api,
            local: ref.read(localTrainingHistoryRepositoryProvider),
          );
        } on Object {
          // A history that could not be sent stays until the next start.
        }
      }
    }
    try {
      await ref.read(athleteProfileProvider.notifier).syncFromServer();
    } on Object {
      // A profile that could not be read stays until the next start.
    }
    try {
      final remote = await api.fetchRemoteConfig();
      await store.write(remote.update);
      updates.apply(remote.update);
      await ref.read(accessModeStoreProvider).write(remote.access);
      ref.read(accessPreviewProvider.notifier).apply(remote.access);
    } on Object {
      // A cached required update stays in place.
    } finally {
      unlockEntryGate();
    }
    prefetchCatalogProducts(ref.read(catalogProductsProvider.future));
  };
});

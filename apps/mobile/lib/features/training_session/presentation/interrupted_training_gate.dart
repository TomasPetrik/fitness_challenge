import 'dart:async';

import 'package:fitness_challenge/app/router/app_router.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/history/domain/interrupted_training.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interrupted_training_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Saves a training that was still active after a restart and says so.
class InterruptedTrainingGate extends ConsumerStatefulWidget {
  const InterruptedTrainingGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<InterruptedTrainingGate> createState() =>
      _InterruptedTrainingGateState();
}

class _InterruptedTrainingGateState
    extends ConsumerState<InterruptedTrainingGate> {
  var _checked = false;
  var _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_offerRecovery());
    });
  }

  Future<void> _offerRecovery() async {
    if (_checked || _running || !mounted) {
      return;
    }
    if (!_readyForRecovery(ref.read(entryDestinationProvider))) {
      return;
    }
    _running = true;
    try {
      if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
        _checked = true;
        return;
      }
      final SavedTraining? active;
      try {
        active = await ref
            .read(localTrainingHistoryRepositoryProvider)
            .loadActive();
      } on Object {
        _retryLater();
        return;
      }
      if (!mounted) {
        return;
      }
      if (active == null) {
        _checked = true;
        return;
      }
      final BuildContext? navContext = rootNavigatorKey.currentContext;
      if (navContext == null || !navContext.mounted) {
        _retryLater();
        return;
      }
      try {
        await ref
            .read(trainingHistoryRepositoryProvider)
            .save(completeInterruptedTraining(active));
      } on Object {
        // The next start saves the unfinished training again.
        _retryLater();
        return;
      }
      if (!mounted) {
        return;
      }
      _checked = true;
      ref.invalidate(trainingHistoryProvider);
      ref.invalidate(trainingHistorySummariesProvider);
      ref.invalidate(trainingHistoryCardExtrasProvider);
      final BuildContext? sheetContext = rootNavigatorKey.currentContext;
      if (sheetContext == null || !sheetContext.mounted) {
        return;
      }
      await showInterruptedTrainingSheet(
        sheetContext,
        training: completeInterruptedTraining(active),
      );
    } finally {
      _running = false;
    }
  }

  void _retryLater() {
    if (!mounted || _checked) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_offerRecovery());
    });
  }

  bool _readyForRecovery(EntryDestination entry) {
    return entry == EntryDestination.home ||
        entry == EntryDestination.onboarding;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(entryDestinationProvider, (
      EntryDestination? previous,
      EntryDestination next,
    ) {
      if (_readyForRecovery(next)) {
        unawaited(_offerRecovery());
      }
    });
    return widget.child;
  }
}

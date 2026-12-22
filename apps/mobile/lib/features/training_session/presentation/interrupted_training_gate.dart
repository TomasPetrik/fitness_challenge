import 'dart:async';

import 'package:fitness_challenge/app/router/app_router.dart';
import 'package:fitness_challenge/features/history/domain/interrupted_training.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interrupted_training_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Offers to save or drop a training that was still active after a restart.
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_offerRecovery());
    });
  }

  Future<void> _offerRecovery() async {
    if (_checked || !mounted) {
      return;
    }
    _checked = true;
    if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
      return;
    }
    final SavedTraining? active;
    try {
      active = await ref
          .read(localTrainingHistoryRepositoryProvider)
          .loadActive();
    } on Object {
      return;
    }
    if (active == null || !mounted) {
      return;
    }
    final BuildContext? navContext = rootNavigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) {
      _checked = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_offerRecovery());
      });
      return;
    }
    final bool save = await showInterruptedTrainingDialog(navContext);
    if (!mounted) {
      return;
    }
    try {
      if (save) {
        await ref
            .read(trainingHistoryRepositoryProvider)
            .save(completeInterruptedTraining(active));
      } else {
        await ref.read(localTrainingHistoryRepositoryProvider).discardActive();
      }
    } on Object {
      // The next start offers the unfinished training again.
    }
    ref.invalidate(trainingHistoryProvider);
    ref.invalidate(trainingHistorySummariesProvider);
    ref.invalidate(trainingHistoryCardExtrasProvider);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

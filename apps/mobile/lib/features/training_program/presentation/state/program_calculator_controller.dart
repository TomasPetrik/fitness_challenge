import 'dart:async';

import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final programInputsProvider =
    AsyncNotifierProvider<ProgramInputsController, ProgramInputs>(
      ProgramInputsController.new,
    );

/// Day a plan set now would begin.
final programStartProvider = Provider.autoDispose<DateTime>((Ref ref) {
  final DateTime now = ref.watch(programClockProvider)();
  final ProgramInputs inputs =
      ref.watch(programInputsProvider).value ?? const ProgramInputs();
  return inputs.startFrom(now);
});

/// Tables for the current inputs. Null until the saved inputs are read.
final programScheduleProvider = Provider.autoDispose<ProgramSchedule?>((
  Ref ref,
) {
  final ProgramInputs? inputs = ref.watch(programInputsProvider).value;
  return inputs == null
      ? null
      : calculateProgram(inputs, start: ref.watch(programStartProvider));
});

class ProgramInputsController extends AsyncNotifier<ProgramInputs> {
  /// The form holds saved or edited values, so the profile no longer fills it.
  var _isOwned = false;

  @override
  Future<ProgramInputs> build() async {
    _isOwned = false;
    ref.listen(athleteProfileProvider, (_, AthleteProfileState next) {
      if (!_isOwned && state.hasValue && next is AthleteProfileReady) {
        state = AsyncData<ProgramInputs>(
          ProgramInputs.fromProfile(next.profile),
        );
      }
    });
    // The account can bring other values after a sign-in.
    final ProgramInputs? stored = await ref.watch(
      storedProgramInputsProvider.future,
    );
    if (stored != null) {
      _isOwned = true;
      return stored;
    }
    return switch (ref.read(athleteProfileProvider)) {
      AthleteProfileReady(:final profile) => ProgramInputs.fromProfile(profile),
      _ => const ProgramInputs(),
    };
  }

  /// Applies [change] to the newest inputs and saves them on the phone and
  /// the account. The profile is left alone.
  void edit(ProgramInputs Function(ProgramInputs current) change) {
    final ProgramInputs? current = state.value;
    if (current == null) {
      return;
    }
    final ProgramInputs next = change(current).normalized();
    if (next == current) {
      return;
    }
    _isOwned = true;
    state = AsyncData<ProgramInputs>(next);
    unawaited(ref.read(programInputsStoreProvider).save(next));
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }
}

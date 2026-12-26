import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_display.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/training_name.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/data/training_runtime.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/wall_clock.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_next_training.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/short_training.dart';
import 'package:fitness_challenge/features/training_session/domain/speed_fit_course.dart';
import 'package:fitness_challenge/features/training_session/domain/speed_fit_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_planned_load.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/cardio_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interval_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/short_training_save_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_course_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_difference_toast.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_recovery.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_end_screen.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_work_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TrainingSessionPage extends ConsumerStatefulWidget {
  const TrainingSessionPage({required this.kind, super.key});

  final TrainingKind kind;

  @override
  ConsumerState<TrainingSessionPage> createState() =>
      _TrainingSessionPageState();
}

class _TrainingSessionPageState extends ConsumerState<TrainingSessionPage> {
  bool _allowLeave = false;
  bool _screenReady = false;
  bool _setupOpen = false;
  bool _speedFitIntroChecked = false;
  EmomPlan? _emomPlan;
  StrengthPlan? _strengthPlan;
  CardioSetup? _cardio;

  /// Exercises of a standard shortened by the training program.
  List<StandardMove> _intervalMoves = const <StandardMove>[];

  /// Repetitions of each Speed Fit attempt set from the training program.
  List<int> _speedFitRepetitions = const <int>[];

  /// Repetitions at each stop of the attempt that is running. Without a
  /// program it is the ten of the course.
  int _attemptRepetitions = SpeedFitCourse.reps;

  /// Beats recorded before this screen opened belong to the previous session.
  final DateTime _openedAt = DateTime.now();

  Future<bool?>? _shortChoice;
  var _shortChoiceApplied = false;

  /// This visit moved the session from recording to finished.
  /// A summary left by the previous training must not fill this screen.
  var _ownsFinish = false;

  /// Keeps the summary on screen while the next training of the day opens
  /// over it and clears the session.
  TrainingSessionFinished? _continuedFrom;
  var _workLogDone = false;
  var _workLogPrompting = false;
  var _visit = 0;

  /// Time of the finished Speed Fit attempt against the one before it. Set
  /// only while its message is on screen.
  Duration? _attemptDifference;

  final Set<int> _strengthWarmupDone = <int>{};
  final Map<int, double> _strengthPlannedKg = <int, double>{};

  /// Exercise number whose warmup card sits above the heart-rate chart.
  int? _warmupExercise;

  /// Lets the card finish easing out before the next lift's card opens.
  Timer? _warmupHold;
  int? _warmupAfterHold;

  @override
  void initState() {
    super.initState();
    _scheduleVisit();
  }

  @override
  void dispose() {
    _warmupHold?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(TrainingSessionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind == widget.kind) {
      return;
    }
    _ownsFinish = false;
    _screenReady = false;
    _allowLeave = false;
    _scheduleVisit();
  }

  void _scheduleVisit() {
    final visit = ++_visit;
    if (_sharesSessionScreen(widget.kind) &&
        widget.kind != TrainingKind.lightCardio) {
      _screenReady = false;
    }
    // Local state and platform runtime only — Riverpod must not update in initState.
    _resetVisitLocalState();
    unawaited(TrainingRuntime.instance.stop());
    unawaited(TrainingRuntime.instance.syncKeepScreenOn(running: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || visit != _visit) {
        return;
      }
      _killSessionForNewVisit();
      if (widget.kind == TrainingKind.speedFit) {
        unawaited(_showSpeedFitIntroOnce());
        unawaited(_restoreSpeedFitPlan());
      }
      if (widget.kind == TrainingKind.lightCardio) {
        final notifier = ref.read(advancedTimerProvider.notifier);
        notifier.reset();
        ref.read(trainingSessionProvider.notifier).discard();
        notifier.setMode(AdvancedTimerMode.stopwatch);
        setState(() => _screenReady = true);
        return;
      }
      final timer = ref.read(advancedTimerProvider);
      final notifier = ref.read(advancedTimerProvider.notifier);
      if (_sharesSessionScreen(widget.kind)) {
        if (widget.kind == TrainingKind.emom) {
          _beginFreshEmom(notifier);
          unawaited(_restoreEmomPlan());
          return;
        }
        if (widget.kind == TrainingKind.strength) {
          _beginFreshStrength(notifier);
          unawaited(_restoreStrengthPlan());
          return;
        }
        if (widget.kind == TrainingKind.cardio) {
          _beginFreshInterval(notifier);
          unawaited(_restoreCardioPlan());
          return;
        }
        _beginFreshInterval(notifier);
        unawaited(_restoreIntervalPlan());
        return;
      }
      if (timer.running) {
        return;
      }
      notifier.reset();
      notifier.setMode(AdvancedTimerMode.stopwatch);
    });
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(advancedTimerProvider);
    final session = ref.watch(trainingSessionProvider);
    final heart = ref.watch(heartRateMonitorProvider);
    final TrainingSessionFinished? finished =
        _continuedFrom ??
        (_ownsFinish && session is TrainingSessionFinished ? session : null);
    ref.listen(advancedTimerProvider, (
      AdvancedTimer? previous,
      AdvancedTimer next,
    ) {
      final recording = ref.read(trainingSessionProvider);
      if (next.segment == TimerSegment.finished &&
          previous?.segment != TimerSegment.finished &&
          recording is TrainingSessionRecording) {
        unawaited(
          ref
              .read(trainingSessionProvider.notifier)
              .stop(
                exerciseCount: _finishedExerciseCount(next),
                kind: _savedKind,
                emomCounts: _finishedEmomCounts(next),
                exerciseMoves: _finishedMoves(),
                exerciseSetReps: _finishedStrengthSets(next),
                effortSpans: _effortSpans(),
                cardioMode: _savedCardioMode,
              ),
        );
      }
      if (recording is TrainingSessionRecording) {
        unawaited(
          ref
              .read(trainingSessionProvider.notifier)
              .noteLiveWork(
                effortSpans: _effortSpans(),
                emomCounts: _finishedEmomCounts(next),
                exerciseMoves: _finishedMoves(),
                exerciseSetReps: _finishedStrengthSets(next),
              ),
        );
      }
      if (widget.kind == TrainingKind.strength && previous != null) {
        if (previous.strengthSetOpen && !next.strengthSetOpen) {
          _closeWarmup();
        }
        if (_openedStrengthExerciseRest(previous, next)) {
          _gateStrengthWarmup(next.exercise + 1);
        } else if (_openedStrengthExerciseWork(previous, next)) {
          _gateStrengthWarmup(next.exercise);
        }
      }
    });
    ref.listen(trainingSessionProvider, (
      TrainingSessionState? previous,
      TrainingSessionState next,
    ) {
      if (next is TrainingSessionFinished &&
          previous is! TrainingSessionFinished) {
        _ownsFinish = true;
        _workLogDone = false;
        unawaited(
          TrainingRuntime.instance.syncKeepScreenOn(
            running: next.recoveryEndsAt != null,
          ),
        );
      }
      if (previous is TrainingSessionFinished &&
          previous.recoveryEndsAt != null &&
          (next is! TrainingSessionFinished || next.recoveryEndsAt == null)) {
        unawaited(TrainingRuntime.instance.syncKeepScreenOn(running: false));
      }
      final bool keptShort =
          previous is TrainingSessionFinished &&
          previous.awaitingSaveChoice &&
          next is TrainingSessionFinished &&
          !next.awaitingSaveChoice;
      if (next is TrainingSessionFinished &&
          (previous is TrainingSessionRecording || keptShort) &&
          _ownsFinish &&
          !next.awaitingSaveChoice) {
        // This page watches the session, so the message appears with it.
        _attemptDifference = _differenceFromPrevious(next);
      }
      if (next is TrainingSessionFinished &&
          (previous is TrainingSessionRecording || keptShort) &&
          _ownsFinish &&
          !next.awaitingSaveChoice &&
          !_workLogDone &&
          !_workLogPrompting &&
          _needsWorkLog(next)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(_promptWorkLog());
        });
      }
      if (next is! TrainingSessionFinished || !next.awaitingSaveChoice) {
        return;
      }
      if (previous is TrainingSessionFinished && previous.awaitingSaveChoice) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final current = ref.read(trainingSessionProvider);
        if (current is TrainingSessionFinished && current.awaitingSaveChoice) {
          unawaited(_applyShortChoice());
        }
      });
    });
    final inProgress = _sessionInProgress(timer, session);
    if (finished?.recoveryEndsAt case final DateTime recoveryEndsAt) {
      return _guardLeave(
        inProgress: inProgress,
        child: SpeedFitRecovery(
          title: _barTitle(widget.kind, night: true),
          time: finished!.duration,
          endsAt: recoveryEndsAt,
          heart: heart,
          zones: ref.watch(heartRateZonesProvider),
          chartFrom: _openedAt,
          onBack: () => unawaited(_confirmLeave()),
          onSkip: () => unawaited(
            ref.read(trainingSessionProvider.notifier).finishRecovery(),
          ),
        ),
      );
    }
    if (finished != null) {
      final bool summaryReady = !_needsWorkLog(finished) || _workLogDone;
      if (!summaryReady) {
        return _guardLeave(
          inProgress: inProgress,
          child: Scaffold(
            backgroundColor: AppPalette.of(context).canvas,
            body: const Center(child: CircularProgressIndicator()),
          ),
        );
      }
      return _guardLeave(
        inProgress: inProgress,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            TrainingEndScreen(
              training: finished.toSaved(),
              earlierAttempts: _earlierAttempts(finished),
              bottomBar: _nextTraining(finished),
              onBack: () => unawaited(_confirmLeave()),
              onDelete: _deleteFinished,
              onDeleteEarlier: _deleteEarlierAttempt,
            ),
            if (_attemptDifference case final Duration difference)
              SpeedFitDifferenceToast(
                difference: difference,
                onGone: () => setState(() => _attemptDifference = null),
              ),
          ],
        ),
      );
    }
    if (_sharesSessionScreen(widget.kind)) {
      final l10n = context.l10n;
      final bar = GlassAppBar.page(
        darkTitle: _sessionHeading(l10n).toUpperCase(),
        showCrest: false,
        showProfile: false,
        onBack: () => unawaited(_confirmLeave()),
        actions: widget.kind == TrainingKind.lightCardio
            ? const <Widget>[]
            : <Widget>[
                IconButton(
                  tooltip: l10n.tabSettings,
                  onPressed: timer.canEdit
                      ? () => unawaited(_reopenSetup())
                      : null,
                  icon: const Icon(Icons.settings),
                ),
              ],
      );
      if (!_screenReady) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppPalette.of(context).canvas,
          appBar: bar,
        );
      }
      return _guardLeave(
        inProgress: inProgress,
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppPalette.of(context).canvas,
          appBar: bar,
          body: EmomSessionView(
            timer: timer,
            plan: widget.kind == TrainingKind.emom ? _emomPlan : null,
            standardMoves: _intervalMoves,
            strengthPlan: widget.kind == TrainingKind.strength
                ? _strengthPlan
                : null,
            cardioModality: widget.kind == TrainingKind.cardio
                ? _activeModality
                : null,
            kind: _savedKind,
            target: _showingZone2 ? _cardio?.zone.length : null,
            heart: heart,
            onStartOrPause: _startOrPause,
            onReset: () => unawaited(_confirmReset(context)),
            onDoneSet: widget.kind == TrainingKind.strength
                ? _doneStrengthSet
                : null,
            onSkipRest: widget.kind == TrainingKind.strength
                ? _skipStrengthRest
                : null,
            strengthLoadKg: _strengthLoadKg(timer.exercise),
            warmupMove: _warmupMove(),
            warmupPlannedKg: _warmupPlannedKg(),
            onWarmupPlannedKg: _rememberWarmupLoad,
            onCloseWarmup: _closeWarmup,
            chartFrom: _openedAt,
          ),
        ),
      );
    }
    final l10n = context.l10n;
    final zones = ref.watch(heartRateZonesProvider);
    final String? attempt = _speedFitAttempt(
      l10n,
      day: ref.watch(programClockProvider)(),
    );
    return _guardLeave(
      inProgress: inProgress,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar.page(
          darkTitle: _barTitle(widget.kind, night: true),
          lightTitle: _barTitle(widget.kind, night: false),
          showCrest: false,
          showProfile: false,
          actions: <Widget>[
            if (!timer.running && timer.elapsed > Duration.zero)
              TextButton(
                onPressed: () => unawaited(_finishSprintForReset()),
                child: Text(l10n.reset),
              ),
            IconButton(
              tooltip: l10n.speedFitAbout,
              onPressed: () => unawaited(showSpeedFitCourseDialog(context)),
              icon: const Icon(Icons.info_outline),
            ),
          ],
        ),
        body: ListView(
          padding: glassContentPadding(
            context,
            const EdgeInsets.fromLTRB(16, 8, 16, 16),
          ),
          children: <Widget>[
            Center(
              child: SessionTelemetryChip(
                deviceName: heart.telemetryLinked
                    ? heart.telemetryDevice?.name
                    : null,
                linked: heart.telemetryLinked,
                onTap: heart.telemetryLinked
                    ? null
                    : () => context.push('/heart-rate/devices'),
              ),
            ),
            const SizedBox(height: 8),
            WallClock(
              active: timer.followsWallClock,
              builder: (BuildContext context, DateTime now) {
                return Text(
                  speedFitClock(timer.shown(now)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge,
                );
              },
            ),
            if (attempt != null) ...<Widget>[
              const SizedBox(height: 12),
              _AttemptBanner(attempt: attempt),
            ],
            const SizedBox(height: 24),
            SprintStage(
              readout: SessionHeartReadout(
                heart: heart,
                zones: zones,
                chartFrom: _openedAt,
              ),
              button: _SprintButton(
                label: timer.running || timer.elapsed > Duration.zero
                    ? l10n.stop
                    : l10n.start,
                color: timer.running || timer.elapsed > Duration.zero
                    ? AppPalette.of(context).rest
                    : AppPalette.of(context).amber,
                onPressed: timer.running
                    ? _stopSprint
                    : timer.elapsed == Duration.zero
                    ? _startSprint
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            SessionHeartCard(heart: heart, zones: zones, chartFrom: _openedAt),
          ],
        ),
      ),
    );
  }

  /// Null for other trainings and for the first Speed Fit attempt of a day.
  Duration? _differenceFromPrevious(TrainingSessionFinished finished) {
    if (finished.kind != TrainingKind.speedFit) {
      return null;
    }
    final TrainingSummary? previous = previousSpeedFitAttempt(
      ref.read(trainingHistorySummariesProvider).value ??
          const <TrainingSummary>[],
      finished.startedAt,
    );
    return previous == null
        ? null
        : speedFitDifference(finished.toSaved().duration, previous.duration);
  }

  /// Speed Fit attempts of the same day before [finished], oldest first.
  List<SavedTraining> _earlierAttempts(TrainingSessionFinished finished) {
    if (finished.kind != TrainingKind.speedFit) {
      return const <SavedTraining>[];
    }
    final List<SavedTraining>? stored = ref
        .watch(speedFitAttemptsProvider(trainingDay(finished.startedAt)))
        .value;
    return <SavedTraining>[
      for (final SavedTraining attempt in stored ?? const <SavedTraining>[])
        if (attempt.startedAt.isBefore(finished.startedAt)) attempt,
    ];
  }

  Future<void> _deleteEarlierAttempt(SavedTraining attempt) async {
    await ref.read(trainingHistoryRepositoryProvider).delete(attempt.id);
    if (!mounted) {
      return;
    }
    ref.invalidate(trainingHistoryProvider);
    ref.invalidate(trainingHistorySummariesProvider);
    ref.invalidate(trainingHistoryCardExtrasProvider);
    ref.invalidate(savedTrainingProvider(attempt.id));
  }

  /// Offers the next training when this one belongs to the plan of today. It
  /// does not matter where it was opened from.
  Widget? _nextTraining(TrainingSessionFinished finished) {
    final ProgramProgress? progress = ref.watch(programProgressProvider);
    final parts = progress?.continuationAfter(
      kind: finished.kind,
      cardioMode: finished.cardioMode,
      startedAt: finished.startedAt,
    );
    if (progress == null || parts == null) {
      return null;
    }
    final ProgramPart? next = parts.next;
    final String? attempt = finished.kind == TrainingKind.speedFit
        ? _speedFitAttempt(
            context.l10n,
            day: finished.startedAt,
            finishedId: finished.toSaved().id,
          )
        : null;
    if (next == null && attempt == null) {
      return null;
    }
    return ProgramNextTraining(
      finished: parts.finished,
      next: next,
      onContinue: () {
        if (next != null) {
          unawaited(_continueWith(next, progress, finished));
        }
      },
      attempt: attempt,
      onAttempt: () =>
          unawaited(_continueWith(ProgramPart.speedFit, progress, finished)),
      onHome: () => unawaited(_confirmLeave()),
    );
  }

  /// Name of the Speed Fit attempt that comes next on [day].
  String? _speedFitAttempt(
    AppLocalizations l10n, {
    required DateTime day,
    String? finishedId,
  }) {
    final attempt = _nextSpeedFitAttempt(
      ref.watch(trainingHistorySummariesProvider).value,
      day: day,
      finishedId: finishedId,
    );
    return attempt == null
        ? null
        : l10n.programSpeedFitAttemptRepetitions(
            attempt.number,
            attempt.repetitions,
          );
  }

  /// Number and repetitions of the Speed Fit attempt that comes next on [day].
  /// Null after the last one, or without repetitions from the program.
  ///
  /// [finishedId] is an attempt that just ended. The history may not have it
  /// yet.
  ({int number, int repetitions})? _nextSpeedFitAttempt(
    List<TrainingSummary>? trainings, {
    required DateTime day,
    String? finishedId,
  }) {
    if (trainings == null) {
      return null;
    }
    final Set<String> done = <String>{
      ?finishedId,
      for (final TrainingSummary training in trainings)
        if (training.kind == TrainingKind.speedFit &&
            DateUtils.isSameDay(training.startedAt.toLocal(), day.toLocal()))
          training.id,
    };
    if (done.length >= _speedFitRepetitions.length) {
      return null;
    }
    return (
      number: done.length + 1,
      repetitions: _speedFitRepetitions[done.length],
    );
  }

  Future<void> _continueWith(
    ProgramPart next,
    ProgramProgress progress,
    TrainingSessionFinished finished,
  ) async {
    if (_continuedFrom != null) {
      return;
    }
    if (!DateUtils.isSameDay(
      ref.read(programClockProvider)(),
      progress.today,
    )) {
      // Midnight passed with the summary open. Home shows the new day.
      await _confirmLeave();
      return;
    }
    setState(() => _continuedFrom = finished);
    await ref.read(programCalendarActionsProvider).prepare(next);
    if (!mounted) {
      return;
    }
    context.pushReplacement(
      next.kindFor(progress.calendar.inputs.level).sessionPath,
    );
  }

  Future<void> _restoreSpeedFitPlan() async {
    final int visit = _visit;
    final SpeedFitPlan? saved = await ref
        .read(speedFitPlanStoreProvider)
        .load();
    if (!mounted || visit != _visit || saved == null) {
      return;
    }
    setState(() => _speedFitRepetitions = saved.repetitions);
  }

  Future<void> _showSpeedFitIntroOnce() async {
    if (_speedFitIntroChecked) {
      return;
    }
    _speedFitIntroChecked = true;
    final store = ref.read(speedFitIntroStoreProvider);
    final seen = await store.hasSeen();
    if (!mounted || seen) {
      return;
    }
    final shown = showSpeedFitCourseDialog(context);
    await store.markSeen();
    await shown;
  }

  int _finishedExerciseCount(AdvancedTimer timer) {
    if (standardLevelOf(widget.kind) != null) {
      return timer.rounds;
    }
    final counted =
        timer.mode == AdvancedTimerMode.emom ||
        timer.mode == AdvancedTimerMode.strength;
    return counted ? timer.exerciseCount : 0;
  }

  List<List<int?>> _finishedStrengthSets(AdvancedTimer timer) {
    if (widget.kind != TrainingKind.strength) {
      return const <List<int?>>[];
    }
    final lifts = timer.exerciseCount;
    final sets = timer.rounds;
    if (lifts <= 0 || sets <= 0) {
      return const <List<int?>>[];
    }
    return <List<int?>>[
      for (var lift = 0; lift < lifts; lift++) List<int?>.filled(sets, null),
    ];
  }

  List<EffortSpan> _effortSpans() {
    return <EffortSpan>[
      for (final TimedPiece piece
          in ref.read(advancedTimerProvider.notifier).effortPieces())
        EffortSpan(
          phase: piece.work ? EffortPhase.work : EffortPhase.rest,
          exercise: piece.exercise,
          round: piece.round,
          startedAt: piece.startedAt,
          endedAt: piece.endedAt,
          prescribedSeconds: piece.prescribedSeconds,
        ),
    ];
  }

  List<String> _finishedMoves() {
    if (widget.kind == TrainingKind.strength) {
      final plan = _strengthPlan ?? StrengthPlan.standard();
      return <String>[for (final move in plan.moves) move.name];
    }
    if (standardLevelOf(widget.kind) case final StandardLevel level) {
      final List<StandardMove> moves = _intervalMoves.isEmpty
          ? level.moves
          : _intervalMoves;
      return <String>[
        for (final StandardMove move in moves.take(
          ref.read(advancedTimerProvider).rounds,
        ))
          move.name,
      ];
    }
    return _finishedEmomMoves();
  }

  List<int> _finishedEmomCounts(AdvancedTimer timer) {
    if (widget.kind != TrainingKind.emom) {
      return const <int>[];
    }
    return <int>[
      for (var number = 1; number <= timer.emomExerciseTotal; number++)
        timer.emomsFor(number),
    ];
  }

  List<String> _finishedEmomMoves() {
    final plan = _emomPlan;
    if (widget.kind != TrainingKind.emom || plan == null) {
      return const <String>[];
    }
    return <String>[for (final slot in plan.slots) slot.move.name];
  }

  Future<void> _restoreEmomPlan() async {
    final int visit = _visit;
    await ref.read(trainingPlanSyncProvider).ensurePresent(TrainingKind.emom);
    if (!mounted || visit != _visit) {
      return;
    }
    final saved = await ref.read(emomPlanStoreProvider).load();
    if (!mounted || visit != _visit) {
      return;
    }
    if (saved != null) {
      ref
          .read(advancedTimerProvider.notifier)
          .applyEmomPlan(
            counts: saved.counts,
            exerciseBreak: saved.exerciseBreak,
          );
      setState(() => _emomPlan = saved);
    }
    setState(() => _screenReady = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || visit != _visit) {
        return;
      }
      unawaited(_askEmomSetup(leaveOnCancel: true));
    });
  }

  Future<void> _askEmomSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    if (!_canPromptSetup(userRequested: !leaveOnCancel)) {
      return;
    }
    _setupOpen = true;
    final plan = await showEmomSetupDialog(context, initial: _emomPlan);
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final timer = ref.read(advancedTimerProvider);
    if (!timer.canEdit) {
      return;
    }
    ref
        .read(advancedTimerProvider.notifier)
        .applyEmomPlan(counts: plan.counts, exerciseBreak: plan.exerciseBreak);
    setState(() => _emomPlan = plan);
    await ref.read(emomPlanStoreProvider).save(plan);
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }

  Future<void> _reopenSetup() {
    return switch (widget.kind) {
      TrainingKind.emom => _askEmomSetup(leaveOnCancel: false),
      TrainingKind.strength => _askStrengthSetup(leaveOnCancel: false),
      TrainingKind.cardio => _askCardioSetup(leaveOnCancel: false),
      _ => _askIntervalSetup(leaveOnCancel: false),
    };
  }

  Future<void> _restoreStrengthPlan() async {
    final int visit = _visit;
    await ref
        .read(trainingPlanSyncProvider)
        .ensurePresent(TrainingKind.strength);
    if (!mounted || visit != _visit) {
      return;
    }
    final saved = await ref.read(strengthPlanStoreProvider).load();
    if (!mounted || visit != _visit) {
      return;
    }
    final plan = saved ?? StrengthPlan.standard();
    if (ref.read(advancedTimerProvider).canEdit) {
      _applyStrength(ref.read(advancedTimerProvider.notifier), plan);
    }
    setState(() {
      _strengthPlan = plan;
      _screenReady = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || visit != _visit) {
        return;
      }
      unawaited(_askStrengthSetup(leaveOnCancel: true));
    });
  }

  Future<void> _askStrengthSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    if (!_canPromptSetup(userRequested: !leaveOnCancel)) {
      return;
    }
    _setupOpen = true;
    final plan = await showStrengthSetupDialog(context, initial: _strengthPlan);
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final timer = ref.read(advancedTimerProvider);
    if (!timer.canEdit) {
      return;
    }
    _applyStrength(ref.read(advancedTimerProvider.notifier), plan);
    setState(() => _strengthPlan = plan);
    _openStrengthWorkSetIfNeeded();
    await ref.read(strengthPlanStoreProvider).save(plan);
    unawaited(ref.read(trainingPlanSyncProvider).push());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (!_strengthWarmupDone.contains(1)) {
        _offerStrengthWarmup(1);
      }
    });
  }

  void _applyStrength(AdvancedTimerController notifier, StrengthPlan plan) {
    notifier.applyStrengthPlan(
      sets: plan.sets,
      setLength: plan.setLength,
      setRest: plan.setRest,
      exerciseRest: plan.exerciseRest,
    );
  }

  bool get _showingZone2 =>
      widget.kind == TrainingKind.cardio && _cardio?.mode == CardioMode.zone2;

  /// Zone 2 stays out of the interval progress chart.
  TrainingKind get _savedKind {
    if (_showingZone2) {
      return TrainingKind.lightCardio;
    }
    return widget.kind;
  }

  String? get _savedCardioMode {
    if (widget.kind == TrainingKind.lightCardio || _showingZone2) {
      return CardioStyle.zone2.name;
    }
    final CardioSetup? setup = _cardio;
    if (widget.kind != TrainingKind.cardio || setup == null) {
      return null;
    }
    return switch (setup.mode) {
      CardioMode.sprint => CardioStyle.sprint.name,
      CardioMode.steady => CardioStyle.steady.name,
      CardioMode.zone2 => CardioStyle.zone2.name,
    };
  }

  CardioModality? get _activeModality {
    final setup = _cardio;
    if (setup == null) {
      return null;
    }
    return switch (setup.mode) {
      CardioMode.sprint => setup.sprint.modality,
      CardioMode.steady => setup.steady.modality,
      CardioMode.zone2 => setup.zone.modality,
    };
  }

  String _sessionHeading(AppLocalizations l10n) {
    final setup = _cardio;
    if (widget.kind == TrainingKind.cardio && setup != null) {
      return cardioModeTitle(l10n, setup.mode);
    }
    return sessionScreenTitle(l10n, widget.kind);
  }

  Future<void> _restoreCardioPlan() async {
    final int visit = _visit;
    await ref.read(trainingPlanSyncProvider).ensurePresent(TrainingKind.cardio);
    if (!mounted || visit != _visit) {
      return;
    }
    final saved = await ref.read(cardioPlanStoreProvider).load();
    if (!mounted || visit != _visit) {
      return;
    }
    final setup = saved ?? CardioSetup.standard();
    if (ref.read(advancedTimerProvider).canEdit) {
      _applyCardio(ref.read(advancedTimerProvider.notifier), setup);
    }
    setState(() {
      _cardio = setup;
      _screenReady = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || visit != _visit) {
        return;
      }
      unawaited(_askCardioSetup(leaveOnCancel: true));
    });
  }

  Future<void> _askCardioSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    if (!_canPromptSetup(userRequested: !leaveOnCancel)) {
      return;
    }
    _setupOpen = true;
    final plan = await showCardioSetupDialog(context, initial: _cardio);
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final timer = ref.read(advancedTimerProvider);
    if (!timer.canEdit) {
      return;
    }
    _applyCardio(ref.read(advancedTimerProvider.notifier), plan);
    setState(() => _cardio = plan);
    await ref.read(cardioPlanStoreProvider).save(plan);
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }

  void _applyCardio(AdvancedTimerController notifier, CardioSetup setup) {
    final interval = setup.interval;
    if (interval == null) {
      notifier.setMode(AdvancedTimerMode.stopwatch);
      return;
    }
    notifier.applyCardioPlan(
      work: interval.work,
      rest: interval.rest,
      rounds: interval.rounds,
      sprint: setup.mode == CardioMode.sprint,
      tempo: setup.mode == CardioMode.steady,
    );
  }

  Future<void> _restoreIntervalPlan() async {
    final int visit = _visit;
    await ref.read(trainingPlanSyncProvider).ensurePresent(widget.kind);
    if (!mounted || visit != _visit) {
      return;
    }
    final saved = await ref.read(intervalPlanStoreProvider).load(widget.kind);
    if (!mounted || visit != _visit) {
      return;
    }
    if (saved != null && ref.read(advancedTimerProvider).canEdit) {
      _applyInterval(ref.read(advancedTimerProvider.notifier), saved);
    }
    setState(() {
      _intervalMoves = saved?.moves ?? const <StandardMove>[];
      _screenReady = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || visit != _visit) {
        return;
      }
      unawaited(_askIntervalSetup(leaveOnCancel: true));
    });
  }

  Future<void> _askIntervalSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    if (!_canPromptSetup(userRequested: !leaveOnCancel)) {
      return;
    }
    _setupOpen = true;
    final timer = ref.read(advancedTimerProvider);
    final chosen = await showIntervalSetupDialog(
      context,
      initial: IntervalPlan(
        work: timer.work,
        rest: timer.rest,
        rounds: timer.rounds,
      ),
    );
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    final plan = chosen?.keepingMovesOf(_intervalMoves);
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final current = ref.read(advancedTimerProvider);
    if (!current.canEdit) {
      return;
    }
    _applyInterval(ref.read(advancedTimerProvider.notifier), plan);
    setState(() => _intervalMoves = plan.moves);
    await ref.read(intervalPlanStoreProvider).save(widget.kind, plan);
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }

  void _applyInterval(AdvancedTimerController notifier, IntervalPlan plan) {
    notifier.setWork(plan.work);
    notifier.setRest(plan.rest);
    notifier.setRounds(plan.rounds);
    notifier.setEffortCooldown(
      widget.kind == TrainingKind.gold ||
          widget.kind == TrainingKind.silver ||
          widget.kind == TrainingKind.bronze,
    );
  }

  bool _sharesSessionScreen(TrainingKind kind) {
    return switch (kind) {
      TrainingKind.emom ||
      TrainingKind.gold ||
      TrainingKind.silver ||
      TrainingKind.bronze ||
      TrainingKind.cardio ||
      TrainingKind.strength ||
      TrainingKind.lightCardio => true,
      TrainingKind.speedFit => false,
    };
  }

  void _resetVisitLocalState() {
    _ownsFinish = false;
    _attemptDifference = null;
    _continuedFrom = null;
    _workLogDone = false;
    _workLogPrompting = false;
    _shortChoice = null;
    _shortChoiceApplied = false;
    _strengthWarmupDone.clear();
    _strengthPlannedKg.clear();
    _intervalMoves = const <StandardMove>[];
    _speedFitRepetitions = const <int>[];
    _warmupExercise = null;
    _warmupHold?.cancel();
    _warmupHold = null;
    _warmupAfterHold = null;
  }

  void _killSessionForNewVisit() {
    _resetVisitLocalState();
    unawaited(TrainingRuntime.instance.stop());
    unawaited(TrainingRuntime.instance.syncKeepScreenOn(running: false));
    ref.read(trainingSessionProvider.notifier).discard();
  }

  bool _canPromptSetup({required bool userRequested}) {
    final AdvancedTimer timer = ref.read(advancedTimerProvider);
    if (timer.running) {
      return false;
    }
    final TrainingSessionState session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionRecording ||
        session is TrainingSessionFinished) {
      return false;
    }
    if (!userRequested && !_screenReady) {
      return false;
    }
    return userRequested || timer.canEdit;
  }

  void _beginFreshInterval(AdvancedTimerController notifier) {
    notifier.reset();
    notifier.setMode(AdvancedTimerMode.interval);
    notifier.clearCardioMarks();
    _applyInterval(notifier, IntervalPlan.defaults(widget.kind));
  }

  void _beginFreshStrength(AdvancedTimerController notifier) {
    notifier.reset();
    notifier.setMode(AdvancedTimerMode.strength);
    _applyStrength(notifier, StrengthPlan.standard());
  }

  void _beginFreshEmom(AdvancedTimerController notifier) {
    notifier.reset();
    notifier.setMode(AdvancedTimerMode.emom);
    notifier.setExerciseCount(6);
    notifier.setEmomsPerExercise(AdvancedTimer.defaultEmomsPerExercise);
    notifier.setExerciseBreak(Duration.zero);
  }

  Widget _guardLeave({required bool inProgress, required Widget child}) {
    return PopScope(
      canPop: _allowLeave || !inProgress,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        unawaited(_confirmLeave());
      },
      child: child,
    );
  }

  bool _sessionInProgress(AdvancedTimer timer, TrainingSessionState session) {
    if (session is TrainingSessionFinished) {
      return session.awaitingSaveChoice;
    }
    if (session is TrainingSessionRecording) {
      return true;
    }
    return timer.segment != TimerSegment.ready &&
        timer.segment != TimerSegment.finished;
  }

  Future<void> _deleteFinished() async {
    final session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionFinished && !session.awaitingSaveChoice) {
      final id = session.toSaved().id;
      await ref.read(trainingHistoryRepositoryProvider).delete(id);
      ref.invalidate(trainingHistoryProvider);
      ref.invalidate(savedTrainingProvider(id));
    }
    if (!mounted) {
      return;
    }
    ref.read(advancedTimerProvider.notifier).reset();
    ref.read(trainingSessionProvider.notifier).discard();
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    });
  }

  Future<void> _confirmLeave() async {
    final left = await _endIfNeeded();
    if (!left || !mounted) {
      return;
    }
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    });
  }

  Future<bool> _endIfNeeded() async {
    final timer = ref.read(advancedTimerProvider);
    final session = ref.read(trainingSessionProvider);
    if (_allowLeave || !_sessionInProgress(timer, session)) {
      return true;
    }
    if (session is TrainingSessionFinished && session.awaitingSaveChoice) {
      await _applyShortChoice();
      if (!mounted) {
        return false;
      }
      final after = ref.read(trainingSessionProvider);
      return after is! TrainingSessionFinished || !after.awaitingSaveChoice;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.endSessionTitle),
          content: Text(l10n.endSessionDiscardBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.endSession),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return false;
    }
    ref.read(advancedTimerProvider.notifier).reset();
    ref.read(trainingSessionProvider.notifier).discard();
    return true;
  }

  String _barTitle(TrainingKind kind, {required bool night}) {
    if (kind == TrainingKind.gold && !night) {
      return 'Fitness Gold';
    }
    return trainingKindName(context.l10n, kind);
  }

  bool _needsWorkLog(TrainingSessionFinished finished) {
    if (widget.kind == TrainingKind.strength) {
      return _strengthPlan != null;
    }
    return finished.exerciseCount > 0;
  }

  Future<void> _promptWorkLog() async {
    if (!mounted || _workLogPrompting || _workLogDone) {
      return;
    }
    final TrainingSessionState session = ref.read(trainingSessionProvider);
    if (session is! TrainingSessionFinished || !_ownsFinish) {
      return;
    }
    if (ref.read(advancedTimerProvider).running) {
      return;
    }
    if (session.awaitingSaveChoice || !_needsWorkLog(session)) {
      if (!_needsWorkLog(session)) {
        setState(() => _workLogDone = true);
      }
      return;
    }
    _workLogPrompting = true;
    await showTrainingWorkDialog(
      context,
      kind: widget.kind,
      finished: session,
      strengthPlan: _strengthPlan,
      emomPlan: _emomPlan,
      ref: ref,
    );
    _workLogPrompting = false;
    if (!mounted) {
      return;
    }
    // Saving keeps the weights. Leaving the dialog, including the system
    // back button, still opens the summary.
    setState(() => _workLogDone = true);
  }

  void _startSprint() {
    final timer = ref.read(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    if (timer.canEdit && timer.mode != AdvancedTimerMode.stopwatch) {
      notifier.setMode(AdvancedTimerMode.stopwatch);
    }
    notifier.start(immediate: true, countIn: false);
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      final attempt = _nextSpeedFitAttempt(
        ref.read(trainingHistorySummariesProvider).value,
        day: ref.read(programClockProvider)(),
      );
      ref
          .read(trainingSessionProvider.notifier)
          .start(
            kind: _savedKind,
            cardioMode: _savedCardioMode,
            minimumLength: minimumSpeedFitAttempt(attempt?.repetitions),
          );
      _attemptRepetitions = attempt?.repetitions ?? SpeedFitCourse.reps;
    }
  }

  /// The time stops here. The pulse is recorded for one more minute, so the
  /// recovery after the attempt can be compared.
  void _stopSprint() {
    ref.read(advancedTimerProvider.notifier).pause();
    final TrainingSessionState session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionRecording) {
      final DateTime now = DateTime.now();
      unawaited(
        ref
            .read(trainingSessionProvider.notifier)
            .stop(
              kind: _savedKind,
              exerciseReps: <int?>[_attemptRepetitions],
              effortSpans: <EffortSpan>[
                if (now.isAfter(session.startedAt))
                  EffortSpan(
                    phase: EffortPhase.work,
                    exercise: 0,
                    round: 0,
                    startedAt: session.startedAt,
                    endedAt: now,
                    prescribedSeconds: 0,
                  ),
              ],
              cardioMode: _savedCardioMode,
              recovery: recoveryLength,
            ),
      );
    }
  }

  /// Clears the sprint. A result under its minimum is kept only after a choice.
  /// Returns false when that question is dismissed.
  Future<bool> _finishSprintForReset() async {
    final session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionFinished && session.awaitingSaveChoice) {
      await _applyShortChoice();
      if (!mounted) {
        return false;
      }
      final after = ref.read(trainingSessionProvider);
      if (after is TrainingSessionFinished && after.awaitingSaveChoice) {
        return false;
      }
    }
    if (!mounted) {
      return false;
    }
    ref.read(advancedTimerProvider.notifier).reset();
    ref.read(trainingSessionProvider.notifier).discard();
    return true;
  }

  Future<void> _applyShortChoice() async {
    final session = ref.read(trainingSessionProvider);
    final Duration? minimum = session is TrainingSessionFinished
        ? session.minimumLength
        : null;
    final decision = _shortChoice ??= showShortTrainingSaveDialog(
      context,
      speedFitMinimum: widget.kind == TrainingKind.speedFit
          ? minimum ?? minimumSavedSpeedFit
          : null,
    );
    final save = await decision;
    if (!mounted || _shortChoiceApplied) {
      return;
    }
    final current = ref.read(trainingSessionProvider);
    if (current is! TrainingSessionFinished || !current.awaitingSaveChoice) {
      _shortChoice = null;
      return;
    }
    if (save == null) {
      _shortChoice = null;
      return;
    }
    _shortChoiceApplied = true;
    _shortChoice = null;
    if (save) {
      await ref.read(trainingSessionProvider.notifier).persistFinished();
    } else {
      ref.read(advancedTimerProvider.notifier).reset();
      ref.read(trainingSessionProvider.notifier).discard();
    }
    _shortChoiceApplied = false;
  }

  void _doneStrengthSet() {
    _closeWarmup();
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref
          .read(trainingSessionProvider.notifier)
          .start(kind: _savedKind, cardioMode: _savedCardioMode);
    }
    ref.read(advancedTimerProvider.notifier).completeStrengthSet();
  }

  int _strengthWarmupExercise() {
    final timer = ref.read(advancedTimerProvider);
    return switch (timer.segment) {
      TimerSegment.rest when timer.strengthBetweenExercises =>
        timer.exercise + 1,
      _ => timer.exercise.clamp(1, StrengthPlan.exerciseCount),
    };
  }

  void _skipStrengthRest() {
    _closeWarmup();
    ref.read(advancedTimerProvider.notifier).skipStrengthRest();
  }

  bool _openedStrengthExerciseRest(AdvancedTimer before, AdvancedTimer after) {
    return after.mode == AdvancedTimerMode.strength &&
        after.segment == TimerSegment.rest &&
        after.strengthBetweenExercises &&
        !before.strengthBetweenExercises;
  }

  bool _openedStrengthExerciseWork(AdvancedTimer? before, AdvancedTimer after) {
    if (after.mode != AdvancedTimerMode.strength) {
      return false;
    }
    if (after.segment != TimerSegment.work || after.round != 1) {
      return false;
    }
    if (!after.strengthSetOpen) {
      return false;
    }
    if (_strengthWarmupDone.contains(after.exercise)) {
      return false;
    }
    if (before == null) {
      return false;
    }
    if (before.segment == TimerSegment.ready) {
      return true;
    }
    return before.segment == TimerSegment.rest &&
        before.strengthBetweenExercises &&
        after.exercise == before.exercise + 1;
  }

  void _gateStrengthWarmup(int exercise) {
    if (_strengthWarmupDone.contains(exercise) || _warmupExercise == exercise) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _offerStrengthWarmup(exercise);
    });
  }

  StandardMove? _warmupMove() {
    final int? exercise = _warmupExercise;
    final StrengthPlan? plan = _strengthPlan;
    if (exercise == null || plan == null) {
      return null;
    }
    return plan.moveAt(exercise);
  }

  double? _warmupPlannedKg() {
    final int? exercise = _warmupExercise;
    final StrengthPlan? plan = _strengthPlan;
    if (exercise == null || plan == null) {
      return null;
    }
    return _defaultPlannedKg(exerciseIndexForNumber(plan, exercise));
  }

  double? _strengthLoadKg(int exerciseNumber) {
    final StrengthPlan? plan = _strengthPlan;
    if (widget.kind != TrainingKind.strength || plan == null) {
      return null;
    }
    // The last session can still be loading when the first set opens.
    ref.watch(trainingHistoryProvider);
    return _defaultPlannedKg(exerciseIndexForNumber(plan, exerciseNumber));
  }

  void _offerStrengthWarmup(int exerciseNumber) {
    if (!mounted || _strengthWarmupDone.contains(exerciseNumber)) {
      return;
    }
    if (_warmupHold != null) {
      _warmupAfterHold = exerciseNumber;
      return;
    }
    if (_warmupExercise == exerciseNumber) {
      return;
    }
    if (_strengthPlan?.moveAt(exerciseNumber) == null) {
      return;
    }
    setState(() => _warmupExercise = exerciseNumber);
  }

  void _rememberWarmupLoad(double kg) {
    final int? exercise = _warmupExercise;
    final StrengthPlan? plan = _strengthPlan;
    if (exercise == null || plan == null) {
      return;
    }
    // The dial shows the same load as the warmup card.
    setState(() {
      _strengthPlannedKg[exerciseIndexForNumber(plan, exercise)] = kg;
    });
  }

  void _closeWarmup() {
    final int? exercise = _warmupExercise;
    if (exercise == null) {
      return;
    }
    setState(() {
      _strengthWarmupDone.add(exercise);
      _warmupExercise = null;
    });
    _warmupHold?.cancel();
    _warmupHold = Timer(const Duration(milliseconds: 500), () {
      _warmupHold = null;
      final int? next = _warmupAfterHold;
      _warmupAfterHold = null;
      if (next != null && mounted) {
        _offerStrengthWarmup(next);
      }
    });
  }

  double? _defaultPlannedKg(int exerciseIndex) {
    if (_strengthPlannedKg.containsKey(exerciseIndex)) {
      return _strengthPlannedKg[exerciseIndex];
    }
    final plan = _strengthPlan;
    if (plan == null) {
      return null;
    }
    return strengthPlannedLoads(
      plan: plan,
      history:
          ref.read(trainingHistoryProvider).asData?.value ??
          const <SavedTraining>[],
    )[exerciseIndex];
  }

  /// Opens the first lift as soon as the plan is set, with no start press.
  void _openStrengthWorkSetIfNeeded() {
    if (widget.kind != TrainingKind.strength) {
      return;
    }
    final timer = ref.read(advancedTimerProvider);
    if (timer.strengthSetOpen || timer.segment != TimerSegment.ready) {
      return;
    }
    ref
        .read(advancedTimerProvider.notifier)
        .start(immediate: true, countIn: false);
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref
          .read(trainingSessionProvider.notifier)
          .start(kind: _savedKind, cardioMode: _savedCardioMode);
    }
  }

  void _startOrPause() {
    final timer = ref.read(advancedTimerProvider);
    final timerNotifier = ref.read(advancedTimerProvider.notifier);
    if (timer.running) {
      timerNotifier.pause();
      return;
    }
    if (widget.kind == TrainingKind.strength) {
      _offerStrengthWarmup(_strengthWarmupExercise());
    }
    final wanted = switch (widget.kind) {
      TrainingKind.emom => AdvancedTimerMode.emom,
      TrainingKind.strength => AdvancedTimerMode.strength,
      TrainingKind.lightCardio => AdvancedTimerMode.stopwatch,
      _ when _showingZone2 => AdvancedTimerMode.stopwatch,
      _ => AdvancedTimerMode.interval,
    };
    if (timer.canEdit && timer.mode != wanted) {
      timerNotifier.setMode(wanted);
    }
    timerNotifier.start();
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref
          .read(trainingSessionProvider.notifier)
          .start(kind: _savedKind, cardioMode: _savedCardioMode);
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionRecording &&
        trainingNeedsSaveChoice(DateTime.now().difference(session.startedAt))) {
      final save = await showShortTrainingSaveDialog(
        context,
        allowCancel: true,
      );
      if (save == null || !context.mounted) {
        return;
      }
      final timer = ref.read(advancedTimerProvider);
      final exerciseCount = _finishedExerciseCount(timer);
      final emomCounts = _finishedEmomCounts(timer);
      final exerciseMoves = _finishedMoves();
      final strengthSets = _finishedStrengthSets(timer);
      final List<EffortSpan> spans = _effortSpans();
      ref.read(advancedTimerProvider.notifier).reset();
      if (!save) {
        ref.read(trainingSessionProvider.notifier).discard();
        return;
      }
      await ref
          .read(trainingSessionProvider.notifier)
          .stop(
            exerciseCount: exerciseCount,
            kind: _savedKind,
            emomCounts: emomCounts,
            exerciseMoves: exerciseMoves,
            exerciseSetReps: strengthSets,
            effortSpans: spans,
            cardioMode: _savedCardioMode,
            persist: false,
          );
      await ref.read(trainingSessionProvider.notifier).persistFinished();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.endTimerTitle),
          content: Text(l10n.endTimerRecordingBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.stop),
            ),
          ],
        );
      },
    );
    if ((confirmed ?? false) && context.mounted) {
      final timer = ref.read(advancedTimerProvider);
      final exerciseCount = _finishedExerciseCount(timer);
      final emomCounts = _finishedEmomCounts(timer);
      final exerciseMoves = _finishedMoves();
      final strengthSets = _finishedStrengthSets(timer);
      final List<EffortSpan> spans = _effortSpans();
      ref.read(advancedTimerProvider.notifier).reset();
      if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
        await ref
            .read(trainingSessionProvider.notifier)
            .stop(
              exerciseCount: exerciseCount,
              kind: _savedKind,
              emomCounts: emomCounts,
              exerciseMoves: exerciseMoves,
              exerciseSetReps: strengthSets,
              effortSpans: spans,
              cardioMode: _savedCardioMode,
            );
      }
    }
  }
}

/// The attempt that comes next and its repetitions, readable from a distance.
class _AttemptBanner extends StatelessWidget {
  const _AttemptBanner({required this.attempt});

  final String attempt;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.gold, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            attempt.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(color: palette.gold),
          ),
        ),
      ),
    );
  }
}

class _SprintButton extends StatelessWidget {
  const _SprintButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final onColor = AppPalette.of(context).onPhase(color);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        disabledBackgroundColor: color.withValues(alpha: 0.7),
        foregroundColor: onColor,
        disabledForegroundColor: onColor,
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 64,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          fontVariations: <FontVariation>[FontVariation('wght', 700)],
        ),
      ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(label.toUpperCase()),
        ),
      ),
    );
  }
}

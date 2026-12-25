import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/pages/program_days_page.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_day_sheet.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_plan_sheet.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_week_timeline.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Opens the calendar of the whole plan from the app bar. Empty without a
/// plan.
class HomeProgramCalendarButton extends ConsumerWidget {
  const HomeProgramCalendarButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProgramCalendar? calendar = ref.watch(programCalendarProvider).value;
    if (calendar == null) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: context.l10n.homePlanCalendar,
      onPressed: () => unawaited(
        showProgramPlanSheet(
          context,
          calendar: calendar,
          now: ref.read(programClockProvider)(),
        ),
      ),
      icon: const Icon(Icons.calendar_month_outlined),
    );
  }
}

/// Current week of the training plan at the top of Home. Without a plan it
/// offers to create one, or is empty when the program with it is not owned.
class HomeProgramSection extends ConsumerStatefulWidget {
  const HomeProgramSection({super.key});

  @override
  ConsumerState<HomeProgramSection> createState() => _HomeProgramSectionState();
}

class _HomeProgramSectionState extends ConsumerState<HomeProgramSection> {
  late final AppLifecycleListener _lifecycle;

  /// Phase whose training days were already offered. The card stays for later.
  ProgramPhase? _offeredPhase;

  ProgramCalendarActions get _actions =>
      ref.read(programCalendarActionsProvider);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshDay);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_actions.applyToday());
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refreshDay() {
    ref.invalidate(programProgressProvider);
    unawaited(_actions.applyToday());
  }

  Future<void> _chooseDays(
    ProgramProgress progress, {
    required int week,
    required ProgramDaysReason reason,
  }) async {
    final ProgramCalendar? changed = await showProgramDays(
      context,
      calendar: progress.calendar,
      week: week,
      reason: reason,
      now: ref.read(programClockProvider)(),
    );
    if (changed == null || !mounted) {
      return;
    }
    await _actions.change(
      (ProgramCalendar current) => current.withChoiceOf(changed, week),
    );
  }

  Future<void> _chooseNewPhaseDays(ProgramProgress progress) {
    return _chooseDays(
      progress,
      week: progress.calendar.phaseStartOf(progress.shownWeek),
      reason: ProgramDaysReason.newPhase,
    );
  }

  /// Opens the days of a new phase once. Later they open from the card.
  void _offerNewPhase(ProgramProgress progress) {
    final ProgramPhase phase = progress.calendar.phaseOf(progress.shownWeek);
    final bool isVisible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (!progress.needsTrainingDays || phase == _offeredPhase || !isVisible) {
      return;
    }
    _offeredPhase = phase;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_chooseNewPhaseDays(progress));
      }
    });
  }

  Future<void> _openDay(
    ProgramProgress progress,
    ProgramDayProgress day,
    ProgramSchedule schedule,
  ) async {
    final int? target = await showProgramDaySheet(
      context,
      progress: progress,
      day: day,
      schedule: schedule,
    );
    if (target != null && mounted) {
      await _actions.change(
        (ProgramCalendar current) =>
            current.withMove(day.week, day.position, target),
      );
    }
  }

  Future<void> _startTraining(
    ProgramProgress progress,
    ProgramPart part,
  ) async {
    final DateTime now = ref.read(programClockProvider)();
    if (!DateUtils.isSameDay(now, progress.today)) {
      // Midnight passed with the screen open.
      _refreshDay();
      return;
    }
    await _actions.prepare(part);
    if (mounted) {
      unawaited(
        context.push(part.kindFor(progress.calendar.inputs.level).sessionPath),
      );
    }
  }

  Future<void> _end() async {
    final AppLocalizations l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.homePlanEnd),
        content: Text(l10n.homePlanEndBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.homePlanEnd),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _actions.end();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(programCalendarProvider, (_, _) {
      unawaited(_actions.applyToday());
    });
    final ProgramProgress? progress = ref.watch(programProgressProvider);
    final ProgramSchedule? schedule = ref.watch(
      programCalendarScheduleProvider,
    );
    final AsyncValue<ProgramCalendar?> saved = ref.watch(
      programCalendarProvider,
    );
    if (!saved.isLoading && saved.hasValue && saved.value == null) {
      return const _CreatePlanCard();
    }
    if (progress == null || schedule == null) {
      return const SizedBox.shrink();
    }
    _offerNewPhase(progress);
    final AppLocalizations l10n = context.l10n;
    final int? editableWeek = progress.editableWeek;
    final List<ProgramDayProgress> week = progress.week(progress.shownWeek);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Header(
            progress: progress,
            week: week,
            onEdit: editableWeek == null || progress.needsTrainingDays
                ? null
                : () => unawaited(
                    _chooseDays(
                      progress,
                      week: editableWeek,
                      // This week can be the last one of its phase.
                      reason:
                          progress.calendar.phaseOf(editableWeek) ==
                              progress.calendar.phaseOf(progress.shownWeek)
                          ? ProgramDaysReason.change
                          : ProgramDaysReason.newPhase,
                    ),
                  ),
            onCalendar: () => unawaited(
              showProgramPlanSheet(
                context,
                calendar: progress.calendar,
                now: ref.read(programClockProvider)(),
              ),
            ),
            onEnd: () => unawaited(_end()),
          ),
          const Divider(height: 24),
          if (progress.isFinished)
            _MessageCard(
              title: l10n.homePlanFinished,
              body: l10n.homePlanFinishedBody(
                progress.total.done,
                progress.total.total,
              ),
              action: l10n.homePlanEnd,
              onAction: () => unawaited(_end()),
            )
          else if (progress.needsTrainingDays)
            _MessageCard(
              title: l10n.homePlanNewPhase,
              body: programPhaseStart(
                l10n,
                progress.calendar.phaseOf(progress.shownWeek),
              ),
              action: l10n.homePlanChooseDays,
              onAction: () => unawaited(_chooseNewPhaseDays(progress)),
            )
          else
            ProgramWeekTimeline(
              days: week,
              today: progress.today,
              schedule: schedule,
              level: progress.calendar.inputs.level,
              onStart: (ProgramPart part) =>
                  unawaited(_startTraining(progress, part)),
              onOpenDay: (ProgramDayProgress day) =>
                  unawaited(_openDay(progress, day, schedule)),
            ),
          const SizedBox(height: 24),
          Text(
            l10n.homePlanAllTrainings,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      ),
    );
  }
}

/// Leads the owner of the PROFESIONÁL program to its calculator.
class _CreatePlanCard extends ConsumerWidget {
  const _CreatePlanCard();

  Future<void> _openCalculator(BuildContext context, WidgetRef ref) async {
    ref.read(programCalculatorRequestProvider.notifier).open();
    ref.read(programTabBottomBarVisibleProvider.notifier).show();
    // The saved choice wins once it is read, so it is read first.
    await ref.read(activeProgramIdProvider.future);
    if (ref.read(ownedProgramTabIdProvider) != kProfessionalProgramId) {
      // The tab shows one program and only this one has the calculator.
      await ref
          .read(activeProgramIdProvider.notifier)
          .setActive(kProfessionalProgramId);
    }
    if (context.mounted) {
      context.go('/standards');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isOwned = ref
        .watch(ownedProgramsForTabProvider)
        .any(
          (PurchasedProgram program) => program.id == kProfessionalProgramId,
        );
    if (!isOwned) {
      return const SizedBox.shrink();
    }
    final AppLocalizations l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: _MessageCard(
        title: l10n.homePlanCreate,
        body: l10n.homePlanCreateBody,
        action: l10n.homePlanCreateAction,
        onAction: () => unawaited(_openCalculator(context, ref)),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.progress,
    required this.week,
    required this.onCalendar,
    required this.onEdit,
    required this.onEnd,
  });

  final ProgramProgress progress;
  final List<ProgramDayProgress> week;

  final VoidCallback onCalendar;

  /// Null when the days of the phase cannot change any more.
  final VoidCallback? onEdit;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ProgramCalendar calendar = progress.calendar;
    final int trainingDays = week
        .where((ProgramDayProgress day) => day.status != ProgramDayStatus.rest)
        .length;
    final int doneDays = week
        .where((ProgramDayProgress day) => day.status == ProgramDayStatus.done)
        .length;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Ends(
                start: Text(
                  localizedProgramTitle(
                    l10n,
                    productId: calendar.productId,
                    fallbackName: l10n.tabProgram,
                  ).toUpperCase(),
                  style: text.labelMedium?.copyWith(color: palette.gold),
                ),
                end: Text(
                  l10n
                      .homePlanTotal(progress.total.done, progress.total.total)
                      .toUpperCase(),
                  style: text.labelSmall,
                ),
              ),
              _Ends(
                start: Text(
                  l10n
                      .homePlanWeek(progress.shownWeek, calendar.weekCount)
                      .toUpperCase(),
                  style: text.headlineMedium?.copyWith(fontSize: 26),
                ),
                end: Text(
                  progress.hasStarted
                      ? l10n.homePlanWeekDone(doneDays, trainingDays)
                      : l10n.homePlanStarts(
                          programDate(context, calendar.startDate),
                        ),
                  style: text.labelMedium?.copyWith(color: palette.gold),
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: l10n.homePlanMenu,
          onSelected: (VoidCallback action) => action(),
          itemBuilder: (BuildContext context) => <PopupMenuEntry<VoidCallback>>[
            PopupMenuItem<VoidCallback>(
              value: onCalendar,
              child: Text(l10n.homePlanCalendar),
            ),
            if (onEdit case final VoidCallback edit)
              PopupMenuItem<VoidCallback>(
                value: edit,
                child: Text(l10n.homePlanEditDays),
              ),
            PopupMenuItem<VoidCallback>(
              value: onEnd,
              child: Text(l10n.homePlanEnd),
            ),
          ],
        ),
      ],
    );
  }
}

/// Two texts at the ends of a line. A long one moves below the other.
class _Ends extends StatelessWidget {
  const _Ends({required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: <Widget>[start, end],
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.gold),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            Text(body),
            PrimaryCtaButton(label: action, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}

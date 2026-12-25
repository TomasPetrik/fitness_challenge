import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/training_program/data/program_tutorial_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_grid.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_tutorial.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_wheel.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_period_fields.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_plan_sheet.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_reset_heading.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the training days are shown.
enum ProgramDaysReason { newPlan, newPhase, change }

/// Shows the training days and returns the calendar with the confirmed ones.
/// Null when the athlete left without confirming.
Future<ProgramCalendar?> showProgramDays(
  BuildContext context, {
  required ProgramCalendar calendar,
  required int week,
  required ProgramDaysReason reason,
  required DateTime now,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<ProgramCalendar>(
      builder: (BuildContext context) => ProgramDaysPage(
        calendar: calendar,
        week: week,
        reason: reason,
        now: now,
      ),
    ),
  );
}

/// Placement of the trainings in the week, always with the default one first.
class ProgramDaysPage extends ConsumerStatefulWidget {
  const ProgramDaysPage({
    required this.calendar,
    required this.week,
    required this.reason,
    required this.now,
    super.key,
  });

  final ProgramCalendar calendar;

  /// First week the days are for.
  final int week;
  final ProgramDaysReason reason;
  final DateTime now;

  @override
  ConsumerState<ProgramDaysPage> createState() => _ProgramDaysPageState();
}

class _ProgramDaysPageState extends ConsumerState<ProgramDaysPage> {
  late ProgramCalendar _calendar = widget.calendar;
  late ProgramWeekLayout _layout =
      widget.calendar.confirmedLayoutOf(widget.week) ??
      const ProgramWeekLayout();

  /// Whole days the wheel has turned. They are already in [_layout].
  var _turnedDays = 0;

  /// How far the trainings are from their days while the wheel turns, from
  /// -0.5 to 0.5 of a day.
  final ValueNotifier<double> _shift = ValueNotifier<double>(0);

  final ScrollController _scroll = ScrollController();

  /// The days with the wheel, which the tutorial draws its own over.
  final GlobalKey _daysKey = GlobalKey();
  final LayerLink _daysLink = LayerLink();
  var _isTeaching = false;

  @override
  void initState() {
    super.initState();
    unawaited(_teachFirstTime());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _shift.dispose();
    super.dispose();
  }

  Future<void> _teachFirstTime() async {
    if (await ref.read(programTutorialStoreProvider).wasSeen() || !mounted) {
      return;
    }
    // The page slides in first.
    final Animation<double>? opening = ModalRoute.of(context)?.animation;
    while (mounted && opening != null && opening.isForwardOrCompleted) {
      if (opening.isCompleted) {
        break;
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) {
      await _teach();
    }
  }

  Future<void> _teach() async {
    if (_isTeaching) {
      return;
    }
    _isTeaching = true;
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && _scroll.hasClients) {
      _scroll.jumpTo(0);
      await WidgetsBinding.instance.endOfFrame;
    }
    final BuildContext? days = _daysKey.currentContext;
    if (days != null && days.mounted) {
      await Scrollable.ensureVisible(
        days,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      await WidgetsBinding.instance.endOfFrame;
    }
    // Left in the meantime, or something else is already on top.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      _isTeaching = false;
      return;
    }
    final ProgramTutorialStore store = ref.read(programTutorialStoreProvider);
    await showProgramDaysTutorial(
      context,
      link: _daysLink,
      calendar: _calendar,
      week: widget.week,
      layout: _layout,
      today: widget.now.weekday,
    );
    _isTeaching = false;
    await store.markSeen();
  }

  void _turn(double days) {
    final int whole = days.round();
    if (whole != _turnedDays) {
      unawaited(HapticFeedback.selectionClick());
      setState(() {
        _layout = _layout.rotated(whole - _turnedDays);
        _turnedDays = whole;
      });
    }
    _shift.value = days - whole;
  }

  /// The start can move only until the plan begins.
  bool get _canChangeStart =>
      widget.reason == ProgramDaysReason.newPlan ||
      widget.calendar.weekAt(widget.now) < 1;

  Future<void> _pickStart() async {
    final DateTime? picked = await pickProgramStart(
      context,
      today: DateUtils.dateOnly(widget.now),
      period: _calendar.period,
      end: _calendar.inputs.endDate,
    );
    if (picked != null && mounted) {
      _changePlan(_calendar.withStart(picked));
    }
  }

  Future<void> _pickEnd() async {
    final DateTime? picked = await pickProgramEnd(
      context,
      period: _calendar.period,
      notBefore: _calendar.dateOf(widget.week, ProgramWeekLayout.length - 1),
    );
    if (picked != null && mounted) {
      _setEnd(picked, isCompetition: _calendar.inputs.endsWithCompetition);
    }
  }

  void _setEnd(DateTime end, {required bool isCompetition}) {
    // From the plan as it was opened, so repeated changes do not add up.
    _changePlan(
      widget.calendar
          .withStart(_calendar.startDate)
          .withEnd(end, isCompetition: isCompetition, fromWeek: widget.week),
    );
  }

  /// The plan with the days as they are on the screen.
  ProgramCalendar get _chosen => _calendar.withLayout(widget.week, _layout);

  /// Another phase has other days, so their placement starts over.
  void _changePlan(ProgramCalendar next) {
    setState(() {
      if (next.phaseOf(widget.week) != _calendar.phaseOf(widget.week)) {
        _layout = const ProgramWeekLayout();
      }
      _calendar = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ProgramPhase phase = _calendar.phaseOf(widget.week);
    final int trainingDays = <int>[
      for (var day = 0; day < ProgramWeekLayout.length; day++) day,
    ].where((int day) => _layout.partsAt(phase, day).isNotEmpty).length;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: l10n.programDaysTitle.toUpperCase(),
        lightTitle: l10n.programDaysTitle,
        showCrest: false,
        showProfile: false,
        actions: <Widget>[
          IconButton(
            tooltip: l10n.programTutorialReplay,
            onPressed: () => unawaited(_teach()),
            icon: const Icon(Icons.info_outline),
          ),
        ],
        onBack: () => Navigator.of(context).pop(),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
                onPressed: () => unawaited(
                  showProgramPlanSheet(
                    context,
                    calendar: _chosen,
                    now: widget.now,
                  ),
                ),
                icon: const Icon(Icons.calendar_month_outlined, size: 20),
                label: Text(l10n.programPlanPreview),
              ),
            ),
            PrimaryCtaButton(
              label: widget.reason == ProgramDaysReason.newPlan
                  ? l10n.programDaysCreate
                  : l10n.programDaysSave,
              onPressed: () => Navigator.of(context).pop(_chosen),
            ),
          ],
        ),
      ),
      body: ListView(
        controller: _scroll,
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 16, 16, 16),
        ),
        children: <Widget>[
          if (widget.reason == ProgramDaysReason.newPhase) ...<Widget>[
            _Notice(
              icon: Icons.info_outline,
              text: programPhaseStart(l10n, phase),
            ),
            const SizedBox(height: 16),
          ],
          ProgramResetHeading(
            title: Text(
              '${programPhaseTitle(l10n, phase)} · '
              '${l10n.programDaysPerWeek(trainingDays)}',
              style: text.titleSmall?.copyWith(color: palette.gold),
            ),
            onReset: _layout.isStandard
                ? null
                : () => setState(() => _layout = const ProgramWeekLayout()),
          ),
          const SizedBox(height: 4),
          CompositedTransformTarget(
            key: _daysKey,
            link: _daysLink,
            child: Column(
              children: <Widget>[
                ProgramDaysGrid(
                  calendar: _calendar,
                  week: widget.week,
                  layout: _layout,
                  today: widget.now.weekday,
                  shift: _shift,
                  onSwap: (int from, int to) =>
                      setState(() => _layout = _layout.swapped(from, to)),
                  onToggleRest: (int position) => setState(
                    () => _layout = _layout.withRestToggled(phase, position),
                  ),
                ),
                const SizedBox(height: programDaysWheelGap),
                // Below the days, so the hand does not cover them.
                ProgramDaysWheel(onTurn: _turn),
              ],
            ),
          ),
          if (_layout.hasLessRecovery(phase)) ...<Widget>[
            const SizedBox(height: 12),
            _Notice(
              icon: Icons.warning_amber_rounded,
              text: l10n.programDaysRecovery,
            ),
          ],
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          ProgramPeriodFields(
            period: _calendar.period,
            validFrom: _canChangeStart
                ? null
                : _calendar.dateOf(widget.week, 0),
            isCompetition: _calendar.inputs.endsWithCompetition,
            onChangeStart: _canChangeStart
                ? () => unawaited(_pickStart())
                : null,
            onChangeEnd: () => unawaited(_pickEnd()),
            onCompetition: (bool isCompetition) =>
                _setEnd(_calendar.endDate, isCompetition: isCompetition),
          ),
          if (!_canChangeStart &&
              _calendar.endDate != widget.calendar.endDate) ...<Widget>[
            const SizedBox(height: 12),
            _Notice(
              icon: Icons.info_outline,
              text: l10n.programDaysRecalculated,
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            l10n.programDaysOverview.toUpperCase(),
            style: text.labelMedium?.copyWith(color: palette.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (final int position in programWeekdayPositions(_calendar))
            _OverviewRow(
              weekday: programWeekday(
                context,
                _calendar.dateOf(widget.week, position),
              ),
              title: programDayTitle(l10n, _layout.partsAt(phase, position)),
              color: programDayColor(
                _layout.partsAt(phase, position),
                _calendar.inputs.level,
                palette,
              ),
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.gold.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: <Widget>[
            Icon(icon, color: palette.gold, size: 20),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({
    required this.weekday,
    required this.title,
    required this.color,
  });

  final String weekday;
  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 44,
            child: Text(weekday, style: Theme.of(context).textTheme.titleSmall),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, right: 10),
            child: Icon(
              Icons.circle,
              size: 10,
              color: color ?? palette.outlineVariant,
            ),
          ),
          Expanded(child: Text(title)),
        ],
      ),
    );
  }
}

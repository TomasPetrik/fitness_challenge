import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks for the first day of a preparation planned for [period].
///
/// A chosen last day, [end], keeps its date, so only days with enough time
/// before it are offered.
Future<DateTime?> pickProgramStart(
  BuildContext context, {
  required DateTime today,
  required ProgramPeriod period,
  required DateTime? end,
}) {
  final DateTime first = end == null
      ? today
      : _latest(today, addDays(end, 1 - ProgramPeriod.maximumDays));
  return showDatePicker(
    context: context,
    initialDate: _latest(first, period.start),
    firstDate: first,
    lastDate: end == null
        ? DateTime(today.year + 1, today.month, today.day)
        : addDays(end, 1 - ProgramPeriod.minimumDays),
    helpText: context.l10n.programDaysStart,
  );
}

/// Asks for the last day of [period]. Only days the plan can be calculated
/// for are offered, none before [notBefore].
Future<DateTime?> pickProgramEnd(
  BuildContext context, {
  required ProgramPeriod period,
  DateTime? notBefore,
}) {
  final DateTime start = period.start;
  final int skipped = notBefore == null ? 0 : daysBetween(start, notBefore);
  final DateTime first = addDays(
    start,
    math.max(ProgramPeriod.minimumDays - 1, skipped),
  );
  return showDatePicker(
    context: context,
    initialDate: _latest(first, period.end),
    firstDate: first,
    lastDate: addDays(start, ProgramPeriod.maximumDays - 1),
    helpText: context.l10n.programDaysEnd,
  );
}

DateTime _latest(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

/// First and last day of the plan, and whether the last one is a competition.
class ProgramPeriodFields extends StatelessWidget {
  const ProgramPeriodFields({
    required this.period,
    required this.isCompetition,
    required this.onChangeStart,
    required this.onChangeEnd,
    required this.onCompetition,
    this.validFrom,
    super.key,
  });

  final ProgramPeriod period;
  final bool isCompetition;

  /// Shown instead of the start in a plan that is already running.
  final DateTime? validFrom;

  /// Null when the start is fixed.
  final VoidCallback? onChangeStart;
  final VoidCallback onChangeEnd;
  final ValueChanged<bool> onCompetition;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String length = l10n.programPeriod(
      period.fullWeeks,
      period.extraDays,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: <Widget>[
        _DateRow(
          icon: Icons.calendar_today_outlined,
          label: validFrom == null
              ? l10n.programDaysStart
              : l10n.programDaysValidFrom,
          date: validFrom ?? period.start,
          tooltip: l10n.programDaysChangeStart,
          onChange: onChangeStart,
        ),
        _DateRow(
          icon: Icons.flag_outlined,
          label: '${l10n.programDaysEnd} · $length',
          date: period.end,
          tooltip: l10n.programDaysChangeEnd,
          onChange: onChangeEnd,
        ),
        MergeSemantics(
          child: Row(
            spacing: 12,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.programCompetition),
                    Text(
                      l10n.programCompetitionHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(value: isCompetition, onChanged: onCompetition),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.icon,
    required this.label,
    required this.date,
    required this.tooltip,
    required this.onChange,
  });

  final IconData icon;
  final String label;
  final DateTime date;
  final String tooltip;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      spacing: 12,
      children: <Widget>[
        Icon(icon, color: AppPalette.of(context).gold),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label.toUpperCase(), style: text.labelSmall),
              Text(programLongDate(context, date), style: text.titleLarge),
            ],
          ),
        ),
        if (onChange != null)
          IconButton.outlined(
            tooltip: tooltip,
            onPressed: onChange,
            icon: const Icon(Icons.edit_calendar_outlined),
          ),
      ],
    );
  }
}

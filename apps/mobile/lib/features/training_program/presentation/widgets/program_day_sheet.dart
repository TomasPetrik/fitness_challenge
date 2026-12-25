import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_day_parts.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Training of one day and the days it can be moved to. Returns the position
/// of the chosen day.
Future<int?> showProgramDaySheet(
  BuildContext context, {
  required ProgramProgress progress,
  required ProgramDayProgress day,
  required ProgramSchedule schedule,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: AppPalette.of(context).surfaceLow,
    builder: (BuildContext context) =>
        _DaySheet(progress: progress, day: day, schedule: schedule),
  );
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({
    required this.progress,
    required this.day,
    required this.schedule,
  });

  final ProgramProgress progress;
  final ProgramDayProgress day;
  final ProgramSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ProgramCalendar calendar = progress.calendar;
    final ProgramPhase phase = calendar.phaseOf(day.week);
    final ProgramWeekLayout layout = calendar.layoutOf(day.week);
    final List<ProgramDayProgress> targets = progress.moveTargets(day);
    bool harms(ProgramDayProgress target) =>
        !layout.hasLessRecovery(phase) &&
        layout.swapped(day.position, target.position).hasLessRecovery(phase);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            programLongDate(context, day.date).toUpperCase(),
            style: text.labelMedium?.copyWith(color: palette.gold),
          ),
          const SizedBox(height: 4),
          Text(
            programDayTitle(l10n, <ProgramPart>[
              for (final ProgramPartProgress part in day.parts) part.part,
            ]),
            style: text.headlineMedium,
          ),
          const SizedBox(height: 12),
          ProgramDayParts(
            day: day,
            schedule: schedule,
            level: calendar.inputs.level,
          ),
          const Divider(height: 32),
          Text(l10n.homePlanMove, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            targets.isEmpty ? l10n.homePlanMoveNone : l10n.homePlanMoveHint,
            style: text.bodySmall,
          ),
          const SizedBox(height: 8),
          for (final ProgramDayProgress target in targets)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.swap_vert),
              title: Text(
                '${programWeekday(context, target.date)} ${target.date.day} – '
                '${programDayTitle(l10n, <ProgramPart>[for (final ProgramPartProgress part in target.parts) part.part])}',
              ),
              trailing: harms(target)
                  ? Icon(Icons.warning_amber_rounded, color: palette.gold)
                  : null,
              onTap: () => Navigator.of(context).pop(target.position),
            ),
          if (targets.any(harms)) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: <Widget>[
                Icon(
                  Icons.warning_amber_rounded,
                  color: palette.gold,
                  size: 18,
                ),
                Expanded(
                  child: Text(l10n.programDaysRecovery, style: text.bodySmall),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

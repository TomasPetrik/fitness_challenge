import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks which lower-body lift, how many sets, and the two rests.
/// Returns null when the athlete cancels.
Future<StrengthPlan?> showStrengthSetupDialog(
  BuildContext context, {
  StrengthPlan? initial,
}) {
  return showDialog<StrengthPlan>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => _StrengthSetupDialog(initial: initial),
  );
}

class _StrengthSetupDialog extends StatefulWidget {
  const _StrengthSetupDialog({this.initial});

  final StrengthPlan? initial;

  @override
  State<_StrengthSetupDialog> createState() => _StrengthSetupDialogState();
}

class _StrengthSetupDialogState extends State<_StrengthSetupDialog> {
  late StandardMove _third;
  late int _sets;
  late Duration _setRest;
  late Duration _exerciseRest;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial ?? StrengthPlan.standard();
    _third = initial.third;
    _sets = initial.sets;
    _setRest = initial.setRest;
    _exerciseRest = initial.exerciseRest;
  }

  StrengthPlan _plan() {
    return StrengthPlan(
      third: _third,
      sets: _sets,
      setLength: StrengthPlan.defaultSetLength,
      setRest: _setRest,
      exerciseRest: _exerciseRest,
      program: widget.initial?.program,
    );
  }

  Duration _step(Duration current, int direction) {
    return const AdvancedTimer()
        .changeWork(current + AdvancedTimer.step * direction)
        .work;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final plan = _plan();
    final accent = protocolMarkColor(TrainingKind.strength, palette);
    final height = MediaQuery.sizeOf(context).height;
    return Dialog(
      backgroundColor: palette.surfaceLow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: height * 0.86),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.strengthSetupTitle.toUpperCase(),
                        style: _titleStyle(palette.onSurface),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timerClock(plan.length),
                      textAlign: TextAlign.end,
                      style: _titleStyle(palette.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _LiftLine(
                  title: standardMoveTitle(l10n, StandardMove.strengthChin),
                  reps: l10n.strengthReps,
                ),
                _LiftLine(
                  title: standardMoveTitle(l10n, StandardMove.strengthDip),
                  reps: l10n.strengthReps,
                ),
                for (final move in const <StandardMove>[
                  StandardMove.strengthDeadlift,
                  StandardMove.strengthSquat,
                ])
                  _LiftLine(
                    title: standardMoveTitle(l10n, move),
                    reps: l10n.strengthReps,
                    move: move,
                    selected: move == _third,
                    color: accent,
                    onTap: () => setState(() => _third = move),
                  ),
                _StepRow(
                  label: '${l10n.strengthSets} $_sets',
                  onDecrease: _sets > AdvancedTimer.minimumRounds
                      ? () => setState(
                          () => _sets = const AdvancedTimer()
                              .changeRounds(_sets - 1)
                              .rounds,
                        )
                      : null,
                  onIncrease: _sets < AdvancedTimer.maximumRounds
                      ? () => setState(
                          () => _sets = const AdvancedTimer()
                              .changeRounds(_sets + 1)
                              .rounds,
                        )
                      : null,
                ),
                _StepRow(
                  label: '${l10n.restBetweenSets} ${timerClock(_setRest)}',
                  onDecrease: _setRest > AdvancedTimer.minimumSpan
                      ? () => setState(() => _setRest = _step(_setRest, -1))
                      : null,
                  onIncrease: _setRest < AdvancedTimer.maximumSpan
                      ? () => setState(() => _setRest = _step(_setRest, 1))
                      : null,
                ),
                _StepRow(
                  label:
                      '${l10n.breakBetweenExercises} ${timerClock(_exerciseRest)}',
                  onDecrease: _exerciseRest > AdvancedTimer.minimumSpan
                      ? () => setState(
                          () => _exerciseRest = _step(_exerciseRest, -1),
                        )
                      : null,
                  onIncrease: _exerciseRest < AdvancedTimer.maximumSpan
                      ? () => setState(
                          () => _exerciseRest = _step(_exerciseRest, 1),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel.toUpperCase()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(plan),
                        child: Text(l10n.emomSet.toUpperCase()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LiftLine extends StatelessWidget {
  const _LiftLine({
    required this.title,
    required this.reps,
    this.move,
    this.selected = false,
    this.color,
    this.onTap,
  });

  final String title;
  final String reps;
  final StandardMove? move;
  final bool selected;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final choice = onTap != null;
    final mark = color ?? palette.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected ? mark : palette.outlineVariant,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  if (choice) ...<Widget>[
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 20,
                      color: selected ? mark : palette.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    ExerciseFigure(
                      color: selected ? mark : palette.onSurfaceVariant,
                      moves: <StandardMove>[move!],
                      width: 44,
                      height: 48,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    reps.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        IconButton(onPressed: onDecrease, icon: const Icon(Icons.remove)),
        IconButton(onPressed: onIncrease, icon: const Icon(Icons.add)),
      ],
    );
  }
}

TextStyle _titleStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 22,
    height: 26 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    color: color,
  );
}

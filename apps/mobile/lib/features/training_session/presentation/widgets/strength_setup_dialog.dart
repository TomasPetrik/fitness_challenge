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

  int _changedSets(int direction) {
    return const AdvancedTimer().changeRounds(_sets + direction).rounds;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final StrengthPlan plan = _plan();
    final double height = MediaQuery.sizeOf(context).height;
    return Dialog(
      backgroundColor: palette.surfaceLow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: height * 0.86),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.strengthSetupTitle.toUpperCase(),
                      style: _titleStyle(palette.onSurface),
                    ),
                  ),
                  Text(
                    timerClock(plan.length),
                    style: _titleStyle(palette.gold),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: <Widget>[
                      _Panel(children: _lifts(l10n)),
                      _Panel(children: _steps(l10n)),
                    ],
                  ),
                ),
              ),
              Row(
                spacing: 12,
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel.toUpperCase()),
                    ),
                  ),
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
    );
  }

  List<Widget> _lifts(AppLocalizations l10n) {
    final String volume = '$_sets × ${l10n.strengthReps}';
    return <Widget>[
      _LiftRow(move: StandardMove.strengthChin, volume: volume),
      _LiftRow(move: StandardMove.strengthDip, volume: volume),
      _LiftRow(move: _third, volume: volume),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: <Widget>[
              for (final StandardMove move in const <StandardMove>[
                StandardMove.strengthDeadlift,
                StandardMove.strengthSquat,
              ])
                Expanded(
                  child: _LiftChoice(
                    label: standardMoveTitle(l10n, move),
                    isSelected: move == _third,
                    onTap: () => setState(() => _third = move),
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _steps(AppLocalizations l10n) {
    return <Widget>[
      _StepRow(
        label: l10n.strengthSets,
        value: '$_sets',
        onDecrease: _sets > AdvancedTimer.minimumRounds
            ? () => setState(() => _sets = _changedSets(-1))
            : null,
        onIncrease: _sets < AdvancedTimer.maximumRounds
            ? () => setState(() => _sets = _changedSets(1))
            : null,
      ),
      _StepRow(
        label: l10n.restBetweenSets,
        value: timerClock(_setRest),
        onDecrease: _setRest > AdvancedTimer.minimumSpan
            ? () => setState(() => _setRest = _step(_setRest, -1))
            : null,
        onIncrease: _setRest < AdvancedTimer.maximumSpan
            ? () => setState(() => _setRest = _step(_setRest, 1))
            : null,
      ),
      _StepRow(
        label: l10n.breakBetweenExercises,
        value: timerClock(_exerciseRest),
        onDecrease: _exerciseRest > AdvancedTimer.minimumSpan
            ? () => setState(() => _exerciseRest = _step(_exerciseRest, -1))
            : null,
        onIncrease: _exerciseRest < AdvancedTimer.maximumSpan
            ? () => setState(() => _exerciseRest = _step(_exerciseRest, 1))
            : null,
      ),
    ];
  }
}

/// Rows that belong together, with a line between them.
class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final (int index, Widget child) in children.indexed) ...[
              if (index > 0) Divider(height: 1, color: palette.outlineVariant),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

class _LiftRow extends StatelessWidget {
  const _LiftRow({required this.move, required this.volume});

  final StandardMove move;

  /// Sets and repetitions, the same for every lift.
  final String volume;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        spacing: 12,
        children: <Widget>[
          ExerciseFigure(
            // A figure loads its clip once, so another lift needs a new one.
            key: ValueKey<StandardMove>(move),
            color: protocolMarkColor(TrainingKind.strength, palette),
            moves: <StandardMove>[move],
            width: 56,
            height: 72,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Text(
                  standardMoveTitle(context.l10n, move),
                  style: text.titleMedium,
                ),
                Text(
                  volume,
                  style: text.bodySmall?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiftChoice extends StatelessWidget {
  const _LiftChoice({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color mark = protocolMarkColor(TrainingKind.strength, palette);
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? mark.withValues(alpha: 0.16) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isSelected ? mark : palette.outlineVariant,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? palette.onSurface
                        : palette.onSurfaceVariant,
                  ),
                ),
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
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double valueWidth = scaler.scale(48);
    final Widget name = Text(label, style: text.bodyMedium);
    final List<Widget> stepper = <Widget>[
      IconButton(onPressed: onDecrease, icon: const Icon(Icons.remove)),
      SizedBox(
        width: valueWidth,
        child: Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          style: text.titleMedium?.copyWith(
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ),
      IconButton(onPressed: onIncrease, icon: const Icon(Icons.add)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Large text on a narrow phone would break the name inside a word.
          final double nameWidth =
              constraints.maxWidth - 2 * kMinInteractiveDimension - valueWidth;
          if (nameWidth >= scaler.scale(84)) {
            return Row(
              children: <Widget>[
                Expanded(child: name),
                ...stepper,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(padding: const EdgeInsets.only(top: 8), child: name),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: stepper,
              ),
            ],
          );
        },
      ),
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

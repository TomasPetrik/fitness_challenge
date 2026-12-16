import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_warmup.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Warmup prescription before the working sets on one strength lift.
/// Returns the confirmed planned load in kilograms, or null when cancelled.
Future<double?> showStrengthWarmupDialog(
  BuildContext context, {
  required StandardMove move,
  required double? initialPlannedKg,
}) {
  return showDialog<double>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => _StrengthWarmupDialog(
      move: move,
      initialPlannedKg: initialPlannedKg,
    ),
  );
}

class _StrengthWarmupDialog extends ConsumerStatefulWidget {
  const _StrengthWarmupDialog({
    required this.move,
    required this.initialPlannedKg,
  });

  final StandardMove move;
  final double? initialPlannedKg;

  @override
  ConsumerState<_StrengthWarmupDialog> createState() =>
      _StrengthWarmupDialogState();
}

class _StrengthWarmupDialogState extends ConsumerState<_StrengthWarmupDialog> {
  late final TextEditingController _planned;

  @override
  void initState() {
    super.initState();
    _planned = TextEditingController(text: _initialText());
  }

  String _initialText() {
    final kg = widget.initialPlannedKg;
    if (kg == null || kg <= 0) {
      return '';
    }
    final system = ref.read(measurementSystemProvider);
    return '${BodyWeight.display(kg.round(), system)}';
  }

  @override
  void dispose() {
    _planned.dispose();
    super.dispose();
  }

  double? _plannedKg(MeasurementSystem system) {
    final trimmed = _planned.text.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) {
      return 0;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return null;
    }
    if (system == MeasurementSystem.metric) {
      return parsed;
    }
    return parsed / BodyWeight.poundsPerKilogram;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final accent = protocolMarkColor(TrainingKind.strength, palette);
    final system = ref.watch(measurementSystemProvider);
    final unit = BodyWeight.unit(system);
    final plannedKg = _plannedKg(system) ?? 0;
    final sets = strengthWarmupSets(widget.move, plannedKg);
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
                Text(
                  l10n.strengthWarmupTitle.toUpperCase(),
                  style: _titleStyle(palette.onSurface),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    ExerciseFigure(
                      color: accent,
                      moves: <StandardMove>[widget.move],
                      width: 48,
                      height: 52,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        standardMoveTitle(l10n, widget.move),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.strengthWarmupIntro),
                const SizedBox(height: 8),
                Text(
                  l10n.strengthWarmupRestHint,
                  style: TextStyle(color: palette.onSurfaceVariant, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Text(l10n.strengthWarmupPlannedLoad(unit)),
                const SizedBox(height: 4),
                Text(
                  l10n.strengthWarmupPlannedHint,
                  style: TextStyle(color: palette.onSurfaceVariant, fontSize: 13),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _planned,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    suffixText: unit,
                    filled: true,
                    fillColor: palette.surface,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                for (var index = 0; index < sets.length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(height: 6),
                  _WarmupRow(
                    label: _setLabel(l10n, sets[index], system),
                    accent: accent,
                    palette: palette,
                  ),
                ],
                const SizedBox(height: 16),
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
                        onPressed: _plannedKg(system) == null
                            ? null
                            : () => Navigator.of(context).pop(plannedKg),
                        child: Text(l10n.strengthWarmupStart.toUpperCase()),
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

  String _setLabel(
    AppLocalizations l10n,
    StrengthWarmupSet set,
    MeasurementSystem system,
  ) {
    if (set.bodyweightOnly) {
      return l10n.strengthWarmupSetEmpty(set.repetitions);
    }
    final kg = set.addedLoadKg!;
    final shown = BodyWeight.display(kg, system);
    final unit = BodyWeight.unit(system);
    return l10n.strengthWarmupSetWeighted(
      set.repetitions,
      '$shown $unit',
    );
  }
}

class _WarmupRow extends StatelessWidget {
  const _WarmupRow({
    required this.label,
    required this.accent,
    required this.palette,
  });

  final String label;
  final Color accent;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            Icon(Icons.fitness_center, size: 18, color: accent),
            const SizedBox(width: 10),
            Expanded(child: Text(label)),
          ],
        ),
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
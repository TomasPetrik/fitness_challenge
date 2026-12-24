import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_warmup.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/set_rep_box.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Optional warmup card between the session buttons and the heart-rate chart.
class StrengthWarmupCard extends ConsumerStatefulWidget {
  const StrengthWarmupCard({
    required this.move,
    required this.initialPlannedKg,
    required this.onPlannedKg,
    required this.onClose,
    super.key,
  });

  final StandardMove move;
  final double? initialPlannedKg;

  /// Planned working load in kilograms, including 0 for an empty field.
  final ValueChanged<double> onPlannedKg;
  final VoidCallback onClose;

  @override
  ConsumerState<StrengthWarmupCard> createState() => _StrengthWarmupCardState();
}

class _StrengthWarmupCardState extends ConsumerState<StrengthWarmupCard> {
  late final TextEditingController _planned;

  var _filled = false;

  @override
  void initState() {
    super.initState();
    _planned = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_filled) {
      _filled = true;
      _planned.text = _initialText();
    }
  }

  String _initialText() {
    final kg = widget.initialPlannedKg;
    if (kg == null || kg <= 0) {
      return '';
    }
    final system = ref.read(measurementSystemProvider);
    if (system == MeasurementSystem.metric) {
      // Program loads use plates of 1.25 kg.
      return NumberFormat(
        '0.##',
        Localizations.localeOf(context).toLanguageTag(),
      ).format(kg);
    }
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

  void _publish(MeasurementSystem system) {
    final kg = _plannedKg(system);
    if (kg == null) {
      return;
    }
    widget.onPlannedKg(kg);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final system = ref.watch(measurementSystemProvider);
    final unit = BodyWeight.unit(system);
    final plannedKg = _plannedKg(system) ?? 0;
    final sets = strengthWarmupSets(widget.move, plannedKg);

    final BorderSide fieldBorder = BorderSide(color: palette.outlineVariant);
    return Material(
      color: palette.surfaceLow,
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.strengthWarmupTitle.toUpperCase(),
                    style: _titleStyle(palette.onSurface),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: widget.onClose,
                  icon: Icon(Icons.close, color: palette.onSurface),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.strengthWarmupRestHint,
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 13,
                      height: 18 / 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _planned,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onTap: () =>
                        selectEntireField(_planned, alive: () => mounted),
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.strengthWarmupPlannedLoad(unit),
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      suffixText: unit,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: fieldBorder,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: fieldBorder,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: palette.amber),
                      ),
                    ),
                    onChanged: (_) {
                      _publish(system);
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 14),
                  for (var index = 0; index < sets.length; index++) ...<Widget>[
                    if (index > 0) const SizedBox(height: 4),
                    _WarmupRow(
                      number: index + 1,
                      label: _setLabel(l10n, sets[index], system),
                      palette: palette,
                    ),
                  ],
                ],
              ),
            ),
          ],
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
    return l10n.strengthWarmupSetWeighted(set.repetitions, '$shown $unit');
  }
}

class _WarmupRow extends StatelessWidget {
  const _WarmupRow({
    required this.number,
    required this.label,
    required this.palette,
  });

  final int number;
  final String label;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.amber,
              borderRadius: BorderRadius.circular(6),
            ),
            child: SizedBox(
              width: 22,
              height: 22,
              child: Center(
                child: Text(
                  '$number',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 12,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: palette.onAmber,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 16,
                height: 22 / 16,
                fontWeight: FontWeight.w600,
                color: palette.onSurface,
              ),
            ),
          ),
          Icon(Icons.fitness_center, size: 16, color: palette.amber),
        ],
      ),
    );
  }
}

TextStyle _titleStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    color: color,
  );
}

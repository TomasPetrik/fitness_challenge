import 'package:fitness_challenge/app/keyboard_dismiss.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Weight and the repetitions of every set, one card per lift.
class ExerciseWeightsForm extends ConsumerStatefulWidget {
  const ExerciseWeightsForm({
    required this.labels,
    required this.sets,
    required this.onSave,
    this.initialWeights = const <String>[],
    this.initialSetReps = const <List<int?>>[],
    super.key,
  });

  final List<String> labels;
  final int sets;
  final List<String> initialWeights;
  final List<List<int?>> initialSetReps;
  final Future<void> Function(List<String> weights, List<List<int?>> setReps)
  onSave;

  @override
  ConsumerState<ExerciseWeightsForm> createState() =>
      _ExerciseWeightsFormState();
}

class _ExerciseWeightsFormState extends ConsumerState<ExerciseWeightsForm> {
  late final List<TextEditingController> _weights;
  late final List<List<TextEditingController>> _reps;

  /// Set that is still copying into the others. `-1` after a later edit stays
  /// on that set alone. Null until the first digit, and again once every set
  /// is empty.
  late final List<int?> _repSeed;
  var _saving = false;
  var _saved = false;

  @override
  void initState() {
    super.initState();
    final system = ref.read(measurementSystemProvider);
    _weights = List<TextEditingController>.generate(widget.labels.length, (
      int lift,
    ) {
      final stored = lift < widget.initialWeights.length
          ? widget.initialWeights[lift]
          : '';
      return TextEditingController(text: _editableWeight(stored, system));
    });
    _reps = <List<TextEditingController>>[
      for (var lift = 0; lift < widget.labels.length; lift++)
        List<TextEditingController>.generate(widget.sets, (int set) {
          final rows = widget.initialSetReps;
          final reps = lift < rows.length && set < rows[lift].length
              ? rows[lift][set]
              : null;
          return TextEditingController(text: reps == null ? '' : '$reps');
        }),
    ];
    _repSeed = List<int?>.generate(widget.labels.length, (int lift) {
      final rows = widget.initialSetReps;
      if (lift >= rows.length) {
        return null;
      }
      final started = rows[lift]
          .take(widget.sets)
          .any((int? reps) => reps != null);
      return started ? -1 : null;
    });
  }

  @override
  void deactivate() {
    // The number pad survives a focused field leaving the tree.
    dismissKeyboard();
    super.deactivate();
  }

  @override
  void dispose() {
    for (final field in _weights) {
      field.dispose();
    }
    for (final sets in _reps) {
      for (final field in sets) {
        field.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String unit = BodyWeight.unit(ref.watch(measurementSystemProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.weightsTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.weightsHint),
        const SizedBox(height: 12),
        for (var lift = 0; lift < widget.labels.length; lift++) ...<Widget>[
          if (lift > 0) const SizedBox(height: 10),
          _LiftCard(
            label: widget.labels[lift],
            weight: _weights[lift],
            unit: unit,
            reps: _reps[lift],
            mark: l10n.setRepsMark,
            onWeightChanged: _dirty,
            onSetChanged: (int index) => _onSetChanged(lift, index),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saving ? null : () => _save(),
          child: Text(_saved ? l10n.saved : l10n.saveWeights),
        ),
      ],
    );
  }

  void _dirty() {
    if (_saved) {
      setState(() => _saved = false);
    }
  }

  void _onSetChanged(int lift, int index) {
    final fields = _reps[lift];
    final source = _repSeed[lift];
    if (source != -1 && (source == null || source == index)) {
      final value = fields[index].text;
      for (var i = 0; i < fields.length; i++) {
        if (i != index && fields[i].text != value) {
          fields[i].text = value;
        }
      }
      _repSeed[lift] = value.isEmpty ? null : index;
    } else {
      _repSeed[lift] = -1;
    }
    if (fields.every((TextEditingController field) => field.text.isEmpty)) {
      _repSeed[lift] = null;
    }
    _dirty();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final MeasurementSystem system = ref.read(measurementSystemProvider);
      await widget.onSave(
        <String>[
          for (final field in _weights) BodyWeight.stamp(field.text, system),
        ],
        <List<int?>>[
          for (final sets in _reps)
            <int?>[for (final field in sets) int.tryParse(field.text)],
        ],
      );
      if (mounted) {
        setState(() => _saved = true);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}

/// Read-only lift: the weight and one mark for each set.
class StrengthLiftSummary extends StatelessWidget {
  const StrengthLiftSummary({
    required this.label,
    required this.weight,
    required this.reps,
    super.key,
  });

  final String label;
  final String weight;
  final List<int?> reps;

  @override
  Widget build(BuildContext context) {
    return _LiftFrame(
      label: label,
      trailing: weight.isEmpty
          ? null
          : Text(weight, style: _weightStyle(context)),
      sets: <Widget>[
        for (var index = 0; index < reps.length; index++)
          _SetMark(
            number: index + 1,
            reps: reps[index],
            mark: index == 0 ? context.l10n.setRepsMark : null,
          ),
      ],
    );
  }
}

class _LiftCard extends StatelessWidget {
  const _LiftCard({
    required this.label,
    required this.weight,
    required this.unit,
    required this.reps,
    required this.mark,
    required this.onWeightChanged,
    required this.onSetChanged,
  });

  final String label;
  final TextEditingController weight;
  final String unit;
  final List<TextEditingController> reps;
  final String mark;
  final VoidCallback onWeightChanged;
  final ValueChanged<int> onSetChanged;

  @override
  Widget build(BuildContext context) {
    return _LiftFrame(
      label: label,
      trailing: SizedBox(
        width: 84,
        child: TextField(
          controller: weight,
          textAlign: TextAlign.end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => dismissKeyboard(),
          style: _weightStyle(context),
          decoration: InputDecoration(
            isDense: true,
            hintText: unit,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
          ),
          onChanged: (_) => onWeightChanged(),
        ),
      ),
      sets: <Widget>[
        for (var index = 0; index < reps.length; index++)
          _RepField(
            number: index + 1,
            controller: reps[index],
            mark: index == 0 ? mark : null,
            onChanged: () => onSetChanged(index),
          ),
      ],
    );
  }
}

class _LiftFrame extends StatelessWidget {
  const _LiftFrame({required this.label, required this.sets, this.trailing});

  final String label;
  final Widget? trailing;
  final List<Widget> sets;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 16,
                      height: 22 / 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.32,
                      fontVariations: const <FontVariation>[
                        FontVariation('wght', 600),
                      ],
                      color: palette.onSurface,
                    ),
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
            if (sets.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: sets),
            ],
          ],
        ),
      ),
    );
  }
}

class _RepField extends StatefulWidget {
  const _RepField({
    required this.number,
    required this.controller,
    required this.onChanged,
    this.mark,
  });

  final int number;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? mark;

  @override
  State<_RepField> createState() => _RepFieldState();
}

class _RepFieldState extends State<_RepField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(_RepField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reps = int.tryParse(widget.controller.text);
    return _SetColumn(
      reps: reps,
      number: '${widget.number}',
      mark: widget.mark,
      field: SizedBox(
        width: 40,
        child: TextField(
          controller: widget.controller,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onTapOutside: (_) => dismissKeyboard(),
          onSubmitted: (_) => dismissKeyboard(),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: _repStyle(context),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppPalette.of(context).surface,
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(6)),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (_) => widget.onChanged(),
        ),
      ),
    );
  }
}

class _SetMark extends StatelessWidget {
  const _SetMark({required this.number, required this.reps, this.mark});

  final int number;
  final int? reps;
  final String? mark;

  @override
  Widget build(BuildContext context) {
    return _SetColumn(
      reps: reps,
      number: '$number',
      mark: mark,
      field: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface,
          borderRadius: BorderRadius.circular(6),
        ),
        child: SizedBox(
          width: 40,
          height: 32,
          child: Center(
            child: Text(
              reps == null ? '–' : '$reps',
              style: _repStyle(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _SetColumn extends StatelessWidget {
  const _SetColumn({
    required this.reps,
    required this.number,
    required this.field,
    this.mark,
  });

  final int? reps;
  final String number;
  final Widget field;
  final String? mark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        _SetBar(reps: reps),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (mark != null) ...<Widget>[
              Text(mark!, style: _indexStyle(context)),
              const SizedBox(width: 6),
            ],
            field,
          ],
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: 40,
          child: Text(
            number,
            textAlign: TextAlign.center,
            style: _indexStyle(context),
          ),
        ),
      ],
    );
  }
}

class _SetBar extends StatelessWidget {
  const _SetBar({required this.reps});

  final int? reps;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final filled = ((reps ?? 0).clamp(0, 12)) / 12;
    return SizedBox(
      width: 40,
      height: 28,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: filled == 0
                ? palette.surfaceHighest
                : protocolMarkColor(TrainingKind.strength, palette),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
          child: SizedBox(width: 40, height: 4 + (filled * 24)),
        ),
      ),
    );
  }
}

/// Drops a trailing unit so the field shows the number the athlete typed.
String _editableWeight(String stored, MeasurementSystem system) {
  final trimmed = stored.trim();
  final suffix = ' ${BodyWeight.unit(system)}';
  if (trimmed.endsWith(suffix)) {
    return trimmed.substring(0, trimmed.length - suffix.length);
  }
  return trimmed;
}

TextStyle _weightStyle(BuildContext context) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppPalette.of(context).onSurface,
  );
}

TextStyle _repStyle(BuildContext context) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 16,
    height: 1,
    fontWeight: FontWeight.w600,
    color: AppPalette.of(context).onSurface,
  );
}

TextStyle _indexStyle(BuildContext context) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10,
    height: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: AppPalette.of(context).onSurfaceVariant,
  );
}

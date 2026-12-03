import 'package:fitness_challenge/app/keyboard_dismiss.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One repetition count for each exercise, written after an EMOM session.
class ExerciseRepsForm extends StatefulWidget {
  const ExerciseRepsForm({
    required this.exerciseCount,
    required this.onSave,
    this.labels = const <String>[],
    this.initialReps = const <int?>[],
    super.key,
  });

  final int exerciseCount;

  /// Exercise names, in the same order as the fields. Missing names use the
  /// generic exercise number.
  final List<String> labels;

  /// Values already stored for this session. A null entry stays blank.
  final List<int?> initialReps;
  final Future<void> Function(List<int?> reps) onSave;

  @override
  State<ExerciseRepsForm> createState() => _ExerciseRepsFormState();
}

class _ExerciseRepsFormState extends State<ExerciseRepsForm> {
  late final List<TextEditingController> _fields;
  var _saving = false;
  var _saved = false;

  @override
  void initState() {
    super.initState();
    _fields = List<TextEditingController>.generate(widget.exerciseCount, (
      int index,
    ) {
      final reps = index < widget.initialReps.length
          ? widget.initialReps[index]
          : null;
      return TextEditingController(text: reps == null ? '' : '$reps');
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
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          context.l10n.repetitions,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(context.l10n.repetitionsHint),
        const SizedBox(height: 8),
        for (var index = 0; index < _fields.length; index++)
          TextField(
            controller: _fields[index],
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onTapOutside: (_) => dismissKeyboard(),
            onSubmitted: (_) => dismissKeyboard(),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(labelText: _label(context, index)),
            onChanged: (_) {
              if (_saved) {
                setState(() => _saved = false);
              }
            },
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saving ? null : () => _save(),
          child: Text(
            _saved ? context.l10n.saved : context.l10n.saveRepetitions,
          ),
        ),
      ],
    );
  }

  String _label(BuildContext context, int index) {
    if (index < widget.labels.length && widget.labels[index].isNotEmpty) {
      return widget.labels[index];
    }
    return context.l10n.exerciseNumber(index + 1);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onSave(<int?>[
        for (final field in _fields) int.tryParse(field.text),
      ]);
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

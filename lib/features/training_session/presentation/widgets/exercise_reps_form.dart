import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One repetition count for each exercise, written after an EMOM session.
class ExerciseRepsForm extends StatefulWidget {
  const ExerciseRepsForm({
    required this.exerciseCount,
    required this.onSave,
    super.key,
  });

  final int exerciseCount;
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
    _fields = List<TextEditingController>.generate(
      widget.exerciseCount,
      (_) => TextEditingController(),
    );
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
        Text('Repetitions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text('Write how many repetitions you did in each exercise.'),
        const SizedBox(height: 8),
        for (var index = 0; index < _fields.length; index++)
          TextField(
            controller: _fields[index],
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(labelText: 'Exercise ${index + 1}'),
            onChanged: (_) {
              if (_saved) {
                setState(() => _saved = false);
              }
            },
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saving ? null : () => _save(),
          child: Text(_saved ? 'Saved' : 'Save repetitions'),
        ),
      ],
    );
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

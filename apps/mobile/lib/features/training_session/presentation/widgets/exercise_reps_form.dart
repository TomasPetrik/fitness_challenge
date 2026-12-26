import 'package:fitness_challenge/app/keyboard_dismiss.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/set_rep_box.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Repetitions written after an EMOM.
///
/// Each exercise has one field per minute. The first minute that is filled
/// copies into the others. A later edit of a different minute stays there.
/// One minute keeps the single field.
class ExerciseRepsForm extends StatefulWidget {
  const ExerciseRepsForm({
    required this.exerciseCount,
    required this.onSave,
    this.labels = const <String>[],
    this.rounds = const <int>[],
    this.initialReps = const <int?>[],
    this.initialSetReps = const <List<int?>>[],
    this.showHeader = true,
    this.hint,
    super.key,
  });

  final int exerciseCount;

  /// Exercise names, in the same order as the fields. Missing names use the
  /// generic exercise number.
  final List<String> labels;

  /// Minutes of each exercise. A missing or empty count is one field.
  final List<int> rounds;

  /// One count per exercise, from a session saved before each minute had
  /// its own field. It fills every minute of that exercise.
  final List<int?> initialReps;

  /// Per-minute counts already stored. A row wins over [initialReps].
  final List<List<int?>> initialSetReps;

  /// One row per exercise, one value per minute. A blank minute is null.
  final Future<void> Function(List<List<int?>> minutes) onSave;

  /// When false, title and hint are omitted (e.g. inside a dialog).
  final bool showHeader;

  /// Replaces the line about EMOM minutes under the title.
  final String? hint;

  @override
  State<ExerciseRepsForm> createState() => _ExerciseRepsFormState();
}

class _ExerciseRepsFormState extends State<ExerciseRepsForm> {
  late final List<List<TextEditingController>> _fields;

  /// Minute that is still copying into the others. `-1` after a later edit
  /// stays on that minute alone. Null until the first digit, and again once
  /// every minute of the exercise is empty.
  late final List<int?> _seed;
  var _saving = false;
  var _saved = false;

  @override
  void initState() {
    super.initState();
    _fields = <List<TextEditingController>>[
      for (var exercise = 0; exercise < widget.exerciseCount; exercise++)
        List<TextEditingController>.generate(_roundsOf(exercise), (int minute) {
          final int? reps = _stored(exercise, minute);
          return TextEditingController(text: reps == null ? '' : '$reps');
        }),
    ];
    _seed = List<int?>.generate(widget.exerciseCount, (int exercise) {
      final bool started = _fields[exercise].any(
        (TextEditingController field) => field.text.isNotEmpty,
      );
      return started ? -1 : null;
    });
  }

  int _roundsOf(int exercise) {
    if (exercise < widget.rounds.length && widget.rounds[exercise] > 0) {
      return widget.rounds[exercise];
    }
    return 1;
  }

  int? _stored(int exercise, int minute) {
    final List<List<int?>> rows = widget.initialSetReps;
    if (exercise < rows.length && rows[exercise].isNotEmpty) {
      if (minute < rows[exercise].length) {
        return rows[exercise][minute];
      }
      return null;
    }
    if (exercise < widget.initialReps.length) {
      return widget.initialReps[exercise];
    }
    return null;
  }

  bool get _perMinute {
    for (var exercise = 0; exercise < widget.exerciseCount; exercise++) {
      if (_roundsOf(exercise) > 1) {
        return true;
      }
    }
    return false;
  }

  @override
  void deactivate() {
    // The number pad survives a focused field leaving the tree.
    dismissKeyboard();
    super.deactivate();
  }

  @override
  void dispose() {
    for (final List<TextEditingController> minutes in _fields) {
      for (final TextEditingController field in minutes) {
        field.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool perMinute = _perMinute;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.showHeader) ...<Widget>[
          Text(
            context.l10n.repetitions,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(widget.hint ?? context.l10n.repetitionsHint),
          SizedBox(height: perMinute ? 12 : 8),
        ],
        if (perMinute)
          for (var index = 0; index < _fields.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(height: 10),
            _MinuteCard(
              label: _label(context, index),
              reps: _fields[index],
              mark: context.l10n.setRepsMark,
              onChanged: (int minute) => _onMinuteChanged(index, minute),
            ),
          ]
        else
          for (var index = 0; index < _fields.length; index++)
            TextField(
              controller: _fields[index].first,
              keyboardType: TextInputType.number,
              onTap: () => selectEntireField(
                _fields[index].first,
                alive: () => mounted,
              ),
              textInputAction: TextInputAction.done,
              onTapOutside: (_) => dismissKeyboard(),
              onSubmitted: (_) => dismissKeyboard(),
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(labelText: _label(context, index)),
              onChanged: (_) => _onMinuteChanged(index, 0),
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

  void _onMinuteChanged(int exercise, int minute) {
    _seed[exercise] = applyRepSeed(
      fields: _fields[exercise],
      index: minute,
      seed: _seed[exercise],
    );
    if (_saved) {
      setState(() => _saved = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onSave(<List<int?>>[
        for (final List<TextEditingController> minutes in _fields)
          <int?>[
            for (final TextEditingController field in minutes)
              int.tryParse(field.text),
          ],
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

class _MinuteCard extends StatelessWidget {
  const _MinuteCard({
    required this.label,
    required this.reps,
    required this.mark,
    required this.onChanged,
  });

  final String label;
  final List<TextEditingController> reps;
  final String mark;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color bar = protocolMarkColor(TrainingKind.emom, palette);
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
            Text(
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
            const SizedBox(height: 10),
            Text(
              mark,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 10,
                height: 1,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: palette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (var index = 0; index < reps.length; index++)
                  SetRepBox(
                    number: index + 1,
                    controller: reps[index],
                    barColor: bar,
                    onChanged: () => onChanged(index),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:fitness_challenge/app/keyboard_dismiss.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies [index] into the other fields while that field is still the seed.
///
/// The first field that receives a value fills the rest. Editing a different
/// field stops the copy, and that change stays in its own field. Clearing
/// every field starts the copy again. Returns the next seed: the source
/// index, null when the row is empty, or -1 once the fields are independent.
int? applyRepSeed({
  required List<TextEditingController> fields,
  required int index,
  required int? seed,
}) {
  var next = seed;
  if (next != -1 && (next == null || next == index)) {
    final String value = fields[index].text;
    for (var i = 0; i < fields.length; i++) {
      if (i != index && fields[i].text != value) {
        fields[i].text = value;
      }
    }
    next = value.isEmpty ? null : index;
  } else {
    next = -1;
  }
  if (fields.every((TextEditingController field) => field.text.isEmpty)) {
    return null;
  }
  return next;
}

/// Marks the whole value after a tap, so the next digit replaces it.
///
/// The tap first drops the caret inside the number. The selection is set
/// again on the next frame, after that caret placement.
void selectEntireField(
  TextEditingController controller, {
  bool Function()? alive,
}) {
  void select() {
    if (alive != null && !alive()) {
      return;
    }
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  select();
  WidgetsBinding.instance.addPostFrameCallback((_) => select());
}

/// One repetition box, with a fill bar and the set number under it.
class SetRepBox extends StatefulWidget {
  const SetRepBox({
    required this.number,
    required this.controller,
    required this.onChanged,
    required this.barColor,
    this.mark,
    super.key,
  });

  final int number;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final Color barColor;
  final String? mark;

  @override
  State<SetRepBox> createState() => _SetRepBoxState();
}

class _SetRepBoxState extends State<SetRepBox> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(SetRepBox oldWidget) {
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
    final int? reps = int.tryParse(widget.controller.text);
    return _SetColumn(
      reps: reps,
      number: '${widget.number}',
      mark: widget.mark,
      barColor: widget.barColor,
      field: SizedBox(
        width: 40,
        child: TextField(
          controller: widget.controller,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          onTap: () => selectEntireField(
            widget.controller,
            alive: () => mounted,
          ),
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

/// Read-only repetition of one set.
class SetRepReadout extends StatelessWidget {
  const SetRepReadout({
    required this.number,
    required this.reps,
    required this.barColor,
    this.mark,
    super.key,
  });

  final int number;
  final int? reps;
  final Color barColor;
  final String? mark;

  @override
  Widget build(BuildContext context) {
    return _SetColumn(
      reps: reps,
      number: '$number',
      mark: mark,
      barColor: barColor,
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
    required this.barColor,
    this.mark,
  });

  final int? reps;
  final String number;
  final Widget field;
  final Color barColor;
  final String? mark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        _SetBar(reps: reps, color: barColor),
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
  const _SetBar({required this.reps, required this.color});

  final int? reps;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final double filled = ((reps ?? 0).clamp(0, 12)) / 12;
    return SizedBox(
      width: 40,
      height: 28,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: filled == 0 ? palette.surfaceHighest : color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
          child: SizedBox(width: 40, height: 4 + (filled * 24)),
        ),
      ),
    );
  }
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

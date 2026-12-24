import 'package:flutter/material.dart';

/// Labelled dropdown that always shows the value it is given.
class ProgramChoiceField<T extends Object> extends StatelessWidget {
  const ProgramChoiceField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: <DropdownMenuItem<T>>[
            for (final MapEntry<T, String> option in options.entries)
              DropdownMenuItem<T>(
                value: option.key,
                child: Text(option.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (T? next) {
            if (next != null) {
              onChanged(next);
            }
          },
        ),
      ),
    );
  }
}

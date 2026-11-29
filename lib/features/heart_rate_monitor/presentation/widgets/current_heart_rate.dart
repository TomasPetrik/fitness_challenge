import 'package:flutter/material.dart';

class CurrentHeartRate extends StatelessWidget {
  const CurrentHeartRate({required this.bpm, super.key});

  final int? bpm;

  @override
  Widget build(BuildContext context) {
    final label = bpm == null ? 'No heart rate yet' : '$bpm beats per minute';
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Text(
        bpm == null ? '--' : '$bpm',
        style: Theme.of(context).textTheme.displayLarge,
      ),
    );
  }
}

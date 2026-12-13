import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

class CurrentHeartRate extends StatelessWidget {
  const CurrentHeartRate({required this.bpm, super.key});

  final int? bpm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = bpm == null ? l10n.noHeartRateYet : l10n.beatsPerMinute(bpm!);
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

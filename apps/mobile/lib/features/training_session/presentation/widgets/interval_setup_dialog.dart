import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/cardio_modality_name.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks for work, rest, and the number of rounds.
/// Cardio also asks which activity the intervals are done on.
/// Returns null when the athlete cancels.
Future<IntervalPlan?> showIntervalSetupDialog(
  BuildContext context, {
  required IntervalPlan initial,
  bool chooseModality = false,
}) {
  return showDialog<IntervalPlan>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) =>
        _IntervalSetupDialog(initial: initial, chooseModality: chooseModality),
  );
}

class _IntervalSetupDialog extends StatefulWidget {
  const _IntervalSetupDialog({
    required this.initial,
    required this.chooseModality,
  });

  final IntervalPlan initial;
  final bool chooseModality;

  @override
  State<_IntervalSetupDialog> createState() => _IntervalSetupDialogState();
}

class _IntervalSetupDialogState extends State<_IntervalSetupDialog> {
  late Duration _work;
  late Duration _rest;
  late int _rounds;
  late CardioModality _modality;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _work = initial.work;
    _rest = initial.rest;
    _rounds = initial.rounds;
    _modality = initial.modality ?? CardioModality.airBike;
  }

  Duration _length() {
    return IntervalPlan(work: _work, rest: _rest, rounds: _rounds).length;
  }

  void _stepWork(int direction) {
    final next = const AdvancedTimer()
        .changeWork(_work + AdvancedTimer.step * direction)
        .work;
    setState(() => _work = next);
  }

  void _stepRest(int direction) {
    final next = const AdvancedTimer()
        .changeRest(_rest + AdvancedTimer.step * direction)
        .rest;
    setState(() => _rest = next);
  }

  void _stepRounds(int direction) {
    final next = const AdvancedTimer().changeRounds(_rounds + direction).rounds;
    setState(() => _rounds = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.intervalSetupTitle.toUpperCase(),
                        style: _titleStyle(palette.onSurface),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timerClock(_length()),
                      textAlign: TextAlign.end,
                      style: _titleStyle(palette.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (widget.chooseModality) ...<Widget>[
                  Text(
                    l10n.cardioActivity.toUpperCase(),
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final CardioModality modality
                          in CardioModality.values)
                        _ModalityChoice(
                          label: cardioModalityName(l10n, modality),
                          selected: modality == _modality,
                          onTap: () => setState(() => _modality = modality),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                _StepRow(
                  label: '${l10n.work} ${timerClock(_work)}',
                  onDecrease: _work > AdvancedTimer.minimumSpan
                      ? () => _stepWork(-1)
                      : null,
                  onIncrease: _work < AdvancedTimer.maximumSpan
                      ? () => _stepWork(1)
                      : null,
                  decreaseKey: const Key('work-decrease'),
                  increaseKey: const Key('work-increase'),
                ),
                _StepRow(
                  label: '${l10n.rest} ${timerClock(_rest)}',
                  onDecrease: _rest > AdvancedTimer.minimumSpan
                      ? () => _stepRest(-1)
                      : null,
                  onIncrease: _rest < AdvancedTimer.maximumSpan
                      ? () => _stepRest(1)
                      : null,
                  decreaseKey: const Key('rest-decrease'),
                  increaseKey: const Key('rest-increase'),
                ),
                _StepRow(
                  label: '${l10n.rounds} $_rounds',
                  onDecrease: _rounds > AdvancedTimer.minimumRounds
                      ? () => _stepRounds(-1)
                      : null,
                  onIncrease: _rounds < AdvancedTimer.maximumRounds
                      ? () => _stepRounds(1)
                      : null,
                  decreaseKey: const Key('rounds-decrease'),
                  increaseKey: const Key('rounds-increase'),
                ),
                const SizedBox(height: 8),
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
                        onPressed: () {
                          Navigator.of(context).pop(
                            IntervalPlan(
                              work: _work,
                              rest: _rest,
                              rounds: _rounds,
                              modality: widget.chooseModality
                                  ? _modality
                                  : null,
                            ),
                          );
                        },
                        child: Text(l10n.emomSet.toUpperCase()),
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
}

class _ModalityChoice extends StatelessWidget {
  const _ModalityChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final mark = palette.rest;
    final ink = mark.computeLuminance() > 0.45
        ? const Color(0xFF111318)
        : const Color(0xFFFFFFFF);
    return Material(
      color: selected ? mark : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: selected ? mark : palette.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: selected ? ink : palette.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.onDecrease,
    required this.onIncrease,
    required this.decreaseKey,
    required this.increaseKey,
  });

  final String label;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final Key decreaseKey;
  final Key increaseKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label)),
        IconButton(
          key: decreaseKey,
          onPressed: onDecrease,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          key: increaseKey,
          onPressed: onIncrease,
          icon: const Icon(Icons.add),
        ),
      ],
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

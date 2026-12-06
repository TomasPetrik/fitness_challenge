import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/cardio_modality_name.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/sprint_loop_diagram.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks which cardio type to run and shows that type's saved settings.
/// Returns null when the athlete cancels.
Future<CardioSetup?> showCardioSetupDialog(
  BuildContext context, {
  CardioSetup? initial,
}) {
  return showDialog<CardioSetup>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) =>
        _CardioSetupDialog(initial: initial ?? CardioSetup.standard()),
  );
}

String cardioModeTitle(AppLocalizations l10n, CardioMode mode) {
  return switch (mode) {
    CardioMode.sprint => l10n.cardioSprintSession,
    CardioMode.steady => l10n.cardioSteadySession,
    CardioMode.zone2 => l10n.lightCardioSessionTitle,
  };
}

class _CardioSetupDialog extends StatefulWidget {
  const _CardioSetupDialog({required this.initial});

  final CardioSetup initial;

  @override
  State<_CardioSetupDialog> createState() => _CardioSetupDialogState();
}

class _CardioSetupDialogState extends State<_CardioSetupDialog> {
  late CardioSetup _setup;

  @override
  void initState() {
    super.initState();
    _setup = widget.initial;
  }

  void _choose(CardioMode mode) {
    if (mode == _setup.mode) {
      return;
    }
    setState(() => _setup = _setup.copyWith(mode: mode));
  }

  CardioModality get _modality => switch (_setup.mode) {
    CardioMode.sprint => _setup.sprint.modality,
    CardioMode.steady => _setup.steady.modality,
    CardioMode.zone2 => _setup.zone.modality,
  };

  void _chooseModality(CardioModality modality) {
    setState(() {
      _setup = switch (_setup.mode) {
        CardioMode.sprint => _setup.copyWith(
          sprint: _setup.sprint.copyWith(modality: modality),
        ),
        CardioMode.steady => _setup.copyWith(
          steady: _setup.steady.copyWith(modality: modality),
        ),
        CardioMode.zone2 => _setup.copyWith(
          zone: _setup.zone.copyWith(modality: modality),
        ),
      };
    });
  }

  void _stepSprintRounds(int direction) {
    final next = _setup.sprint.countIn(CardioSetup.sprintBlock) + direction;
    if (next < CardioSetup.minimumSprintRounds ||
        next > CardioSetup.maximumSprintRounds) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(sprint: _setup.sprint.copyWith(rounds: next));
    });
  }

  void _stepSprintWork(int direction) {
    final next = _setup.sprint.work + const Duration(seconds: 1) * direction;
    if (!_allowed(next.inSeconds, CardioSetup.sprintWorks)) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(sprint: _setup.sprint.copyWith(work: next));
    });
  }

  void _stepSprintWindow(int direction) {
    final next = _setup.sprint.window + const Duration(seconds: 15) * direction;
    if (!_allowed(next.inSeconds, CardioSetup.sprintWindows)) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(sprint: _setup.sprint.copyWith(window: next));
    });
  }

  void _stepSteadyRounds(int direction) {
    final next = _setup.steady.countIn(CardioSetup.steadyBlock) + direction;
    if (next < CardioSetup.minimumSprintRounds ||
        next > CardioSetup.maximumSprintRounds) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(steady: _setup.steady.copyWith(rounds: next));
    });
  }

  void _stepSteadyWork(int direction) {
    final next = _setup.steady.work + const Duration(seconds: 5) * direction;
    if (!_allowed(next.inSeconds, CardioSetup.steadyWorks)) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(steady: _setup.steady.copyWith(work: next));
    });
  }

  void _stepSteadyWindow(int direction) {
    final next = _setup.steady.window + const Duration(seconds: 15) * direction;
    if (!_allowed(next.inSeconds, CardioSetup.steadyWindows)) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(steady: _setup.steady.copyWith(window: next));
    });
  }

  void _stepZone(int direction) {
    final next = _setup.zone.minutes + CardioSetup.zoneMinuteStep * direction;
    if (next < CardioSetup.shortestZoneMinutes ||
        next > CardioSetup.longestZoneMinutes) {
      return;
    }
    setState(() {
      _setup = _setup.copyWith(zone: _setup.zone.copyWith(minutes: next));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final mark = protocolMarkColor(TrainingKind.cardio, palette);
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
                        l10n.cardioSetupTitle.toUpperCase(),
                        style: _titleStyle(palette.onSurface),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timerClock(_setup.length),
                      textAlign: TextAlign.end,
                      style: _titleStyle(palette.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.cardioSetupType.toUpperCase(),
                  style: _labelStyle(palette.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    for (final CardioMode mode
                        in CardioMode.values) ...<Widget>[
                      if (mode != CardioMode.values.first)
                        const SizedBox(width: 8),
                      Expanded(
                        child: _TypeChoice(
                          label: _tabLabel(l10n, mode),
                          selected: mode == _setup.mode,
                          color: mark,
                          onTap: () => _choose(mode),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                IndexedStack(
                  index: _setup.mode.index,
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    for (final CardioMode mode in CardioMode.values)
                      Text(
                        _hintFor(l10n, mode),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.onSurface,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.cardioActivity.toUpperCase(),
                  style: _labelStyle(palette.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final CardioModality modality in CardioModality.values)
                      _ModalityChoice(
                        label: cardioModalityName(l10n, modality),
                        selected: modality == _modality,
                        onTap: () => _chooseModality(modality),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                IndexedStack(
                  index: _setup.mode.index,
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    for (final CardioMode mode in CardioMode.values)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _rowsFor(l10n, mode),
                      ),
                  ],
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
                        onPressed: () => Navigator.of(context).pop(_setup),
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

  List<Widget> _rowsFor(AppLocalizations l10n, CardioMode mode) {
    return switch (mode) {
      CardioMode.sprint => <Widget>[
        _StepRow(
          label: '${l10n.cardioSprint} ${timerClock(_setup.sprint.work)}',
          onDecrease:
              _setup.sprint.work.inSeconds > CardioSetup.sprintWorks.first
              ? () => _stepSprintWork(-1)
              : null,
          onIncrease:
              _setup.sprint.work.inSeconds < CardioSetup.sprintWorks.last
              ? () => _stepSprintWork(1)
              : null,
          decreaseKey: const Key('sprint-work-decrease'),
          increaseKey: const Key('sprint-work-increase'),
        ),
        _StepRow(
          label: '${l10n.cardioEvery} ${timerClock(_setup.sprint.window)}',
          onDecrease:
              _setup.sprint.window.inSeconds > CardioSetup.sprintWindows.first
              ? () => _stepSprintWindow(-1)
              : null,
          onIncrease:
              _setup.sprint.window.inSeconds < CardioSetup.sprintWindows.last
              ? () => _stepSprintWindow(1)
              : null,
          decreaseKey: const Key('window-decrease'),
          increaseKey: const Key('window-increase'),
        ),
        _StepRow(
          label:
              '${l10n.rounds} ${_setup.sprint.countIn(CardioSetup.sprintBlock)}',
          onDecrease:
              _setup.sprint.countIn(CardioSetup.sprintBlock) >
                  CardioSetup.minimumSprintRounds
              ? () => _stepSprintRounds(-1)
              : null,
          onIncrease:
              _setup.sprint.countIn(CardioSetup.sprintBlock) <
                  CardioSetup.maximumSprintRounds
              ? () => _stepSprintRounds(1)
              : null,
          decreaseKey: const Key('rounds-decrease'),
          increaseKey: const Key('rounds-increase'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: SprintLoopDiagram(
            easy: l10n.cardioEasyMark(timerClock(_setup.sprint.rest)),
            sprint: l10n.cardioSprintLap(_setup.sprint.work.inSeconds),
            rounds: _setup.sprint.countIn(CardioSetup.sprintBlock),
          ),
        ),
      ],
      CardioMode.steady => <Widget>[
        _StepRow(
          label: '${l10n.work} ${timerClock(_setup.steady.work)}',
          onDecrease:
              _setup.steady.work.inSeconds > CardioSetup.steadyWorks.first
              ? () => _stepSteadyWork(-1)
              : null,
          onIncrease:
              _setup.steady.work.inSeconds < CardioSetup.steadyWorks.last
              ? () => _stepSteadyWork(1)
              : null,
          decreaseKey: const Key('work-decrease'),
          increaseKey: const Key('work-increase'),
        ),
        _StepRow(
          label: '${l10n.cardioEvery} ${timerClock(_setup.steady.window)}',
          onDecrease:
              _setup.steady.window.inSeconds > CardioSetup.steadyWindows.first
              ? () => _stepSteadyWindow(-1)
              : null,
          onIncrease:
              _setup.steady.window.inSeconds < CardioSetup.steadyWindows.last
              ? () => _stepSteadyWindow(1)
              : null,
          decreaseKey: const Key('steady-window-decrease'),
          increaseKey: const Key('steady-window-increase'),
        ),
        _StepRow(
          label:
              '${l10n.rounds} ${_setup.steady.countIn(CardioSetup.steadyBlock)}',
          onDecrease:
              _setup.steady.countIn(CardioSetup.steadyBlock) >
                  CardioSetup.minimumSprintRounds
              ? () => _stepSteadyRounds(-1)
              : null,
          onIncrease:
              _setup.steady.countIn(CardioSetup.steadyBlock) <
                  CardioSetup.maximumSprintRounds
              ? () => _stepSteadyRounds(1)
              : null,
          decreaseKey: const Key('steady-rounds-decrease'),
          increaseKey: const Key('steady-rounds-increase'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: SprintLoopDiagram(
            easy: l10n.cardioEasyMark(timerClock(_setup.steady.rest)),
            sprint: l10n.cardioTempoLap(_setup.steady.work.inSeconds),
            rounds: _setup.steady.countIn(CardioSetup.steadyBlock),
          ),
        ),
      ],
      CardioMode.zone2 => <Widget>[
        _StepRow(
          label:
              '${l10n.cardioZoneDuration} ${l10n.cardioMinutes(_setup.zone.minutes)}',
          onDecrease: _setup.zone.minutes > CardioSetup.shortestZoneMinutes
              ? () => _stepZone(-1)
              : null,
          onIncrease: _setup.zone.minutes < CardioSetup.longestZoneMinutes
              ? () => _stepZone(1)
              : null,
          decreaseKey: const Key('minutes-decrease'),
          increaseKey: const Key('minutes-increase'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: SprintLoopDiagram(
            easy: l10n.cardioEasyMark(
              timerClock(Duration(minutes: _setup.zone.minutes)),
            ),
          ),
        ),
      ],
    };
  }

  String _hintFor(AppLocalizations l10n, CardioMode mode) {
    return switch (mode) {
      CardioMode.sprint => l10n.cardioSprintHint,
      CardioMode.steady => l10n.cardioSteadyHint,
      CardioMode.zone2 => l10n.cardioZoneHint,
    };
  }
}

bool _allowed(int seconds, List<int> choices) {
  return choices.contains(seconds);
}

String _tabLabel(AppLocalizations l10n, CardioMode mode) {
  return switch (mode) {
    CardioMode.sprint => l10n.cardioSprint,
    CardioMode.steady => l10n.cardioSteady,
    CardioMode.zone2 => l10n.cardioZoneTab,
  };
}

class _TypeChoice extends StatelessWidget {
  const _TypeChoice({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ink = color.computeLuminance() > 0.45
        ? const Color(0xFF111318)
        : const Color(0xFFFFFFFF);
    return Material(
      color: selected ? color : palette.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: selected ? ink : palette.onSurface,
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

TextStyle _labelStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: color,
  );
}

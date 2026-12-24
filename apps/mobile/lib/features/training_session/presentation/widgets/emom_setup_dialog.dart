import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks for the standard, exercise order, EMOM counts, and the break.
/// Returns null when the athlete cancels.
Future<EmomPlan?> showEmomSetupDialog(
  BuildContext context, {
  EmomPlan? initial,
}) {
  return showDialog<EmomPlan>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => _EmomSetupDialog(initial: initial),
  );
}

class _EmomSetupDialog extends StatefulWidget {
  const _EmomSetupDialog({this.initial});

  final EmomPlan? initial;

  @override
  State<_EmomSetupDialog> createState() => _EmomSetupDialogState();
}

class _EmomSetupDialogState extends State<_EmomSetupDialog> {
  late StandardLevel _level;
  late List<EmomSlot> _slots;
  late List<EmomSlot> _removed;
  late bool _breakOn;
  late Duration _breakLength;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) {
      _level = StandardLevel.gold;
      _slots = EmomPlan.standard(_level).slots;
      _removed = <EmomSlot>[];
      _breakOn = false;
      _breakLength = const Duration(seconds: 15);
      return;
    }
    _level = initial.level;
    _slots = List<EmomSlot>.of(initial.slots);
    final kept = <StandardMove>{for (final slot in _slots) slot.move};
    _removed = <EmomSlot>[
      for (final move in _level.moves)
        if (!kept.contains(move))
          EmomSlot(move: move, emoms: AdvancedTimer.defaultEmomsPerExercise),
    ];
    _breakOn = initial.exerciseBreak > Duration.zero;
    _breakLength = _breakOn
        ? initial.exerciseBreak
        : const Duration(seconds: 15);
  }

  void _choose(StandardLevel level) {
    if (level == _level) {
      return;
    }
    setState(() {
      _level = level;
      _slots = EmomPlan.standard(level).slots;
      _removed = <EmomSlot>[];
    });
  }

  void _remove(int index) {
    setState(() => _removed.add(_slots.removeAt(index)));
  }

  void _restore(EmomSlot slot) {
    setState(() {
      _removed.remove(slot);
      _slots.add(slot);
    });
  }

  Duration _length() {
    var minutes = 0;
    for (final slot in _slots) {
      minutes += slot.emoms;
    }
    final breaks = _slots.length > 1 && _breakOn ? _slots.length - 1 : 0;
    if (!_breakOn || breaks == 0) {
      return Duration(minutes: minutes);
    }
    return Duration(minutes: minutes) + (_breakLength * breaks);
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final slot = _slots.removeAt(oldIndex);
      _slots.insert(newIndex, slot);
    });
  }

  void _changeEmoms(int index, int delta) {
    setState(() {
      final next = (_slots[index].emoms + delta).clamp(
        AdvancedTimer.minimumEmoms,
        AdvancedTimer.maximumEmoms,
      );
      _slots[index] = _slots[index].copyWith(emoms: next);
    });
  }

  void _setBreak(bool enabled) {
    setState(() => _breakOn = enabled);
  }

  void _stepBreak(int direction) {
    final next = _breakLength + AdvancedTimer.step * direction;
    if (next < AdvancedTimer.minimumSpan) {
      return;
    }
    final snapped = const AdvancedTimer()
        .changeMode(AdvancedTimerMode.emom)
        .changeExerciseBreak(next)
        .exerciseBreak;
    setState(() => _breakLength = snapped);
  }

  EmomPlan _plan() {
    return EmomPlan(
      level: _level,
      slots: List<EmomSlot>.of(_slots),
      exerciseBreak: _breakOn ? _breakLength : Duration.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    const rowExtent = 56.0;
    const breakExtent = 48.0;
    const headerExtent = 26.0 + 14 + 16 + 8 + 40 + 12;
    const paddingExtent = 16.0 + 12;
    const footerExtent = 56.0 + 8 + 48;
    final breakSpace = _breakOn ? breakExtent : 0.0;
    final wanted =
        paddingExtent +
        headerExtent +
        rowExtent * _level.moves.length +
        footerExtent +
        breakSpace;
    final dialogHeight = wanted < maxHeight ? wanted : maxHeight;
    return Dialog(
      backgroundColor: palette.surfaceLow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: SizedBox(
        key: const Key('emomSetupSheet'),
        width: double.infinity,
        height: dialogHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 26,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.emomSetupTitle.toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 22,
                          height: 26 / 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                          color: palette.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timerClock(_length()),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 22,
                        height: 26 / 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                        color: palette.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 16,
                child: Text(
                  l10n.emomSetupStandard.toUpperCase(),
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: Row(
                  children: <Widget>[
                    for (final level in StandardLevel.values) ...<Widget>[
                      if (level != StandardLevel.values.first)
                        const SizedBox(width: 8),
                      Expanded(
                        child: _StandardChoice(
                          label: _levelLabel(l10n, level),
                          selected: level == _level,
                          color: protocolMarkColor(level.kind, palette),
                          onTap: () => _choose(level),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  primary: false,
                  padding: EdgeInsets.zero,
                  children: <Widget>[
                    if (_slots.isNotEmpty)
                      SizedBox(
                        height: rowExtent * _slots.length,
                        child: ReorderableListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          primary: false,
                          padding: EdgeInsets.zero,
                          buildDefaultDragHandles: false,
                          itemCount: _slots.length,
                          itemExtent: rowExtent,
                          onReorder: _reorder,
                          proxyDecorator:
                              (
                                Widget child,
                                int index,
                                Animation<double> animation,
                              ) {
                                return Material(
                                  color: palette.surfaceHigh,
                                  borderRadius: BorderRadius.circular(8),
                                  child: child,
                                );
                              },
                          itemBuilder: (BuildContext context, int index) {
                            final slot = _slots[index];
                            return SizedBox(
                              key: ValueKey<StandardMove>(slot.move),
                              height: rowExtent,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      ReorderableDragStartListener(
                                        index: index,
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            8,
                                            12,
                                            4,
                                            12,
                                          ),
                                          child: Icon(
                                            Icons.drag_handle,
                                            color: palette.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          _slotTitle(l10n, slot),
                                          style: const TextStyle(fontSize: 13),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      IconButton(
                                        style: _stepStyle,
                                        onPressed:
                                            slot.emoms <=
                                                AdvancedTimer.minimumEmoms
                                            ? null
                                            : () => _changeEmoms(index, -1),
                                        icon: const Icon(Icons.remove),
                                      ),
                                      SizedBox(
                                        width: 24,
                                        child: Text(
                                          '${slot.emoms}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFeatures: <FontFeature>[
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        style: _stepStyle,
                                        onPressed:
                                            slot.emoms >=
                                                AdvancedTimer.maximumEmoms
                                            ? null
                                            : () => _changeEmoms(index, 1),
                                        icon: const Icon(Icons.add),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        onPressed: () => _remove(index),
                                        icon: Icon(
                                          Icons.close,
                                          size: 16,
                                          color: palette.rest,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    if (_removed.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final slot in _removed)
                              ActionChip(
                                visualDensity: VisualDensity.compact,
                                backgroundColor: palette.surface,
                                side: BorderSide(color: palette.outlineVariant),
                                labelStyle: TextStyle(
                                  fontSize: 11,
                                  color: palette.onSurfaceVariant,
                                ),
                                label: Text(standardMoveTitle(l10n, slot.move)),
                                onPressed: () => _restore(slot),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 56,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.breakBetweenExercises),
                  value: _breakOn,
                  onChanged: _setBreak,
                ),
              ),
              if (_breakOn)
                SizedBox(
                  height: breakExtent,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${l10n.breakLabel} ${timerClock(_breakLength)}',
                        ),
                      ),
                      IconButton(
                        onPressed: () => _stepBreak(-1),
                        icon: const Icon(Icons.remove),
                      ),
                      IconButton(
                        onPressed: () => _stepBreak(1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: Row(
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
                        onPressed: _slots.isEmpty
                            ? null
                            : () => Navigator.of(context).pop(_plan()),
                        child: Text(l10n.emomSet.toUpperCase()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Narrow, but as tall as the row, so the exercise name gets the width.
final ButtonStyle _stepStyle = IconButton.styleFrom(
  padding: EdgeInsets.zero,
  minimumSize: const Size(36, 48),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

/// Exercise with the repetitions a minute from the training program, if set.
String _slotTitle(AppLocalizations l10n, EmomSlot slot) {
  final title = standardMoveTitle(l10n, slot.move);
  final repetitions = slot.repetitions;
  return repetitions == null ? title : '$title ($repetitions)';
}

class _StandardChoice extends StatelessWidget {
  const _StandardChoice({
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: selected ? ink : palette.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

String _levelLabel(AppLocalizations l10n, StandardLevel level) {
  return switch (level) {
    StandardLevel.gold => l10n.standardGold,
    StandardLevel.silver => l10n.standardSilver,
    StandardLevel.bronze => l10n.standardBronze,
  };
}

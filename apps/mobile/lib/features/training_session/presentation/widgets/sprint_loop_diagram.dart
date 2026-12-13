import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// One lap as a horizontal capsule. Easy runs along the top into the red
/// sprint at the right, then the bottom arrow returns to the start.
class SprintLoopDiagram extends StatelessWidget {
  const SprintLoopDiagram({
    required this.easy,
    this.easyCaption = '',
    this.sprint,
    this.sprintCaption = '',
    this.rounds,
    this.onDecreaseEasy,
    this.onIncreaseEasy,
    this.onDecreaseSprint,
    this.onIncreaseSprint,
    this.onDecreaseRounds,
    this.onIncreaseRounds,
    this.decreaseEasyKey,
    this.increaseEasyKey,
    this.decreaseSprintKey,
    this.increaseSprintKey,
    this.decreaseRoundsKey,
    this.increaseRoundsKey,
    super.key,
  });

  final String easy;

  /// The word under [easy], such as "easy".
  final String easyCaption;

  /// Hard end of the lap. Empty for an easy-only loop such as zone 2.
  final String? sprint;

  /// The word under [sprint], such as "s sprint".
  final String sprintCaption;
  final int? rounds;
  final VoidCallback? onDecreaseEasy;
  final VoidCallback? onIncreaseEasy;
  final VoidCallback? onDecreaseSprint;
  final VoidCallback? onIncreaseSprint;
  final VoidCallback? onDecreaseRounds;
  final VoidCallback? onIncreaseRounds;
  final Key? decreaseEasyKey;
  final Key? increaseEasyKey;
  final Key? decreaseSprintKey;
  final Key? increaseSprintKey;
  final Key? decreaseRoundsKey;
  final Key? increaseRoundsKey;

  /// Room for the value, the smaller word under it, and the round controls.
  static const double _height = 184;
  static const double _labelHeight = 88;
  static const double _valueSize = 36;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ink = palette.onSurface;
    final easyInk = palette.live;
    final sprintInk = palette.rest;
    final effort = sprint;
    final easyValue = _valueStyle(easyInk);
    final easyWord = _captionStyle(easyInk);
    final sprintValue = _valueStyle(sprintInk);
    final sprintWord = _captionStyle(sprintInk);
    return SizedBox(
      height: _height,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: _labelHeight,
            child: _SpreadFit(
              start: _Station(
                value: easy,
                caption: easyCaption,
                valueStyle: easyValue,
                captionStyle: easyWord,
                arrow: easyInk,
                align: effort == null ? TextAlign.center : TextAlign.start,
                onDecrease: onDecreaseEasy,
                onIncrease: onIncreaseEasy,
                decreaseKey: decreaseEasyKey,
                increaseKey: increaseEasyKey,
              ),
              end: effort == null
                  ? null
                  : _Station(
                      value: effort,
                      caption: sprintCaption,
                      valueStyle: sprintValue,
                      captionStyle: sprintWord,
                      arrow: sprintInk,
                      align: TextAlign.end,
                      onDecrease: onDecreaseSprint,
                      onIncrease: onIncreaseSprint,
                      decreaseKey: decreaseSprintKey,
                      increaseKey: increaseSprintKey,
                    ),
            ),
          ),
          Expanded(
            child: CustomPaint(
              painter: _LoopPainter(
                ink: easyInk,
                sprint: effort == null ? null : sprintInk,
                surface: palette.surfaceLow,
              ),
              child: rounds == null
                  ? const SizedBox.expand()
                  : Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _Nudge(
                            icon: Icons.remove,
                            color: ink,
                            onPressed: onDecreaseRounds,
                            buttonKey: decreaseRoundsKey,
                          ),
                          const SizedBox(width: 6),
                          Text('$rounds', style: _valueStyle(ink)),
                          const SizedBox(width: 6),
                          _Nudge(
                            icon: Icons.add,
                            color: ink,
                            onPressed: onIncreaseRounds,
                            buttonKey: increaseRoundsKey,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Puts the easy mark on the left and the effort mark on the right.
/// Shrinks both together only when they would otherwise run past the edges.
class _SpreadFit extends MultiChildRenderObjectWidget {
  _SpreadFit({required Widget start, Widget? end})
    : super(
        children: <Widget>[
          _SpreadSlot(slot: _SpreadSide.start, child: start),
          if (end != null) _SpreadSlot(slot: _SpreadSide.end, child: end),
        ],
      );

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSpreadFit();
}

enum _SpreadSide { start, end }

class _SpreadSlot extends ParentDataWidget<_SpreadParentData> {
  const _SpreadSlot({required this.slot, required super.child});

  final _SpreadSide slot;

  @override
  void applyParentData(RenderObject renderObject) {
    final parentData = renderObject.parentData! as _SpreadParentData;
    if (parentData.slot == slot) {
      return;
    }
    parentData.slot = slot;
    final parent = renderObject.parent;
    if (parent is RenderObject) {
      parent.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _SpreadFit;
}

class _SpreadParentData extends ContainerBoxParentData<RenderBox> {
  _SpreadSide? slot;
}

class _RenderSpreadFit extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SpreadParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SpreadParentData> {
  double _scale = 1;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SpreadParentData) {
      child.parentData = _SpreadParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    size = Size(width, height);
    RenderBox? start;
    RenderBox? end;
    var child = firstChild;
    while (child != null) {
      final parentData = child.parentData! as _SpreadParentData;
      if (parentData.slot == _SpreadSide.end) {
        end = child;
      } else {
        start = child;
      }
      child = parentData.nextSibling;
    }
    final loose = BoxConstraints(maxHeight: height);
    start!.layout(loose, parentUsesSize: true);
    end?.layout(loose, parentUsesSize: true);
    final used = start.size.width + (end?.size.width ?? 0);
    _scale = used > width && used > 0 ? width / used : 1;
    final startWidth = start.size.width * _scale;
    final endWidth = (end?.size.width ?? 0) * _scale;
    (start.parentData! as _SpreadParentData).offset = Offset(
      end == null ? (width - startWidth) / 2 : 0,
      height - start.size.height * _scale,
    );
    if (end != null) {
      (end.parentData! as _SpreadParentData).offset = Offset(
        width - endWidth,
        height - end.size.height * _scale,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    var child = firstChild;
    while (child != null) {
      final parentData = child.parentData! as _SpreadParentData;
      final box = child;
      final childOffset = offset + parentData.offset;
      if (_scale == 1) {
        context.paintChild(box, childOffset);
      } else {
        context.pushTransform(
          needsCompositing,
          childOffset,
          Matrix4.diagonal3Values(_scale, _scale, 1),
          (PaintingContext context, Offset offset) {
            context.paintChild(box, offset);
          },
        );
      }
      child = parentData.nextSibling;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var child = lastChild;
    while (child != null) {
      final parentData = child.parentData! as _SpreadParentData;
      final box = child;
      final transform = Matrix4.identity()
        ..translateByDouble(parentData.offset.dx, parentData.offset.dy, 0, 1)
        ..scaleByDouble(_scale, _scale, 1, 1);
      final hit = result.addWithPaintTransform(
        transform: transform,
        position: position,
        hitTest: (BoxHitTestResult result, Offset position) {
          return box.hitTest(result, position: position);
        },
      );
      if (hit) {
        return true;
      }
      child = parentData.previousSibling;
    }
    return false;
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final parentData = child.parentData! as _SpreadParentData;
    transform.translateByDouble(
      parentData.offset.dx,
      parentData.offset.dy,
      0,
      1,
    );
    transform.scaleByDouble(_scale, _scale, 1, 1);
  }
}

class _Station extends StatelessWidget {
  const _Station({
    required this.value,
    required this.caption,
    required this.valueStyle,
    required this.captionStyle,
    required this.arrow,
    this.align = TextAlign.start,
    this.onDecrease,
    this.onIncrease,
    this.decreaseKey,
    this.increaseKey,
  });

  final String value;
  final String caption;
  final TextStyle valueStyle;
  final TextStyle captionStyle;
  final Color arrow;
  final TextAlign align;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final Key? decreaseKey;
  final Key? increaseKey;

  @override
  Widget build(BuildContext context) {
    final unit = caption.startsWith('s ') ? 's' : '';
    final valueLine = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(value, maxLines: 1, style: valueStyle),
        if (unit.isNotEmpty) ...<Widget>[
          const SizedBox(width: 4),
          Text(unit, maxLines: 1, style: captionStyle),
        ],
      ],
    );
    final mark = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (onDecrease != null || onIncrease != null || decreaseKey != null)
              _Nudge(
                icon: Icons.remove,
                color: arrow,
                onPressed: onDecrease,
                buttonKey: decreaseKey,
              ),
            valueLine,
            if (onDecrease != null || onIncrease != null || decreaseKey != null)
              _Nudge(
                icon: Icons.add,
                color: arrow,
                onPressed: onIncrease,
                buttonKey: increaseKey,
              ),
          ],
        ),
        const SizedBox(height: 4),
        CustomPaint(size: const Size(16, 12), painter: _DownArrow(arrow)),
      ],
    );
    final alignment = switch (align) {
      TextAlign.end => Alignment.centerRight,
      TextAlign.center => Alignment.center,
      _ => Alignment.centerLeft,
    };
    if (onDecrease == null && onIncrease == null && decreaseKey == null) {
      return Align(alignment: alignment, child: mark);
    }
    return mark;
  }
}

TextStyle _valueStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: SprintLoopDiagram._valueSize,
    height: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    color: color,
  );
}

TextStyle _captionStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: color,
  );
}

class _Nudge extends StatelessWidget {
  const _Nudge({
    required this.icon,
    required this.color,
    required this.onPressed,
    this.buttonKey,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: buttonKey,
      onPressed: onPressed,
      icon: Icon(icon, size: 26),
      color: color,
      disabledColor: color.withValues(alpha: 0.28),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _DownArrow extends CustomPainter {
  const _DownArrow(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DownArrow oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _LoopPainter extends CustomPainter {
  const _LoopPainter({
    required this.ink,
    required this.sprint,
    required this.surface,
  });

  final Color ink;

  /// Empty when the whole lap stays easy.
  final Color? sprint;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 10.0;
    final track = Rect.fromLTWH(
      inset,
      2,
      size.width - inset * 2,
      size.height - 6,
    );
    final radius = track.height / 2;
    final loop = Path()
      ..addRRect(RRect.fromRectAndRadius(track, Radius.circular(radius)));
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = ink.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = ink.withValues(alpha: 0.92);
    canvas.drawPath(loop, glow);
    canvas.drawPath(loop, line);

    final effort = sprint;
    if (effort != null) {
      final cap = Rect.fromCircle(
        center: Offset(track.right - radius, track.center.dy),
        radius: radius,
      );
      final redGlow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = effort.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      final red = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = effort;
      canvas.drawArc(cap, -math.pi / 2 - 0.35, math.pi + 0.7, false, redGlow);
      canvas.drawArc(cap, -math.pi / 2, math.pi, false, red);
    }

    _leftArrow(canvas, Offset(track.center.dx, track.bottom));
  }

  void _leftArrow(Canvas canvas, Offset onLine) {
    const length = 14.0;
    const wing = 6.0;
    final tip = onLine.translate(-length / 2, 0);
    canvas.drawCircle(onLine, 8, Paint()..color = surface);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx + length, tip.dy - wing)
      ..lineTo(tip.dx + length, tip.dy + wing)
      ..close();
    canvas.drawPath(path, Paint()..color = ink.withValues(alpha: 0.95));
  }

  @override
  bool shouldRepaint(covariant _LoopPainter oldDelegate) {
    return oldDelegate.ink != ink ||
        oldDelegate.sprint != sprint ||
        oldDelegate.surface != surface;
  }
}

import 'dart:math' as math;

import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/session_dial_face.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// What can go wrong with a text in or beside the ring.
enum RingIssue {
  /// A word continues on the next line.
  brokenWord,

  /// The text does not fit its lines and the end is missing.
  cutOff,

  /// The text goes past the outer edge of the ring.
  outsideRing,

  /// The text lies on the stroke of the ring.
  onStroke,

  /// Two texts inside the ring cover each other.
  overlap,

  /// A number beside the ring covers a text inside it.
  cornerOverText,

  /// A number beside the ring lies on the stroke.
  cornerOnStroke,

  /// The text had to shrink too much to be read from a distance.
  tiny,
}

class RingFinding {
  const RingFinding(this.issue, this.text, this.points);

  final RingIssue issue;
  final String text;

  /// How far, in logical pixels. For [RingIssue.tiny] the size of the text.
  final double points;

  Map<String, Object> toJson() => <String, Object>{
    'issue': issue.name,
    'text': text,
    'points': double.parse(points.toStringAsFixed(1)),
  };
}

/// One drawn line of text, in the coordinates of the screen.
class _InkLine {
  const _InkLine(this.owner, this.text, this.ink);

  final RenderParagraph owner;
  final String text;

  /// From the baseline to the top of the capitals. Accents are left out.
  final Rect ink;
}

/// Finds the ring on the screen and measures the texts in and around it.
class RingChecker {
  RingChecker(this.tester);

  final WidgetTester tester;

  static const double _stroke = 8;

  /// Differences below one pixel are rounding.
  static const double _tolerance = 1;

  /// The smallest text a person can read with the phone on the floor.
  static const double _readable = 16;

  Finder get dial => find.byWidgetPredicate(
    (Widget widget) => '${widget.runtimeType}' == '_PhaseDial',
  );

  Finder get _paint => find.byWidgetPredicate(
    (Widget widget) =>
        widget is CustomPaint &&
        '${widget.painter.runtimeType}' == '_RingPainter',
  );

  List<RingFinding> check() {
    final Rect ring = tester.getRect(_paint);
    final double middle = (ring.shortestSide - _stroke) / 2 - 2;
    final double inner = middle - _stroke / 2;
    final double outer = middle + _stroke / 2;
    final List<_InkLine> inside = _lines(
      find.descendant(
        of: find.ancestor(of: _paint, matching: find.byType(Stack)).first,
        matching: find.byType(RichText),
      ),
    );
    final List<_InkLine> beside = _lines(
      find.descendant(
        of: find.byWidgetPredicate(
          (Widget widget) =>
              widget is SessionCornerMark || widget is SessionHeartReadout,
        ),
        matching: find.byType(RichText),
      ),
    );
    final Map<String, RingFinding> found = <String, RingFinding>{};
    void add(RingIssue issue, String text, double points) {
      final String key = '${issue.name}|$text';
      final RingFinding? known = found[key];
      if (known == null || known.points < points) {
        found[key] = RingFinding(issue, text, points);
      }
    }

    for (final _InkLine line in inside) {
      final double reach = _farthest(line.ink, ring.center);
      if (reach > outer + _tolerance) {
        add(RingIssue.outsideRing, line.text, reach - outer);
      } else if (reach > inner + _tolerance) {
        add(RingIssue.onStroke, line.text, reach - inner);
      }
      for (final _InkLine other in inside) {
        if (line.owner == other.owner || line.ink.top > other.ink.top) {
          continue;
        }
        final Rect shared = line.ink.intersect(other.ink);
        if (shared.width > _tolerance && shared.height > _tolerance) {
          add(RingIssue.overlap, '${line.text} × ${other.text}', shared.height);
        }
      }
      for (final _InkLine corner in beside) {
        final Rect shared = line.ink.intersect(corner.ink);
        if (shared.width > _tolerance && shared.height > _tolerance) {
          add(
            RingIssue.cornerOverText,
            '${corner.text} × ${line.text}',
            shared.width,
          );
        }
      }
    }
    for (final _InkLine corner in beside) {
      final double depth = outer - _nearest(corner.ink, ring.center);
      if (depth > _tolerance) {
        add(RingIssue.cornerOnStroke, corner.text, depth);
      }
    }
    for (final RenderParagraph paragraph in <RenderParagraph>{
      for (final _InkLine line in inside) line.owner,
    }) {
      final String text = paragraph.text.toPlainText();
      final double size = _size(paragraph);
      if (size < _readable) {
        add(RingIssue.tiny, text, size);
      }
      if (paragraph.didExceedMaxLines) {
        add(RingIssue.cutOff, text, 0);
      }
      if (_breaksWord(paragraph, text)) {
        add(RingIssue.brokenWord, text, 0);
      }
    }
    for (final RenderParagraph paragraph in <RenderParagraph>{
      for (final _InkLine line in beside) line.owner,
    }) {
      if (paragraph.didExceedMaxLines) {
        add(RingIssue.cutOff, paragraph.text.toPlainText(), 0);
      }
    }
    return found.values.toList();
  }

  /// Size of the largest text in the ring that is not the clock.
  double nameSize() {
    var largest = 0.0;
    for (final Element element
        in find
            .descendant(
              of: find.ancestor(of: _paint, matching: find.byType(Stack)).first,
              matching: find.byType(RichText),
            )
            .evaluate()) {
      final RenderParagraph paragraph =
          element.renderObject! as RenderParagraph;
      if (!RegExp(r'^[\d:]+$').hasMatch(paragraph.text.toPlainText())) {
        largest = math.max(largest, _size(paragraph));
      }
    }
    return largest;
  }

  List<_InkLine> _lines(Finder texts) {
    final List<_InkLine> lines = <_InkLine>[];
    for (final Element element in texts.evaluate()) {
      final RenderParagraph paragraph =
          element.renderObject! as RenderParagraph;
      final String text = paragraph.text.toPlainText();
      final TextStyle style = paragraph.text.style!;
      if (style.fontFamily?.contains('MaterialIcons') ?? false) {
        continue;
      }
      final double size = paragraph.textScaler.scale(style.fontSize ?? 14);
      final Matrix4 toScreen = paragraph.getTransformTo(null);
      final bool arabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
      // Tops of the text boxes that belong to one drawn line.
      final Map<int, Rect> rows = <int, Rect>{};
      for (final TextBox box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      )) {
        // In a right-to-left text the line break has a box past the edge.
        final Rect rect = box.toRect().intersect(
          Rect.fromLTRB(0, -size, paragraph.size.width, double.infinity),
        );
        if (rect.width <= 0) {
          continue;
        }
        final int row = rows.keys.firstWhere(
          (int known) => (known - rect.center.dy).abs() < size / 2,
          orElse: () => rect.center.dy.round(),
        );
        rows[row] = rows[row]?.expandToInclude(rect) ?? rect;
      }
      for (final Rect row in rows.values) {
        // Oswald keeps 0.805 of the line above the baseline.
        final double baseline = row.top + row.height * 0.805;
        lines.add(
          _InkLine(
            paragraph,
            text.replaceAll('\n', ' '),
            MatrixUtils.transformRect(
              toScreen,
              Rect.fromLTRB(
                row.left,
                baseline - size * (arabic ? 0.7 : 0.81),
                row.right - (style.letterSpacing ?? 0),
                baseline + (arabic ? size * 0.15 : 0),
              ),
            ),
          ),
        );
      }
    }
    return lines;
  }

  double _size(RenderParagraph paragraph) {
    final double size = paragraph.textScaler.scale(
      paragraph.text.style?.fontSize ?? 14,
    );
    // The depth axis is always 1, so only the row of the width counts.
    return size * paragraph.getTransformTo(null).getRow(0).xyz.length;
  }

  bool _breaksWord(RenderParagraph paragraph, String text) {
    final RegExp letter = RegExp(r'\p{L}', unicode: true);
    double? top(int index) {
      final List<TextBox> boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: index, extentOffset: index + 1),
      );
      return boxes.isEmpty ? null : boxes.first.top;
    }

    for (var index = 1; index < text.length; index++) {
      if (!letter.hasMatch(text[index - 1]) || !letter.hasMatch(text[index])) {
        continue;
      }
      final double? before = top(index - 1);
      final double? after = top(index);
      if (before != null && after != null && after - before > 4) {
        return true;
      }
    }
    return false;
  }

  double _farthest(Rect rect, Offset center) {
    return <Offset>[
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ].map((Offset corner) => (corner - center).distance).reduce(math.max);
  }

  double _nearest(Rect rect, Offset center) {
    final Offset point = Offset(
      center.dx.clamp(rect.left, rect.right),
      center.dy.clamp(rect.top, rect.bottom),
    );
    return (point - center).distance;
  }
}

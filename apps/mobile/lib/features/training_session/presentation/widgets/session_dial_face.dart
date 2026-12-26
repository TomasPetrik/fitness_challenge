import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Ring of a 393 point wide phone. Sizes are drawn for it and shrink with a
/// smaller ring.
const double _designRing = 236;

/// The ring of the widest phones. Past it, on a tablet, the texts stop growing
/// and stay together in the middle.
const double _widestRing = 288;

/// Oswald capitals and figures, as a share of the font size.
const double _capital = 0.81;

/// Distance between two lines of a name, as a share of the font size.
const double _lineStep = 1.22;

/// Arabic letters reach under the line as well.
final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');
double _drop(String text) => _arabic.hasMatch(text) ? 0.2 : 0;

const double _spacing = 0.035;
const double _clockSpacing = -0.02;

/// How much sizes shrink on a display narrower than the design.
double dialScale(double ring) => math.min(1, ring / _designRing);

/// A text in the ring with the size it takes when there is room.
class DialLabel {
  const DialLabel(this.text, this.color, {this.name = false});

  final String text;
  final Color color;

  /// Exercise names are larger than the other labels and may take two lines.
  final bool name;
}

/// Everything the ring says around its clock.
class DialContent {
  const DialContent({
    this.above,
    this.label,
    this.under,
    this.handoff,
    this.handoffColor,
  });

  /// Over the clock, or over [label] when the ring has no clock.
  final DialLabel? above;

  /// Under the clock, or in the middle when the ring has no clock.
  final DialLabel? label;

  /// Under [label]. Only for a ring with no clock.
  final DialLabel? under;

  /// "Set 1" and "2", with an arrow drawn between them. Replaces [label].
  final ({String before, String after})? handoff;
  final Color? handoffColor;
}

/// The texts in the ring of a training.
///
/// The clock and the labels take their size from the ring, not from the text
/// size of the phone, so nothing reaches the stroke on any display. The clock
/// stays in one place while the exercises change.
class SessionDialFace extends StatelessWidget {
  const SessionDialFace({
    required this.ring,
    required this.content,
    required this.clockColor,
    this.clock,
    super.key,
  });

  final double ring;
  final DialContent content;

  /// Null hides the clock and puts the label in the middle.
  final String? clock;
  final Color clockColor;

  @override
  Widget build(BuildContext context) {
    final _DialFitter fitter = _DialFitter(ring, Directionality.of(context));
    final String? time = clock;
    return Stack(
      children: time == null ? _withoutClock(fitter) : _withClock(fitter, time),
    );
  }

  List<Widget> _withClock(_DialFitter fitter, String time) {
    final DialLabel? above = content.above;
    final DialLabel? label = content.label;
    final ({String before, String after})? handoff = content.handoff;
    final double scale = fitter.scale;
    final _Placed face = fitter.clock(time, underLabel: above != null);
    final double from = face.bottom + 19 * scale;
    final double to = fitter.radius * (above == null ? 0.88 : 0.9);
    return <Widget>[
      if (above != null)
        _place(fitter.over(above.text, face.top - 13 * scale), above.color),
      _DialText(ring: ring, placed: face, color: clockColor, clock: true),
      if (label != null)
        _place(
          fitter.between(
            label.text,
            from: from,
            to: to,
            size: (label.name ? (above == null ? 36 : 34) : 30) * scale,
          ),
          label.color,
        ),
      if (handoff != null) _handoff(fitter, handoff, from, to),
    ];
  }

  List<Widget> _withoutClock(_DialFitter fitter) {
    final DialLabel? above = content.above;
    final DialLabel? label = content.label;
    final DialLabel? under = content.under;
    if (label == null) {
      return const <Widget>[];
    }
    if (above == null && under == null) {
      final double reach = fitter.radius * 0.6;
      return <Widget>[
        _place(
          fitter.between(
            label.text,
            from: -reach,
            to: reach,
            size: 30 * fitter.scale,
          ),
          label.color,
        ),
      ];
    }
    final ({_Placed? above, _Placed name, _Placed? under}) stack = fitter
        .centered(above?.text, label.text, under?.text);
    return <Widget>[
      if (above != null) _place(stack.above!, above.color),
      _place(stack.name, label.color),
      if (under != null) _place(stack.under!, under.color),
    ];
  }

  Widget _place(_Placed placed, Color color) =>
      _DialText(ring: ring, placed: placed, color: color);

  Widget _handoff(
    _DialFitter fitter,
    ({String before, String after}) handoff,
    double from,
    double to,
  ) {
    final Color color = content.handoffColor ?? clockColor;
    final _Placed placed = fitter.line(
      '${handoff.before}${handoff.after}',
      extraWidth: _SetHandoff.arrowRoom,
      from: from,
      to: to,
      size: 30 * fitter.scale,
    );
    return Positioned(
      left: 0,
      right: 0,
      top: ring / 2 + placed.top - _capitalInset(placed, fitter.direction),
      child: Center(
        child: _SetHandoff(
          before: handoff.before,
          after: handoff.after,
          size: placed.size,
          color: color,
        ),
      ),
    );
  }
}

/// A text with its final size. Heights are measured from the middle of the
/// ring, down is positive, and count only the capitals.
class _Placed {
  const _Placed(this.text, this.size, this.top, {this.clock = false});

  final String text;
  final double size;
  final double top;
  final bool clock;

  int get lines => '\n'.allMatches(text).length + 1;

  double get bottom => top + size * (_capital + _lineStep * (lines - 1));

  TextStyle style(Color? color) => clock
      ? TextStyle(
          fontFamily: AppFonts.display,
          fontSize: size,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: size * _clockSpacing,
          fontVariations: const <FontVariation>[FontVariation('wght', 700)],
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          color: color,
        )
      : dialLabelStyle(size, color: color);
}

TextStyle dialLabelStyle(double size, {Color? color}) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    height: _lineStep,
    fontWeight: FontWeight.w700,
    letterSpacing: size * _spacing,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
    color: color,
  );
}

/// Space the font leaves over the capitals of the first line.
double _capitalInset(_Placed placed, TextDirection direction) {
  final TextPainter painter = TextPainter(
    text: TextSpan(text: placed.text, style: placed.style(null)),
    textDirection: direction,
  )..layout();
  final double baseline = painter.computeLineMetrics().first.baseline;
  painter.dispose();
  return baseline - placed.size * _capital;
}

class _DialText extends StatelessWidget {
  const _DialText({
    required this.ring,
    required this.placed,
    required this.color,
    this.clock = false,
  });

  final double ring;
  final _Placed placed;
  final Color color;
  final bool clock;

  @override
  Widget build(BuildContext context) {
    final double inset = _capitalInset(placed, Directionality.of(context));
    return Positioned(
      left: 0,
      right: 0,
      top: ring / 2 + placed.top - inset,
      child: Center(
        child: Text(
          placed.text,
          textAlign: TextAlign.center,
          maxLines: placed.lines,
          softWrap: false,
          style: placed.style(color),
        ),
      ),
    );
  }
}

/// Finds the largest size at which a text stays inside the ring.
class _DialFitter {
  _DialFitter(double ring, this.direction)
    : _ring = math.min(ring, _widestRing);

  final double _ring;
  final TextDirection direction;

  /// How far a text may reach from the middle. The stroke starts at 10 points
  /// from the edge.
  double get radius => _ring / 2 - 14;

  double get scale => _ring / _designRing;

  static const double _sizeStep = 0.5;
  static const double _smallest = 8;

  /// Longer times start smaller, so they stay near the middle of the ring.
  _Placed clock(String text, {required bool underLabel}) {
    final (double share, double lift) = switch (text.length) {
      <= 4 => underLabel ? (0.33, 0.46) : (0.345, 0.7),
      5 => underLabel ? (0.3, 0.44) : (0.31, 0.62),
      _ => (0.25, 0.42),
    };
    // Every figure is as wide as a zero, so the size holds while it counts.
    final double width = _width(
      text.replaceAll(RegExp(r'\d'), '0'),
      _clockSpacing,
    );
    var size = _ring * share;
    while (true) {
      final double height = size * _capital;
      final double room = _reachAt(width * size / 2);
      final double top = -math.min(room, radius * lift);
      if (top + height <= room || size <= _smallest) {
        return _Placed(text, size, top, clock: true);
      }
      size -= _sizeStep;
    }
  }

  /// One line that ends at [bottom].
  _Placed over(String text, double bottom) {
    final double width = _width(text, _spacing);
    var size = 30 * scale;
    while (size > _smallest &&
        !_inside(width * size, bottom - size * _capital, bottom)) {
      size -= _sizeStep;
    }
    return _Placed(text, size, bottom - size * _capital);
  }

  /// One or two lines between two heights.
  _Placed between(
    String text, {
    required double from,
    required double to,
    required double size,
  }) {
    _Placed? best;
    for (final String option in _breaks(text)) {
      final _Placed placed = _fit(
        option,
        <double>[
          for (final String line in option.split('\n')) _width(line, _spacing),
        ],
        from,
        to,
        size,
      );
      if (best == null || placed.size > best.size) {
        best = placed;
      }
    }
    return best!;
  }

  /// One line with something [extraWidth] font sizes wide drawn next to it.
  _Placed line(
    String text, {
    required double extraWidth,
    required double from,
    required double to,
    required double size,
  }) {
    return _fit(
      text,
      <double>[_width(text, _spacing) + extraWidth],
      from,
      to,
      size,
    );
  }

  /// A name in the middle of the ring with a label the same distance over and
  /// under it.
  ({_Placed? above, _Placed name, _Placed? under}) centered(
    String? above,
    String name,
    String? under,
  ) {
    final double captionWidth = math.max(
      above == null ? 0 : _width(above, _spacing),
      under == null ? 0 : _width(under, _spacing),
    );
    final double gap = 14 * scale;
    ({double name, double caption, String text})? best;
    for (final String option in _breaks(name)) {
      final List<double> widths = <double>[
        for (final String line in option.split('\n')) _width(line, _spacing),
      ];
      for (
        var share = 1.0;
        share > (best == null ? 0.2 : best.name / (44 * scale));
        share -= 0.02
      ) {
        final double size = 44 * scale * share;
        final double caption = 30 * scale * math.max(share, 0.75);
        final double half =
            size * (_capital + _lineStep * (widths.length - 1)) / 2;
        final double edge =
            half + gap + caption * (_capital + _drop(under ?? ''));
        if (_linesInside(widths, size, -half, _drop(name)) &&
            _inside(captionWidth * caption, half, edge)) {
          best = (name: size, caption: caption, text: option);
          break;
        }
      }
    }
    final ({double name, double caption, String text}) found =
        best ?? (name: _smallest, caption: _smallest, text: name);
    final int lines = '\n'.allMatches(found.text).length;
    final double half = found.name * (_capital + _lineStep * lines) / 2;
    return (
      above: above == null
          ? null
          : _Placed(
              above,
              found.caption,
              -half - gap - found.caption * _capital,
            ),
      name: _Placed(found.text, found.name, -half),
      under: under == null ? null : _Placed(under, found.caption, half + gap),
    );
  }

  _Placed _fit(
    String text,
    List<double> widths,
    double from,
    double to,
    double largest,
  ) {
    final double drop = _drop(text);
    for (var size = largest; size > _smallest; size -= _sizeStep) {
      final double height = size * (_capital + _lineStep * (widths.length - 1));
      final double spare = to - from - height;
      if (spare < 0) {
        continue;
      }
      // The ring is wider near the middle, so a long text moves up.
      for (final double share in const <double>[0.5, 0.35, 0.2]) {
        final double top = from + spare * share;
        if (_linesInside(widths, size, top, drop)) {
          return _Placed(text, size, top);
        }
      }
    }
    return _Placed(text, _smallest, from);
  }

  bool _linesInside(List<double> widths, double size, double top, double drop) {
    for (var index = 0; index < widths.length; index++) {
      final double start = top + index * size * _lineStep;
      final double end = start + size * (_capital + drop);
      if (!_inside(widths[index] * size, start, end)) {
        return false;
      }
    }
    return true;
  }

  bool _inside(double width, double top, double bottom) {
    return width / 2 <= _reachAt(math.max(top.abs(), bottom.abs()));
  }

  /// Half of the ring's opening at a distance from its middle.
  double _reachAt(double distance) {
    return math.sqrt(math.max(0, radius * radius - distance * distance));
  }

  /// Width of [text] at font size 1.
  double _width(String text, double spacing) => _textWidth(
    TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: AppFonts.display,
        fontSize: _probe,
        fontWeight: FontWeight.w700,
        letterSpacing: _probe * spacing,
        fontVariations: const <FontVariation>[FontVariation('wght', 700)],
        fontFeatures: spacing == _clockSpacing
            ? const <FontFeature>[FontFeature.tabularFigures()]
            : null,
      ),
    ),
    direction,
  );

  /// The text on one line, then every way to split it into two. A word is
  /// never broken.
  static List<String> _breaks(String text) {
    final List<String> words = text
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .toList();
    return <String>[
      words.join(' '),
      // The longer line first, where the ring is wider.
      for (var count = words.length - 1; count > 0; count--)
        '${words.take(count).join(' ')}\n${words.skip(count).join(' ')}',
    ];
  }
}

const double _probe = 100;

/// Width at font size 1 of a text styled at [_probe].
double _textWidth(InlineSpan span, TextDirection direction) {
  final TextPainter painter = TextPainter(
    text: span,
    textDirection: direction,
    maxLines: 1,
  )..layout();
  final double width = painter.width;
  painter.dispose();
  return width / _probe;
}

/// Set handoff under the clock: the word and numbers stay type, the arrow
/// is drawn so it sits on the vertical center of the digits.
class _SetHandoff extends StatelessWidget {
  const _SetHandoff({
    required this.before,
    required this.after,
    required this.size,
    required this.color,
  });

  final String before;
  final String after;
  final double size;
  final Color color;

  static const double _arrow = 32 / 30;
  static const double _gap = 10 / 30;

  /// The arrow and the gaps beside it, in font sizes.
  static const double arrowRoom = _arrow + 2 * _gap;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = dialLabelStyle(size, color: color);
    final TextDirection direction = Directionality.of(context);
    // Oswald lining figures sit on the baseline and rise to the cap height.
    // The line box is taller than that, so the arrow is shifted onto the digits.
    final double capHeight = size * _capital;
    final TextPainter probe = TextPainter(
      text: TextSpan(text: '1', style: style),
      textDirection: direction,
    )..layout();
    final line = probe.computeLineMetrics().single;
    final double shift = line.baseline - capHeight / 2 - line.height / 2;
    probe.dispose();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(before, style: style),
        SizedBox(width: size * _gap),
        Transform.translate(
          offset: Offset(0, shift),
          child: Transform.flip(
            flipX: direction == TextDirection.rtl,
            child: CustomPaint(
              size: Size(size * _arrow, capHeight),
              painter: _SetArrowPainter(color),
            ),
          ),
        ),
        SizedBox(width: size * _gap),
        Text(after, style: style),
      ],
    );
  }
}

/// Filled arrow, symmetric around its vertical middle.
class _SetArrowPainter extends CustomPainter {
  const _SetArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double mid = size.height / 2;
    final double unit = size.width / 32;
    final double shaft = 3.5 * unit;
    final double headHalf = 8 * unit;
    final double tip = size.width;
    final double neck = tip - 12 * unit;
    final Path path = Path()
      ..moveTo(0, mid - shaft / 2)
      ..lineTo(neck, mid - shaft / 2)
      ..lineTo(neck, mid - headHalf)
      ..lineTo(tip, mid)
      ..lineTo(neck, mid + headHalf)
      ..lineTo(neck, mid + shaft / 2)
      ..lineTo(0, mid + shaft / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SetArrowPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// A number and its caption in a corner beside the ring.
///
/// The caption takes the outer side, where the ring leaves more room. Both
/// shrink until they stay clear of the ring.
class SessionCornerMark extends StatelessWidget {
  const SessionCornerMark({
    required this.label,
    required this.value,
    required this.ring,
    required this.side,
    this.bottom = false,
    super.key,
  });

  final String label;
  final String value;
  final double ring;

  /// Space between the ring and the edge of the row.
  final double side;

  /// Bottom corner instead of the top one.
  final bool bottom;

  /// Distance of the mark from the top or the bottom of the ring.
  static const double inset = 4;
  static const double _captionLine = 14;

  /// Arabic counts "4 من 15". The word takes more room than a slash.
  static final RegExp _word = RegExp(r'\s*\p{L}+\s*', unicode: true);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color numberColor = palette.brightness == Brightness.dark
        ? const Color(0xFFFFFFFF)
        : palette.onSurface;
    final TextDirection direction = Directionality.of(context);
    final String caption = label.toUpperCase();
    final double captionSize = _clearSize(
      _textWidth(
        TextSpan(text: caption, style: _captionStyle(_probe)),
        direction,
      ),
      largest: 10,
      smallest: 7,
      depth: (double size) => inset + _captionLine - 3 + size * _drop(caption),
    );
    // At the bottom the figures touch the top of their line. At the top they
    // end on the baseline, and Arabic letters go a little lower.
    final double numberDepth = bottom ? 1 : _capital + _drop(value) / 2;
    final double numberSize = _clearSize(
      _textWidth(_number(_probe, numberColor), direction),
      largest: 32 * dialScale(ring),
      smallest: 14,
      depth: (double size) => inset + _captionLine + size * numberDepth,
    );
    final List<Widget> lines = <Widget>[
      SizedBox(
        height: _captionLine,
        child: Text(
          caption,
          maxLines: 1,
          softWrap: false,
          style: _captionStyle(captionSize),
        ),
      ),
      Text.rich(_number(numberSize, numberColor), maxLines: 1, softWrap: false),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: rightEdge(direction),
      children: bottom ? lines.reversed.toList() : lines,
    );
  }

  /// The largest size that stays out of the ring. [depth] is how far the text
  /// reaches toward the middle of the ring from the top or bottom of the row.
  double _clearSize(
    double width, {
    required double largest,
    required double smallest,
    required double Function(double size) depth,
  }) {
    final double outer = ring / 2 - 2;
    for (var size = largest; size > smallest; size -= 0.25) {
      final double distance = ring / 2 - depth(size);
      final double stroke = math.sqrt(
        math.max(0, outer * outer - distance * distance),
      );
      if (width * size <= side + ring / 2 - stroke - 4) {
        return size;
      }
    }
    return smallest;
  }

  TextSpan _number(double size, Color color) {
    final TextStyle style = sessionNumberStyle(size).copyWith(color: color);
    final Match? word = _word.firstMatch(value);
    if (word == null) {
      return TextSpan(text: value, style: style);
    }
    return TextSpan(
      style: style,
      children: <InlineSpan>[
        TextSpan(text: value.substring(0, word.start)),
        // Small, so the numbers stay the thing that is read.
        TextSpan(
          text: word[0],
          style: TextStyle(fontSize: size / 2),
        ),
        TextSpan(text: value.substring(word.end)),
      ],
    );
  }

  static TextStyle _captionStyle(double size) => TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    height: _captionLine / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: size * 0.08,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
  );
}

/// Lines a column up on its right side. The corners beside the ring stay where
/// they are in a right-to-left language.
CrossAxisAlignment rightEdge(TextDirection direction) =>
    direction == TextDirection.rtl
    ? CrossAxisAlignment.start
    : CrossAxisAlignment.end;

/// Pulse and counters beside the ring.
TextStyle sessionNumberStyle(double size) => TextStyle(
  fontFamily: AppFonts.display,
  fontSize: size,
  height: 1,
  fontWeight: FontWeight.w700,
  letterSpacing: size * 0.04,
  fontVariations: const <FontVariation>[FontVariation('wght', 700)],
  fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
);

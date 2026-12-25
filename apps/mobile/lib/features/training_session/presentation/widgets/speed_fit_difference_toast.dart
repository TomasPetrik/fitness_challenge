import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

/// Large message after a Speed Fit attempt: how its time differs from the
/// attempt before. A faster one is green with a star-eyed smile.
///
/// It leaves by itself and lets taps through to the screen below.
class SpeedFitDifferenceToast extends StatefulWidget {
  const SpeedFitDifferenceToast({
    required this.difference,
    required this.onGone,
    super.key,
  });

  /// Negative when the last attempt was faster.
  final Duration difference;
  final VoidCallback onGone;

  static const Duration shownFor = Duration(seconds: 3);

  @override
  State<SpeedFitDifferenceToast> createState() =>
      _SpeedFitDifferenceToastState();
}

class _SpeedFitDifferenceToastState extends State<SpeedFitDifferenceToast> {
  static const Duration _entrance = Duration(milliseconds: 220);

  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SpeedFitDifferenceToast.shownFor, widget.onGone);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final bool night = palette.brightness == Brightness.dark;
    final bool faster = widget.difference.isNegative;
    final bool slower = widget.difference > Duration.zero;
    final Color fill = faster
        ? palette.live
        : slower
        ? palette.rest
        : palette.surfaceHighest;
    final Color ink = faster
        ? (night ? palette.canvas : palette.surfaceLow)
        : slower
        ? palette.onRest
        : palette.onSurface;
    final String amount = _amount(
      widget.difference.abs(),
      Localizations.localeOf(context).toString(),
    );
    final String sign = faster
        ? '−'
        : slower
        ? '+'
        : '';
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: const Alignment(0, -0.3),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : _entrance,
            curve: Curves.easeOut,
            builder: (BuildContext context, double shown, Widget? child) {
              return Opacity(
                opacity: shown,
                child: Transform.scale(scale: 0.9 + 0.1 * shown, child: child),
              );
            },
            child: Semantics(
              liveRegion: true,
              label: faster
                  ? l10n.speedFitFaster(amount)
                  : slower
                  ? l10n.speedFitSlower(amount)
                  : l10n.speedFitSameTime,
              excludeSemantics: true,
              child: Material(
                color: fill,
                elevation: 12,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: <Widget>[
                      if (faster)
                        CustomPaint(
                          size: const Size.square(96),
                          painter: _StarSmilePainter(face: ink, cut: fill),
                        ),
                      Text(
                        '$sign$amount',
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        style: Theme.of(
                          context,
                        ).textTheme.displayLarge?.copyWith(color: ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// `2.3 s`, or the clock from one minute up.
  static String _amount(Duration difference, String locale) {
    if (difference >= const Duration(minutes: 1)) {
      return speedFitClock(difference);
    }
    final String seconds = NumberFormat(
      '0.0',
      locale,
    ).format(difference.inMilliseconds / 1000);
    return '$seconds s';
  }
}

/// A smile with stars for eyes. Drawn, so it keeps the colors of the message
/// and looks the same on every phone.
class _StarSmilePainter extends CustomPainter {
  const _StarSmilePainter({required this.face, required this.cut});

  final Color face;

  /// Color of the eyes and the mouth.
  final Color cut;

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.shortestSide / 2;
    final Offset center = size.center(Offset.zero);
    final Paint cutPaint = Paint()..color = cut;
    canvas.drawCircle(center, radius, Paint()..color = face);
    for (final double side in <double>[-1, 1]) {
      canvas.drawPath(
        _star(center + Offset(side * radius * 0.4, -radius * 0.2), radius * 0.36),
        cutPaint,
      );
    }
    final Rect mouth = Rect.fromCenter(
      center: center + Offset(0, radius * 0.24),
      width: radius * 1.1,
      height: radius * 1.05,
    );
    canvas.drawPath(
      Path()
        ..addArc(mouth, 0, math.pi)
        ..close(),
      cutPaint,
    );
  }

  Path _star(Offset center, double radius) {
    final Path path = Path();
    for (var point = 0; point < 10; point++) {
      final double reach = point.isEven ? radius : radius * 0.45;
      final double angle = -math.pi / 2 + point * math.pi / 5;
      final Offset at = center + Offset.fromDirection(angle, reach);
      if (point == 0) {
        path.moveTo(at.dx, at.dy);
      } else {
        path.lineTo(at.dx, at.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_StarSmilePainter oldDelegate) {
    return oldDelegate.face != face || oldDelegate.cut != cut;
  }
}

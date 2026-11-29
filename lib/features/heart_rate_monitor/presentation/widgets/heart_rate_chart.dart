import 'dart:math' as math;

import 'package:flutter/material.dart';

class HeartRateChart extends StatelessWidget {
  const HeartRateChart({required this.samples, super.key});

  final List<int> samples;

  static const double height = 160;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _HeartRateChartPainter(
          samples: samples,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _HeartRateChartPainter extends CustomPainter {
  const _HeartRateChartPainter({required this.samples, required this.color});

  final List<int> samples;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty || size.isEmpty) {
      return;
    }
    final low = samples.reduce(math.min);
    final high = samples.reduce(math.max);
    final span = math.max(1, high - low);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var index = 0; index < samples.length; index++) {
      final x = samples.length == 1
          ? size.width / 2
          : size.width * index / (samples.length - 1);
      final y = size.height - ((samples[index] - low) / span) * size.height;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HeartRateChartPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.samples.length != samples.length ||
        (samples.isNotEmpty && oldDelegate.samples.last != samples.last);
  }
}

import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:flutter/material.dart';

/// Placeholder while the strap link and the first reading are still loading.
class HeartRateSkeleton extends StatefulWidget {
  const HeartRateSkeleton({
    this.showReadout = false,
    this.chartHeight,
    super.key,
  });

  final bool showReadout;
  final double? chartHeight;

  @override
  State<HeartRateSkeleton> createState() => _HeartRateSkeletonState();
}

class _HeartRateSkeletonState extends State<HeartRateSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    unawaited(_pulse.repeat(reverse: true));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_pulse),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.showReadout) ...<Widget>[
            _Bone(color: color, width: 96, height: 56),
            const SizedBox(height: 12),
          ],
          _Bone(
            color: color,
            height: widget.chartHeight ?? HeartRateChart.height,
          ),
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({required this.color, required this.height, this.width});

  final Color color;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

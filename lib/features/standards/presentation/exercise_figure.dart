import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/chroma_key_video.dart';
import 'package:flutter/material.dart';

const String _pullupVideo = 'assets/exercises/pullup.mp4';
const String _squatPullVideo = 'assets/exercises/squat_pull.mp4';
const String _dipsVideo = 'assets/exercises/dips.mp4';
const String _lungeVideo = 'assets/exercises/lunge.mp4';
const String _toesToBarVideo = 'assets/exercises/toes_to_bar.mp4';
const String _burpeePressVideo = 'assets/exercises/burpee_press.mp4';

/// Keyed clips play instead of the stick figure.
bool exercisePlaysClip(StandardMove move) {
  return _clipAsset(<StandardMove>[move]) != null;
}

String? _clipAsset(List<StandardMove> moves) {
  if (moves.length != 1) {
    return null;
  }
  return switch (moves.first) {
    StandardMove.goldChin ||
    StandardMove.speedFitPullUp ||
    StandardMove.strengthChin => _pullupVideo,
    StandardMove.goldSquatPull => _squatPullVideo,
    StandardMove.goldDips => _dipsVideo,
    StandardMove.goldLunge || StandardMove.speedFitLunge => _lungeVideo,
    StandardMove.goldToes => _toesToBarVideo,
    StandardMove.goldBurpee => _burpeePressVideo,
    _ => null,
  };
}

/// Loops [moves] in order. One move repeats that exercise.
///
/// A keyed clip plays its video instead of the stick figure.
class ExerciseFigure extends StatefulWidget {
  const ExerciseFigure({
    required this.color,
    required this.moves,
    this.width = 120,
    this.height = 132,
    super.key,
  });

  final Color color;
  final List<StandardMove> moves;
  final double width;
  final double height;

  @override
  State<ExerciseFigure> createState() => _ExerciseFigureState();
}

class _ExerciseFigureState extends State<ExerciseFigure>
    with SingleTickerProviderStateMixin {
  AnimationController? _cycle;

  @override
  void initState() {
    super.initState();
    if (_clipAsset(widget.moves) != null) {
      return;
    }
    final AnimationController cycle = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500 * math.max(widget.moves.length, 1)),
    );
    _cycle = cycle;
    unawaited(cycle.repeat());
  }

  @override
  void dispose() {
    _cycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = Size(widget.width, widget.height);
    final String? clip = _clipAsset(widget.moves);
    if (clip != null) {
      return SizedBox(
        width: size.width,
        height: size.height,
        child: ChromaKeyVideo(asset: clip),
      );
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: size,
        painter: _AthletePainter(
          progress: _cycle!,
          color: widget.color,
          moves: widget.moves,
        ),
      ),
    );
  }
}

class _AthletePainter extends CustomPainter {
  _AthletePainter({
    required this.progress,
    required this.color,
    required this.moves,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final List<StandardMove> moves;

  @override
  void paint(Canvas canvas, Size size) {
    if (moves.isEmpty) {
      return;
    }
    final scaled = progress.value * moves.length;
    final index = scaled.floor().clamp(0, moves.length - 1);
    final local = scaled - scaled.floor();
    final frames = _frames(moves[index]);
    final segment = local * frames.length;
    final frame = segment.floor() % frames.length;
    final along = Curves.easeInOut.transform(segment - segment.floor());
    final pose = _lerpPose(
      frames[frame],
      frames[(frame + 1) % frames.length],
      along,
    );
    _draw(canvas, size, pose, color);
  }

  @override
  bool shouldRepaint(covariant _AthletePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.moves != moves;
  }
}

class _Pose {
  const _Pose({
    required this.head,
    required this.hip,
    required this.handL,
    required this.handR,
    required this.footL,
    required this.footR,
    this.shoulderL,
    this.shoulderR,
    this.kneeL,
    this.kneeR,
    this.flareL = (0, 0),
    this.flareR = (0, 0),
    this.lines = const <((double, double), (double, double))>[],
    this.dots = const <(double, double)>[],
  });

  final (double, double) head;
  final (double, double) hip;
  final (double, double) handL;
  final (double, double) handR;
  final (double, double) footL;
  final (double, double) footR;
  final (double, double)? shoulderL;
  final (double, double)? shoulderR;
  final (double, double)? kneeL;
  final (double, double)? kneeR;
  final (double, double) flareL;
  final (double, double) flareR;
  final List<((double, double), (double, double))> lines;
  final List<(double, double)> dots;
}

_Pose _p({
  required (double, double) head,
  required (double, double) hip,
  required (double, double) handL,
  required (double, double) handR,
  required (double, double) footL,
  required (double, double) footR,
  (double, double)? shoulderL,
  (double, double)? shoulderR,
  (double, double)? kneeL,
  (double, double)? kneeR,
  (double, double) flareL = (0, 0),
  (double, double) flareR = (0, 0),
  List<((double, double), (double, double))> lines = const [],
  List<(double, double)> dots = const [],
}) {
  return _Pose(
    head: head,
    hip: hip,
    handL: handL,
    handR: handR,
    footL: footL,
    footR: footR,
    shoulderL: shoulderL,
    shoulderR: shoulderR,
    kneeL: kneeL,
    kneeR: kneeR,
    flareL: flareL,
    flareR: flareR,
    lines: lines,
    dots: dots,
  );
}

const _bar = <((double, double), (double, double))>[
  ((0.14, 0.14), (0.86, 0.14)),
  ((0.18, 0.06), (0.18, 0.14)),
  ((0.82, 0.06), (0.82, 0.14)),
];

const _parallel = <((double, double), (double, double))>[
  ((0.08, 0.40), (0.38, 0.40)),
  ((0.62, 0.40), (0.92, 0.40)),
  ((0.12, 0.40), (0.12, 0.52)),
  ((0.88, 0.40), (0.88, 0.52)),
];

const _bench = <((double, double), (double, double))>[
  ((0.08, 0.46), (0.52, 0.46)),
  ((0.14, 0.46), (0.14, 0.58)),
  ((0.46, 0.46), (0.46, 0.58)),
];

List<_Pose> _frames(StandardMove move) {
  return switch (move) {
    StandardMove.goldChin => _chinUp(prone: true),
    StandardMove.goldSquatPull => _squatPull(),
    StandardMove.goldDips => _barDips(),
    StandardMove.goldLunge => _walkingLunge(),
    StandardMove.goldToes => _toesToBar(),
    StandardMove.goldBurpee => _burpeePress(),
    StandardMove.silverRow => _invertedRow(),
    StandardMove.silverHexSquat => _hexSquat(),
    StandardMove.silverBenchDip => _benchDip(),
    StandardMove.silverLunge => _splitLunge(bells: true),
    StandardMove.silverSitUp => _sitUp(plate: true, touchFeet: false),
    StandardMove.silverSnatch => _snatch(),
    StandardMove.bronzeChin => _heelsChin(),
    StandardMove.bronzeSquat => _kbSquat(),
    StandardMove.bronzePushUp => _pushUp(),
    StandardMove.bronzeLunge => _reverseLunge(),
    StandardMove.bronzeSitUp => _sitUp(plate: false, touchFeet: true),
    StandardMove.bronzeSwing => _swing(),
    StandardMove.strengthChin => _weightedChin(),
    StandardMove.strengthDip => _weightedDip(),
    StandardMove.strengthDeadlift => _deadlift(),
    StandardMove.strengthSquat => _barbellSquat(),
    StandardMove.speedFitBurpee => _speedFitBurpee(),
    StandardMove.speedFitPullUp => _speedFitPullUp(),
    StandardMove.speedFitLunge => _speedFitLunge(),
  };
}

List<((double, double), (double, double))> _plate(double x, double y) {
  const w = 0.07;
  const h = 0.045;
  return <((double, double), (double, double))>[
    ((x - w, y - h), (x + w, y - h)),
    ((x + w, y - h), (x + w, y + h)),
    ((x + w, y + h), (x - w, y + h)),
    ((x - w, y + h), (x - w, y - h)),
  ];
}

List<_Pose> _weightedChin() {
  final hang = _chinUp(prone: true).first;
  final top = _chinUp(prone: true).last;
  return <_Pose>[
    _withLoad(hang, plate: (0.50, 0.80)),
    _withLoad(top, plate: (0.50, 0.56)),
  ];
}

List<_Pose> _weightedDip() {
  final frames = _barDips();
  return <_Pose>[
    _withLoad(frames.first, plate: (0.62, 0.62)),
    _withLoad(frames.last, plate: (0.64, 0.78)),
  ];
}

_Pose _withLoad(_Pose pose, {required (double, double) plate}) {
  return _p(
    head: pose.head,
    hip: pose.hip,
    handL: pose.handL,
    handR: pose.handR,
    footL: pose.footL,
    footR: pose.footR,
    shoulderL: pose.shoulderL,
    shoulderR: pose.shoulderR,
    kneeL: pose.kneeL,
    kneeR: pose.kneeR,
    flareL: pose.flareL,
    flareR: pose.flareR,
    lines: <((double, double), (double, double))>[
      ...pose.lines,
      (pose.hip, plate),
      ..._plate(plate.$1, plate.$2),
    ],
    dots: pose.dots,
  );
}

List<_Pose> _deadlift() {
  const plates = <(double, double)>[(0.30, 0.88), (0.70, 0.88)];
  final down = _p(
    head: (0.62, 0.36),
    hip: (0.48, 0.52),
    handL: (0.42, 0.84),
    handR: (0.58, 0.84),
    footL: (0.40, 0.92),
    footR: (0.60, 0.92),
    kneeL: (0.40, 0.72),
    kneeR: (0.60, 0.72),
    shoulderL: (0.58, 0.48),
    shoulderR: (0.66, 0.46),
    lines: const <((double, double), (double, double))>[
      ((0.28, 0.86), (0.72, 0.86)),
    ],
    dots: plates,
  );
  final up = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.42, 0.62),
    handR: (0.58, 0.62),
    footL: (0.42, 0.92),
    footR: (0.58, 0.92),
    kneeL: (0.44, 0.70),
    kneeR: (0.56, 0.70),
    lines: const <((double, double), (double, double))>[
      ((0.30, 0.62), (0.70, 0.62)),
    ],
    dots: const <(double, double)>[(0.30, 0.62), (0.70, 0.62)],
  );
  return <_Pose>[down, up];
}

List<_Pose> _barbellSquat() {
  final stand = _p(
    head: (0.50, 0.16),
    hip: (0.50, 0.48),
    handL: (0.34, 0.26),
    handR: (0.66, 0.26),
    footL: (0.40, 0.92),
    footR: (0.60, 0.92),
    kneeL: (0.44, 0.70),
    kneeR: (0.56, 0.70),
    lines: const <((double, double), (double, double))>[
      ((0.22, 0.26), (0.78, 0.26)),
    ],
    dots: const <(double, double)>[(0.22, 0.26), (0.78, 0.26)],
  );
  final squat = _p(
    head: (0.50, 0.34),
    hip: (0.50, 0.62),
    handL: (0.32, 0.44),
    handR: (0.68, 0.44),
    footL: (0.32, 0.92),
    footR: (0.68, 0.92),
    kneeL: (0.24, 0.74),
    kneeR: (0.76, 0.74),
    shoulderL: (0.38, 0.46),
    shoulderR: (0.62, 0.46),
    lines: const <((double, double), (double, double))>[
      ((0.20, 0.44), (0.80, 0.44)),
    ],
    dots: const <(double, double)>[(0.20, 0.44), (0.80, 0.44)],
  );
  return <_Pose>[stand, squat];
}

/// Dumbbells stay in the hands: squat, plank, then standing.
List<_Pose> _speedFitBurpee() {
  final squat = _p(
    head: (0.50, 0.30),
    hip: (0.50, 0.58),
    handL: (0.30, 0.78),
    handR: (0.70, 0.78),
    footL: (0.34, 0.92),
    footR: (0.66, 0.92),
    kneeL: (0.26, 0.74),
    kneeR: (0.74, 0.74),
    shoulderL: (0.40, 0.42),
    shoulderR: (0.60, 0.42),
    dots: const <(double, double)>[(0.28, 0.84), (0.72, 0.84)],
  );
  final plank = _p(
    head: (0.16, 0.40),
    hip: (0.56, 0.48),
    handL: (0.26, 0.62),
    handR: (0.38, 0.62),
    footL: (0.84, 0.50),
    footR: (0.94, 0.52),
    shoulderL: (0.22, 0.46),
    shoulderR: (0.32, 0.46),
    dots: const <(double, double)>[(0.24, 0.68), (0.40, 0.68)],
  );
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.34, 0.60),
    handR: (0.66, 0.60),
    footL: (0.42, 0.92),
    footR: (0.58, 0.92),
    kneeL: (0.44, 0.70),
    kneeR: (0.56, 0.70),
    dots: const <(double, double)>[(0.32, 0.66), (0.68, 0.66)],
  );
  return <_Pose>[squat, plank, stand];
}

/// Dead hang, then the chin clears the bar.
List<_Pose> _speedFitPullUp() {
  final hang = _p(
    head: (0.50, 0.34),
    hip: (0.50, 0.62),
    handL: (0.36, 0.12),
    handR: (0.64, 0.12),
    footL: (0.46, 0.92),
    footR: (0.56, 0.92),
    kneeL: (0.46, 0.78),
    kneeR: (0.56, 0.78),
    lines: _bar,
  );
  final chin = _p(
    head: (0.50, 0.06),
    hip: (0.50, 0.38),
    handL: (0.36, 0.16),
    handR: (0.64, 0.16),
    footL: (0.44, 0.68),
    footR: (0.58, 0.68),
    kneeL: (0.42, 0.54),
    kneeR: (0.60, 0.54),
    shoulderL: (0.38, 0.22),
    shoulderR: (0.62, 0.22),
    flareL: (-0.06, 0.04),
    flareR: (0.06, 0.04),
    lines: _bar,
  );
  return <_Pose>[hang, chin];
}

/// Barbell stays on the shoulders through the lunge.
List<_Pose> _speedFitLunge() {
  const bar = <((double, double), (double, double))>[
    ((0.28, 0.26), (0.72, 0.26)),
  ];
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.48),
    handL: (0.34, 0.26),
    handR: (0.66, 0.26),
    footL: (0.44, 0.92),
    footR: (0.56, 0.92),
    kneeL: (0.45, 0.70),
    kneeR: (0.55, 0.70),
    lines: bar,
    dots: const <(double, double)>[(0.28, 0.26), (0.72, 0.26)],
  );
  final lunge = _p(
    head: (0.54, 0.22),
    hip: (0.50, 0.58),
    handL: (0.36, 0.34),
    handR: (0.68, 0.34),
    footL: (0.28, 0.92),
    footR: (0.76, 0.92),
    kneeL: (0.34, 0.80),
    kneeR: (0.66, 0.72),
    shoulderL: (0.42, 0.34),
    shoulderR: (0.62, 0.34),
    lines: const <((double, double), (double, double))>[
      ((0.30, 0.34), (0.74, 0.34)),
    ],
    dots: const <(double, double)>[(0.30, 0.34), (0.74, 0.34)],
  );
  return <_Pose>[stand, lunge];
}

List<_Pose> _chinUp({required bool prone}) {
  final hands = prone
      ? ((0.34, 0.14), (0.66, 0.14))
      : ((0.42, 0.14), (0.58, 0.14));
  final hang = _p(
    head: (0.50, 0.36),
    hip: (0.50, 0.64),
    handL: hands.$1,
    handR: hands.$2,
    footL: (0.46, 0.92),
    footR: (0.56, 0.92),
    kneeL: (0.46, 0.78),
    kneeR: (0.55, 0.78),
    lines: _bar,
  );
  final top = _p(
    head: (0.50, 0.08),
    hip: (0.50, 0.40),
    handL: hands.$1,
    handR: hands.$2,
    footL: (0.44, 0.70),
    footR: (0.56, 0.70),
    kneeL: (0.42, 0.56),
    kneeR: (0.58, 0.56),
    shoulderL: (0.38, 0.22),
    shoulderR: (0.62, 0.22),
    flareL: (-0.08, 0.02),
    flareR: (0.08, 0.02),
    lines: _bar,
  );
  return <_Pose>[hang, top];
}

List<_Pose> _squatPull() {
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.46, 0.62),
    handR: (0.54, 0.62),
    footL: (0.40, 0.92),
    footR: (0.60, 0.92),
    kneeL: (0.42, 0.70),
    kneeR: (0.58, 0.70),
    dots: const <(double, double)>[(0.50, 0.70)],
  );
  final squat = _p(
    head: (0.50, 0.30),
    hip: (0.50, 0.58),
    handL: (0.42, 0.40),
    handR: (0.58, 0.40),
    footL: (0.36, 0.92),
    footR: (0.64, 0.92),
    kneeL: (0.30, 0.74),
    kneeR: (0.70, 0.74),
    shoulderL: (0.40, 0.40),
    shoulderR: (0.60, 0.40),
    dots: const <(double, double)>[(0.50, 0.46)],
  );
  return <_Pose>[stand, squat];
}

List<_Pose> _barDips() {
  final top = _p(
    head: (0.42, 0.16),
    hip: (0.62, 0.46),
    handL: (0.30, 0.40),
    handR: (0.70, 0.40),
    footL: (0.82, 0.58),
    footR: (0.90, 0.60),
    kneeL: (0.74, 0.52),
    kneeR: (0.80, 0.54),
    shoulderL: (0.36, 0.28),
    shoulderR: (0.58, 0.28),
    lines: _parallel,
  );
  final bottom = _p(
    head: (0.42, 0.30),
    hip: (0.64, 0.62),
    handL: (0.30, 0.40),
    handR: (0.70, 0.40),
    footL: (0.84, 0.70),
    footR: (0.92, 0.72),
    kneeL: (0.76, 0.66),
    kneeR: (0.82, 0.68),
    shoulderL: (0.34, 0.50),
    shoulderR: (0.62, 0.50),
    flareL: (-0.08, 0.04),
    flareR: (0.08, 0.04),
    lines: _parallel,
  );
  return <_Pose>[top, bottom];
}

List<_Pose> _walkingLunge() {
  const bar = <((double, double), (double, double))>[
    ((0.30, 0.24), (0.70, 0.24)),
  ];
  final stand = _p(
    head: (0.50, 0.14),
    hip: (0.50, 0.48),
    handL: (0.36, 0.24),
    handR: (0.64, 0.24),
    footL: (0.44, 0.92),
    footR: (0.56, 0.92),
    kneeL: (0.45, 0.70),
    kneeR: (0.55, 0.70),
    lines: bar,
  );
  final step = _p(
    head: (0.56, 0.20),
    hip: (0.52, 0.56),
    handL: (0.40, 0.30),
    handR: (0.68, 0.30),
    footL: (0.30, 0.92),
    footR: (0.74, 0.92),
    kneeL: (0.36, 0.78),
    kneeR: (0.68, 0.74),
    lines: const <((double, double), (double, double))>[
      ((0.36, 0.30), (0.74, 0.30)),
    ],
  );
  return <_Pose>[stand, step];
}

List<_Pose> _toesToBar() {
  final hang = _p(
    head: (0.50, 0.34),
    hip: (0.50, 0.58),
    handL: (0.38, 0.14),
    handR: (0.62, 0.14),
    footL: (0.46, 0.90),
    footR: (0.56, 0.90),
    kneeL: (0.46, 0.74),
    kneeR: (0.55, 0.74),
    lines: _bar,
  );
  final toes = _p(
    head: (0.50, 0.40),
    hip: (0.50, 0.48),
    handL: (0.38, 0.14),
    handR: (0.62, 0.14),
    footL: (0.42, 0.16),
    footR: (0.58, 0.16),
    kneeL: (0.34, 0.30),
    kneeR: (0.66, 0.30),
    lines: _bar,
  );
  return <_Pose>[hang, toes];
}

List<_Pose> _burpeePress() {
  final stand = _p(
    head: (0.50, 0.14),
    hip: (0.50, 0.46),
    handL: (0.38, 0.58),
    handR: (0.62, 0.58),
    footL: (0.42, 0.92),
    footR: (0.58, 0.92),
    dots: const <(double, double)>[(0.38, 0.64), (0.62, 0.64)],
  );
  final down = _p(
    head: (0.22, 0.46),
    hip: (0.58, 0.50),
    handL: (0.30, 0.64),
    handR: (0.40, 0.64),
    footL: (0.84, 0.52),
    footR: (0.92, 0.54),
    dots: const <(double, double)>[(0.30, 0.70), (0.40, 0.70)],
  );
  final press = _p(
    head: (0.50, 0.28),
    hip: (0.50, 0.52),
    handL: (0.40, 0.08),
    handR: (0.60, 0.08),
    footL: (0.42, 0.92),
    footR: (0.58, 0.92),
    dots: const <(double, double)>[(0.40, 0.04), (0.60, 0.04)],
  );
  return <_Pose>[stand, down, press];
}

List<_Pose> _invertedRow() {
  final low = _p(
    head: (0.28, 0.58),
    hip: (0.62, 0.66),
    handL: (0.36, 0.24),
    handR: (0.50, 0.24),
    footL: (0.86, 0.74),
    footR: (0.94, 0.76),
    shoulderL: (0.34, 0.56),
    shoulderR: (0.42, 0.58),
    lines: const <((double, double), (double, double))>[
      ((0.20, 0.24), (0.70, 0.24)),
      ((0.24, 0.12), (0.24, 0.24)),
    ],
  );
  final high = _p(
    head: (0.40, 0.32),
    hip: (0.66, 0.52),
    handL: (0.36, 0.24),
    handR: (0.50, 0.24),
    footL: (0.86, 0.70),
    footR: (0.94, 0.72),
    shoulderL: (0.38, 0.32),
    shoulderR: (0.50, 0.34),
    flareL: (0.0, 0.08),
    flareR: (0.06, 0.08),
    lines: const <((double, double), (double, double))>[
      ((0.20, 0.24), (0.70, 0.24)),
      ((0.24, 0.12), (0.24, 0.24)),
    ],
  );
  return <_Pose>[low, high];
}

List<_Pose> _hexSquat() {
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.34, 0.58),
    handR: (0.66, 0.58),
    footL: (0.36, 0.92),
    footR: (0.64, 0.92),
    dots: const <(double, double)>[(0.28, 0.62), (0.72, 0.62)],
  );
  final squat = _p(
    head: (0.50, 0.28),
    hip: (0.50, 0.60),
    handL: (0.36, 0.74),
    handR: (0.64, 0.74),
    footL: (0.32, 0.92),
    footR: (0.68, 0.92),
    kneeL: (0.26, 0.74),
    kneeR: (0.74, 0.74),
    dots: const <(double, double)>[(0.28, 0.80), (0.72, 0.80)],
  );
  return <_Pose>[stand, squat];
}

List<_Pose> _benchDip() {
  final top = _p(
    head: (0.36, 0.22),
    hip: (0.70, 0.42),
    handL: (0.28, 0.46),
    handR: (0.42, 0.46),
    footL: (0.86, 0.58),
    footR: (0.94, 0.60),
    kneeL: (0.78, 0.50),
    kneeR: (0.84, 0.52),
    shoulderL: (0.30, 0.34),
    shoulderR: (0.44, 0.34),
    lines: _bench,
  );
  final bottom = _p(
    head: (0.34, 0.36),
    hip: (0.68, 0.62),
    handL: (0.28, 0.46),
    handR: (0.42, 0.46),
    footL: (0.86, 0.70),
    footR: (0.94, 0.72),
    kneeL: (0.78, 0.64),
    kneeR: (0.84, 0.66),
    shoulderL: (0.26, 0.56),
    shoulderR: (0.46, 0.56),
    flareL: (-0.06, 0.02),
    flareR: (0.06, 0.02),
    lines: _bench,
  );
  return <_Pose>[top, bottom];
}

List<_Pose> _splitLunge({required bool bells}) {
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.38, 0.56),
    handR: (0.62, 0.56),
    footL: (0.44, 0.92),
    footR: (0.56, 0.92),
    dots: bells
        ? const <(double, double)>[(0.36, 0.64), (0.64, 0.64)]
        : const <(double, double)>[],
  );
  final lunge = _p(
    head: (0.52, 0.20),
    hip: (0.50, 0.55),
    handL: (0.38, 0.62),
    handR: (0.62, 0.62),
    footL: (0.34, 0.92),
    footR: (0.70, 0.92),
    kneeL: (0.40, 0.78),
    kneeR: (0.64, 0.74),
    dots: bells
        ? const <(double, double)>[(0.36, 0.70), (0.64, 0.70)]
        : const <(double, double)>[],
  );
  return <_Pose>[stand, lunge];
}

List<_Pose> _sitUp({required bool plate, required bool touchFeet}) {
  final lie = _p(
    head: (0.18, 0.62),
    hip: (0.46, 0.70),
    handL: plate ? (0.34, 0.64) : (0.22, 0.66),
    handR: plate ? (0.44, 0.64) : (0.30, 0.66),
    footL: touchFeet ? (0.78, 0.58) : (0.82, 0.78),
    footR: touchFeet ? (0.88, 0.58) : (0.90, 0.78),
    kneeL: (0.64, 0.52),
    kneeR: (0.72, 0.52),
    dots: plate ? const <(double, double)>[(0.40, 0.68)] : const [],
    lines: const <((double, double), (double, double))>[
      ((0.10, 0.78), (0.96, 0.78)),
    ],
  );
  final up = _p(
    head: (0.42, 0.24),
    hip: (0.46, 0.68),
    handL: touchFeet ? (0.70, 0.50) : (0.38, 0.40),
    handR: touchFeet ? (0.80, 0.50) : (0.50, 0.40),
    footL: lie.footL,
    footR: lie.footR,
    kneeL: lie.kneeL,
    kneeR: lie.kneeR,
    shoulderL: (0.38, 0.36),
    shoulderR: (0.50, 0.36),
    dots: plate ? const <(double, double)>[(0.44, 0.46)] : const [],
    lines: lie.lines,
  );
  return <_Pose>[lie, up];
}

List<_Pose> _snatch() {
  final floor = _p(
    head: (0.42, 0.40),
    hip: (0.50, 0.58),
    handL: (0.56, 0.78),
    handR: (0.36, 0.50),
    footL: (0.38, 0.92),
    footR: (0.64, 0.92),
    kneeL: (0.40, 0.74),
    kneeR: (0.60, 0.74),
    dots: const <(double, double)>[(0.56, 0.84)],
  );
  final lock = _p(
    head: (0.50, 0.24),
    hip: (0.50, 0.50),
    handL: (0.58, 0.06),
    handR: (0.40, 0.36),
    footL: (0.42, 0.92),
    footR: (0.58, 0.92),
    dots: const <(double, double)>[(0.62, 0.10)],
  );
  return <_Pose>[floor, lock];
}

List<_Pose> _heelsChin() {
  final hang = _p(
    head: (0.30, 0.50),
    hip: (0.62, 0.64),
    handL: (0.40, 0.30),
    handR: (0.54, 0.30),
    footL: (0.82, 0.90),
    footR: (0.90, 0.90),
    kneeL: (0.74, 0.78),
    kneeR: (0.80, 0.78),
    lines: const <((double, double), (double, double))>[
      ((0.22, 0.30), (0.70, 0.30)),
      ((0.26, 0.18), (0.26, 0.30)),
    ],
  );
  final chest = _p(
    head: (0.46, 0.34),
    hip: (0.68, 0.56),
    handL: (0.40, 0.30),
    handR: (0.54, 0.30),
    footL: (0.82, 0.90),
    footR: (0.90, 0.90),
    kneeL: (0.76, 0.74),
    kneeR: (0.82, 0.74),
    shoulderL: (0.42, 0.38),
    shoulderR: (0.54, 0.38),
    flareL: (-0.04, 0.06),
    flareR: (0.06, 0.06),
    lines: hang.lines,
  );
  return <_Pose>[hang, chest];
}

List<_Pose> _kbSquat() {
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.44, 0.36),
    handR: (0.56, 0.36),
    footL: (0.40, 0.92),
    footR: (0.60, 0.92),
    dots: const <(double, double)>[(0.50, 0.42)],
  );
  final down = _p(
    head: (0.50, 0.32),
    hip: (0.50, 0.60),
    handL: (0.46, 0.78),
    handR: (0.54, 0.78),
    footL: (0.34, 0.92),
    footR: (0.66, 0.92),
    kneeL: (0.28, 0.74),
    kneeR: (0.72, 0.74),
    dots: const <(double, double)>[(0.50, 0.88)],
  );
  return <_Pose>[stand, down];
}

List<_Pose> _pushUp() {
  final high = _p(
    head: (0.18, 0.40),
    hip: (0.58, 0.46),
    handL: (0.28, 0.62),
    handR: (0.38, 0.62),
    footL: (0.86, 0.50),
    footR: (0.94, 0.52),
    lines: const <((double, double), (double, double))>[
      ((0.08, 0.70), (0.96, 0.70)),
    ],
  );
  final low = _p(
    head: (0.18, 0.52),
    hip: (0.58, 0.56),
    handL: (0.28, 0.64),
    handR: (0.38, 0.64),
    footL: (0.86, 0.58),
    footR: (0.94, 0.60),
    shoulderL: (0.24, 0.54),
    shoulderR: (0.36, 0.56),
    flareL: (-0.02, -0.10),
    flareR: (0.08, -0.10),
    lines: high.lines,
  );
  return <_Pose>[high, low];
}

List<_Pose> _reverseLunge() {
  final stand = _p(
    head: (0.50, 0.12),
    hip: (0.50, 0.46),
    handL: (0.44, 0.30),
    handR: (0.56, 0.30),
    footL: (0.44, 0.92),
    footR: (0.56, 0.92),
    dots: const <(double, double)>[(0.50, 0.34)],
  );
  final back = _p(
    head: (0.48, 0.22),
    hip: (0.50, 0.56),
    handL: (0.44, 0.38),
    handR: (0.56, 0.38),
    footL: (0.28, 0.92),
    footR: (0.68, 0.92),
    kneeL: (0.36, 0.86),
    kneeR: (0.62, 0.72),
    dots: const <(double, double)>[(0.50, 0.42)],
  );
  return <_Pose>[stand, back];
}

List<_Pose> _swing() {
  final hike = _p(
    head: (0.46, 0.36),
    hip: (0.52, 0.55),
    handL: (0.46, 0.70),
    handR: (0.54, 0.70),
    footL: (0.38, 0.92),
    footR: (0.64, 0.92),
    kneeL: (0.40, 0.74),
    kneeR: (0.60, 0.74),
    dots: const <(double, double)>[(0.50, 0.82)],
  );
  final overhead = _p(
    head: (0.50, 0.24),
    hip: (0.50, 0.50),
    handL: (0.42, 0.06),
    handR: (0.58, 0.06),
    footL: (0.40, 0.92),
    footR: (0.60, 0.92),
    dots: const <(double, double)>[(0.50, 0.02)],
  );
  return <_Pose>[hike, overhead];
}

_Pose _lerpPose(_Pose a, _Pose b, double t) {
  (double, double) m((double, double) p, (double, double) q) {
    return (p.$1 + (q.$1 - p.$1) * t, p.$2 + (q.$2 - p.$2) * t);
  }

  (double, double)? mn((double, double)? p, (double, double)? q) {
    if (p == null && q == null) {
      return null;
    }
    return m(p ?? q!, q ?? p!);
  }

  final lineCount = math.max(a.lines.length, b.lines.length);
  final dotCount = math.max(a.dots.length, b.dots.length);
  return _Pose(
    head: m(a.head, b.head),
    hip: m(a.hip, b.hip),
    handL: m(a.handL, b.handL),
    handR: m(a.handR, b.handR),
    footL: m(a.footL, b.footL),
    footR: m(a.footR, b.footR),
    shoulderL: mn(a.shoulderL, b.shoulderL),
    shoulderR: mn(a.shoulderR, b.shoulderR),
    kneeL: mn(a.kneeL, b.kneeL),
    kneeR: mn(a.kneeR, b.kneeR),
    flareL: m(a.flareL, b.flareL),
    flareR: m(a.flareR, b.flareR),
    lines: <((double, double), (double, double))>[
      for (var i = 0; i < lineCount; i++)
        (
          m(
            i < a.lines.length ? a.lines[i].$1 : b.lines[i].$1,
            i < b.lines.length ? b.lines[i].$1 : a.lines[i].$1,
          ),
          m(
            i < a.lines.length ? a.lines[i].$2 : b.lines[i].$2,
            i < b.lines.length ? b.lines[i].$2 : a.lines[i].$2,
          ),
        ),
    ],
    dots: <(double, double)>[
      for (var i = 0; i < dotCount; i++)
        m(
          i < a.dots.length ? a.dots[i] : b.dots[i],
          i < b.dots.length ? b.dots[i] : a.dots[i],
        ),
    ],
  );
}

void _draw(Canvas canvas, Size size, _Pose pose, Color color) {
  Offset at((double, double) point) {
    return Offset(point.$1 * size.width, point.$2 * size.height);
  }

  final rig = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(2.2, size.shortestSide * 0.045)
    ..strokeCap = StrokeCap.round
    ..color = color.withValues(alpha: 0.55);
  final limb = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(2.8, size.shortestSide * 0.06)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;
  for (final line in pose.lines) {
    canvas.drawLine(at(line.$1), at(line.$2), rig);
  }
  final weight = math.max(3.0, size.shortestSide * 0.055);
  for (final dot in pose.dots) {
    canvas.drawCircle(at(dot), weight, Paint()..color = color);
  }

  final head = at(pose.head);
  final hip = at(pose.hip);
  final spine = hip - head;
  final length = spine.distance;
  final down = length == 0 ? const Offset(0, 1) : spine / length;
  final side = Offset(-down.dy, down.dx);
  final shoulderL = pose.shoulderL == null
      ? head + down * (size.height * 0.08) - side * (size.width * 0.08)
      : at(pose.shoulderL!);
  final shoulderR = pose.shoulderR == null
      ? head + down * (size.height * 0.08) + side * (size.width * 0.08)
      : at(pose.shoulderR!);
  final handL = at(pose.handL);
  final handR = at(pose.handR);
  final footL = at(pose.footL);
  final footR = at(pose.footR);
  final kneeL = pose.kneeL == null
      ? Offset.lerp(hip, footL, 0.5)!
      : at(pose.kneeL!);
  final kneeR = pose.kneeR == null
      ? Offset.lerp(hip, footR, 0.5)!
      : at(pose.kneeR!);

  _arm(canvas, handL, shoulderL, pose.flareL, size, limb);
  _arm(canvas, handR, shoulderR, pose.flareR, size, limb);
  canvas.drawLine(Offset.lerp(shoulderL, shoulderR, 0.5)!, hip, limb);
  canvas.drawLine(hip, kneeL, limb);
  canvas.drawLine(kneeL, footL, limb);
  canvas.drawLine(hip, kneeR, limb);
  canvas.drawLine(kneeR, footR, limb);
  canvas.drawCircle(
    head,
    math.max(3.5, size.shortestSide * 0.07),
    Paint()..color = color,
  );
}

void _arm(
  Canvas canvas,
  Offset hand,
  Offset shoulder,
  (double, double) flare,
  Size size,
  Paint paint,
) {
  final elbow = Offset(
    (hand.dx + shoulder.dx) / 2 + flare.$1 * size.width,
    (hand.dy + shoulder.dy) / 2 + flare.$2 * size.height,
  );
  final path = Path()
    ..moveTo(hand.dx, hand.dy)
    ..lineTo(elbow.dx, elbow.dy)
    ..lineTo(shoulder.dx, shoulder.dy);
  canvas.drawPath(path, paint);
}

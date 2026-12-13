import 'package:flutter/material.dart';

/// Tactical HUD card frame shared by the training dashboard and history feed.
BoxDecoration hudCardDecoration({
  required Color accent,
  required bool night,
}) {
  final base = night ? const Color(0xFF141923) : Colors.white;
  final List<BoxShadow> shadows;
  if (night) {
    shadows = <BoxShadow>[
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.65),
        blurRadius: 24,
        offset: const Offset(0, 8),
        spreadRadius: -8,
      ),
    ];
  } else {
    shadows = <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
        spreadRadius: -4,
      ),
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.04),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }
  final glow = Color.alphaBlend(
    accent.withValues(alpha: night ? 0.16 : 0.08),
    base,
  );
  return BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    color: base,
    border: Border.all(
      color: accent.withValues(alpha: night ? 0.34 : 0.28),
    ),
    boxShadow: shadows,
    gradient: RadialGradient(
      center: const Alignment(0.82, -0.72),
      radius: 1.05,
      colors: <Color>[glow, base],
      stops: const <double>[0, 0.6],
    ),
  );
}
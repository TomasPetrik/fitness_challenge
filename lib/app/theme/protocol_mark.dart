import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter/material.dart';

/// The one color a protocol uses on straps, badges, and other marks.
Color protocolMarkColor(TrainingKind kind, AppPalette palette) {
  return switch (kind) {
    TrainingKind.gold => palette.amber,
    TrainingKind.silver => _silver,
    TrainingKind.bronze => _bronze,
    TrainingKind.emom => _emom,
    TrainingKind.speedFit => palette.zone2,
    TrainingKind.cardio || TrainingKind.lightCardio => palette.rest,
    TrainingKind.strength => _strength,
  };
}

const Color _silver = Color(0xFF8E99A8);
const Color _bronze = Color(0xFFB87333);
const Color _emom = Color(0xFFEA580C);
const Color _strength = Color(0xFF818CF8);

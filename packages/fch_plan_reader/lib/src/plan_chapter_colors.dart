import 'package:flutter/material.dart';

/// Fixed chapter-rail palette: gray, purple, green, yellow, red, brown, violet.
abstract final class PlanChapterColors {
  static const Color gray = Color(0xFF8E99A8);
  static const Color purple = Color(0xFFA78BFA);
  static const Color green = Color(0xFF7AD138);
  static const Color yellow = Color(0xFFF8CA22);
  static const Color red = Color(0xFFE31C23);
  static const Color brown = Color(0xFFB87333);
  static const Color violet = Color(0xFF7C3AED);

  static const List<Color> all = <Color>[
    gray,
    purple,
    green,
    yellow,
    red,
    brown,
    violet,
  ];

  static Color forGroup(int group) {
    if (group < 0) {
      return gray;
    }
    return all[group % all.length];
  }

  /// Intro chapter marker (top rail dot): white in dark mode, black in light mode.
  static Color introMarkerColor(Brightness brightness) {
    return brightness == Brightness.dark ? Colors.white : Colors.black;
  }
}
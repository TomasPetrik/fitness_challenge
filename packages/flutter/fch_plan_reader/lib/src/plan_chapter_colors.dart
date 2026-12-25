import 'package:flutter/material.dart';

/// Chapter-rail palette. Every chapter and appendix of the program has its own
/// color, and neighbors on the rail differ the most.
abstract final class PlanChapterColors {
  static const Color gray = Color(0xFF8E99A8);

  /// Colors of groups 1, 2, 3… in reading order.
  static const List<Color> chapters = <Color>[
    Color(0xFFA78BFA), // purple
    Color(0xFF7AD138), // green
    Color(0xFFF8CA22), // yellow
    Color(0xFFE31C23), // red
    Color(0xFF8A5A34), // brown
    Color(0xFF2F6BFF), // blue
    Color(0xFFFF8A1F), // orange
    Color(0xFF12B5A6), // teal
    Color(0xFFF472B6), // pink
    Color(0xFF5CC8FF), // sky
    Color(0xFF8C8C1A), // olive
    Color(0xFFB31FD1), // magenta
    Color(0xFF1B7F3B), // dark green
    Color(0xFFFFB59E), // peach
    gray,
  ];

  /// Group 0 is the intro. Longer plans start the palette again.
  static Color forGroup(int group) {
    if (group <= 0) {
      return gray;
    }
    return chapters[(group - 1) % chapters.length];
  }

  /// Intro chapter marker (top rail dot): white in dark mode, black in light mode.
  static Color introMarkerColor(Brightness brightness) {
    return brightness == Brightness.dark ? Colors.white : Colors.black;
  }
}

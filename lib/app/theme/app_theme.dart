import 'package:flutter/material.dart';

/// App-wide theme. Visual tokens belong here, not in individual widgets.
abstract final class AppTheme {
  static final ThemeData light = ThemeData(useMaterial3: true);
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom tab visibility while reading the owned plan on the Program tab.
final programTabBottomBarVisibleProvider =
    NotifierProvider<ProgramTabBottomBarVisible, bool>(
      ProgramTabBottomBarVisible.new,
    );

class ProgramTabBottomBarVisible extends Notifier<bool> {
  @override
  bool build() => true;

  void show() {
    if (!state) {
      state = true;
    }
  }

  void hide() {
    if (state) {
      state = false;
    }
  }
}

/// Requests to show the plan calculator. Each one puts the reader back on its
/// first page, where the calculator is.
final programCalculatorRequestProvider =
    NotifierProvider<ProgramCalculatorRequest, int>(
      ProgramCalculatorRequest.new,
    );

class ProgramCalculatorRequest extends Notifier<int> {
  @override
  int build() => 0;

  void open() => state++;
}

/// Aggregates scroll deltas so chrome toggles once per gesture, not per frame.
final class ProgramTabReaderScrollChrome {
  static const double _threshold = 36;

  double _dragDelta = 0;

  void handle(
    ScrollNotification notification,
    ProgramTabBottomBarVisible chrome,
  ) {
    if (notification is ScrollEndNotification) {
      _dragDelta = 0;
      return;
    }
    if (notification is! ScrollUpdateNotification ||
        notification.dragDetails == null) {
      return;
    }
    final double? delta = notification.scrollDelta;
    if (delta == null || delta == 0) {
      return;
    }
    // Page turns are handled via [TrainingPlanReader.onPageIndexChanged].
    if (notification.depth < 1) {
      return;
    }
    _dragDelta += delta;
    if (_dragDelta >= _threshold) {
      chrome.hide();
      _dragDelta = 0;
    } else if (_dragDelta <= -_threshold) {
      chrome.show();
      _dragDelta = 0;
    }
  }
}

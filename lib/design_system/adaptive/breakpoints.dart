import 'package:flutter/widgets.dart';

/// Screen width classes (Material 3 window size classes):
///   compact  < 600   phones
///   medium   600-839 small tablets, tablets in portrait
///   expanded >= 840  large tablets, Windows desktop
enum WindowSize { compact, medium, expanded }

abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  static WindowSize of(double width) {
    if (width >= expanded) return WindowSize.expanded;
    if (width >= medium) return WindowSize.medium;
    return WindowSize.compact;
  }
}

extension WindowSizeContext on BuildContext {
  WindowSize get windowSize => Breakpoints.of(MediaQuery.sizeOf(this).width);
}

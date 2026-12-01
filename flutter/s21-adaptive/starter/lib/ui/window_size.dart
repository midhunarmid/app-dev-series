import 'package:flutter/widgets.dart';

/// TODO(1): define the Material 3 window size classes ONCE:
/// compact < 600, medium < 840, expanded < 1200, large otherwise.
/// Base it on width only. Never "is this a tablet?".
enum WindowSize { compact, medium, expanded, large }

WindowSize windowSizeOf(double width) => WindowSize.compact; // TODO

extension WindowSizeContext on BuildContext {
  WindowSize get windowSize => windowSizeOf(MediaQuery.sizeOf(this).width);
}
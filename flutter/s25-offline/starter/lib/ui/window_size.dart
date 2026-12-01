import 'package:flutter/widgets.dart';

/// Material 3 window size classes. Defined ONCE, used everywhere (session 21).
/// Never "is this a tablet?": always "how much space do I have?".
enum WindowSize { compact, medium, expanded, large }

WindowSize windowSizeOf(double width) => switch (width) {
      < 600 => WindowSize.compact,
      < 840 => WindowSize.medium,
      < 1200 => WindowSize.expanded,
      _ => WindowSize.large,
    };

extension WindowSizeContext on BuildContext {
  /// sizeOf, not MediaQuery.of: rebuild on size changes only, not keyboard insets.
  WindowSize get windowSize => windowSizeOf(MediaQuery.sizeOf(this).width);
}

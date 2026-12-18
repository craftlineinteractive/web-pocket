import 'package:material_ui/material_ui.dart';

/// Small, cheap motion tokens for the B4 shape language.
///
/// Only short ease-out transitions are used (chip select, button press,
/// sheet). No animation packages and no blur.
abstract final class AppMotion {
  /// 150ms - chip select, toggle, press feedback.
  static const Duration fast = Duration(milliseconds: 150);

  /// 200ms - accordion and expand/collapse.
  static const Duration medium = Duration(milliseconds: 200);

  /// 250ms - bottom sheet and menu entrance.
  static const Duration slow = Duration(milliseconds: 250);

  /// Standard ease-out curve for all three durations.
  static const Curve easeOut = Curves.easeOutCubic;

  /// Pressed-state scale for pill buttons.
  static const double pressedScale = 0.97;
}

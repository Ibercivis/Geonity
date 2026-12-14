import 'package:flutter/widgets.dart';

/// Trial for page gutters. Set [horizontalScale] to 1 to restore their spacing.
/// Only authored outer insets use this; SafeArea, component padding and vertical
/// spacing keep their existing values.
class ScreenInsets extends EdgeInsets {
  static const horizontalScale = .75;

  const ScreenInsets.all(double value)
    : super.fromLTRB(
        value * horizontalScale,
        value,
        value * horizontalScale,
        value,
      );

  const ScreenInsets.symmetric({double horizontal = 0, double vertical = 0})
    : super.symmetric(
        horizontal: horizontal * horizontalScale,
        vertical: vertical,
      );

  const ScreenInsets.fromLTRB(
    double left,
    double top,
    double right,
    double bottom,
  ) : super.fromLTRB(
        left * horizontalScale,
        top,
        right * horizontalScale,
        bottom,
      );

  const ScreenInsets.only({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) : super.only(
         left: left * horizontalScale,
         top: top,
         right: right * horizontalScale,
         bottom: bottom,
       );
}

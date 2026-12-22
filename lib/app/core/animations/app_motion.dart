import 'package:flutter/widgets.dart';

/// One place for the app's motion language: durations, curves and springs.
abstract class AppMotion {
  //region Durations
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 360);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration countUp = Duration(milliseconds: 1400);
  static const Duration staggerStep = Duration(milliseconds: 55);
  static const int maxStaggeredItems = 8;
  //endregion Durations

  //region Curves
  static const Curve emphasized = Curves.easeOutQuart;
  static const Curve smooth = Curves.easeOutCubic;
  static const Curve gentleBack = Cubic(0.34, 1.36, 0.64, 1);
  //endregion Curves

  //region Springs
  /// Leading edge of the liquid indicators: quick with a little overshoot
  static final SpringDescription snappy = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 520,
    ratio: 0.68,
  );

  /// Trailing edge of the liquid indicators: lazy, so the shape stretches
  static final SpringDescription lazy = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 190,
    ratio: 0.82,
  );

  /// Release of a pressed card
  static final SpringDescription bouncy = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 420,
    ratio: 0.45,
  );
  //endregion Springs
}

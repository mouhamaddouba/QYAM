import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';

/// Drives a "liquid" selection indicator with two springs: the leading edge
/// jumps ahead quickly and the trailing edge follows lazily, so the indicator
/// stretches like a drop while it travels and snaps back when it lands.
///
/// Positions are in item units (0 = first item, 1 = second item, ...).
class AppLiquidSpring {
  final AnimationController _start;
  final AnimationController _end;

  AppLiquidSpring({
    required TickerProvider vsync,
    required double initial,
  })  : _start = AnimationController.unbounded(
          vsync: vsync,
          value: initial,
        ),
        _end = AnimationController.unbounded(
          vsync: vsync,
          value: initial,
        );

  Listenable get listenable => Listenable.merge([_start, _end]);

  /// Start edge position (in items)
  double get start => _start.value < _end.value ? _start.value : _end.value;

  /// End edge position (in items)
  double get end => _start.value < _end.value ? _end.value : _start.value;

  /// Where the indicator "is" right now
  double get center => (_start.value + _end.value) / 2;

  /// How stretched the drop is (0 when resting)
  double get stretch => (end - start).abs();

  void animateTo(double target) {
    final forward = target > center;

    final leading = forward ? _end : _start;
    final trailing = forward ? _start : _end;

    leading.animateWith(
      SpringSimulation(
        AppMotion.snappy,
        leading.value,
        target,
        leading.velocity,
      ),
    );

    trailing.animateWith(
      SpringSimulation(
        AppMotion.lazy,
        trailing.value,
        target,
        trailing.velocity,
      ),
    );
  }

  void jumpTo(double target) {
    _start.value = target;
    _end.value = target;
  }

  void dispose() {
    _start.dispose();
    _end.dispose();
  }
}

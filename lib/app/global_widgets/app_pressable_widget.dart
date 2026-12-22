import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';

/// Gives any card a physical feel: it sinks under the finger and springs back
/// with a small bounce when released. Taps still reach the child.
class AppPressableWidget extends StatefulWidget {
  final Widget child;
  final double pressedScale;

  const AppPressableWidget({
    Key? key,
    required this.child,
    this.pressedScale = 0.965,
  }) : super(
          key: key,
        );

  @override
  State<AppPressableWidget> createState() => _AppPressableWidgetState();
}

class _AppPressableWidgetState extends State<AppPressableWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    _controller.animateTo(
      1,
      duration: AppMotion.fast,
      curve: Curves.easeOutCubic,
    );
  }

  void _release() {
    _controller.animateWith(
      SpringSimulation(
        AppMotion.bouncy,
        _controller.value,
        0,
        _controller.velocity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _press(),
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          return Transform.scale(
            scale: 1 - (1 - widget.pressedScale) * _controller.value,
            child: child,
          );
        },
      ),
    );
  }
}

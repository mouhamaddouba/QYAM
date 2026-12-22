import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';

/// Content "surfaces" into place: it rises a little, fades in and comes into
/// focus from a soft blur. Items of a list arrive one after another.
class AppEntranceWidget extends StatefulWidget {
  final Widget child;
  final int index;
  final double offsetY;
  final bool blur;
  final Duration duration;

  const AppEntranceWidget({
    Key? key,
    required this.child,
    this.index = 0,
    this.offsetY = 28,
    this.blur = true,
    this.duration = AppMotion.slow,
  }) : super(
          key: key,
        );

  @override
  State<AppEntranceWidget> createState() => _AppEntranceWidgetState();
}

class _AppEntranceWidgetState extends State<AppEntranceWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.emphasized,
  );

  @override
  void initState() {
    super.initState();

    // Only the first screen of items is staggered, later ones come right away
    final step = widget.index < AppMotion.maxStaggeredItems ? widget.index : 0;

    Future.delayed(
      AppMotion.staggerStep * step,
      () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final t = _curve.value;
        final sigma = widget.blur ? (1 - t) * 8 : 0.0;

        return Opacity(
          opacity: Curves.easeOut.transform(_controller.value),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * widget.offsetY),
            child: Transform.scale(
              scale: 0.96 + 0.04 * t,
              child: ImageFiltered(
                enabled: sigma > 0.05,
                imageFilter: ImageFilter.blur(
                  sigmaX: sigma,
                  sigmaY: sigma,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

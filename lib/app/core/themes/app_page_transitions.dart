import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:get/get.dart';

/// "Depth" navigation: the new page glides in from the reading direction while
/// growing from a rounded card, and the page underneath sinks back and dims,
/// like a stack of sheets. Back swipe follows the finger linearly.
abstract class AppPageTransitions {
  static const Duration duration = Duration(milliseconds: 560);

  static const PageTransitionsTheme theme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: _AppDepthPageTransitionsBuilder(),
      TargetPlatform.iOS: _AppDepthPageTransitionsBuilder(),
      TargetPlatform.macOS: _AppDepthPageTransitionsBuilder(),
      TargetPlatform.windows: _AppDepthPageTransitionsBuilder(),
      TargetPlatform.linux: _AppDepthPageTransitionsBuilder(),
      TargetPlatform.fuchsia: _AppDepthPageTransitionsBuilder(),
    },
  );
}

/// Used by GetX pages (`GetPage.customTransition`)
class AppDepthTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AppDepthTransitionWidget(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class _AppDepthPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AppDepthPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AppDepthTransitionWidget(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class AppDepthTransitionWidget extends StatelessWidget {
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  const AppDepthTransitionWidget({
    Key? key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  }) : super(
          key: key,
        );

  static const double _cornerRadius = 32;

  @override
  Widget build(BuildContext context) {
    // Follow the finger without easing while swiping back
    final isGesture = Navigator.maybeOf(context)?.userGestureInProgress ?? false;

    final enter = isGesture
        ? animation
        : CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuart,
            reverseCurve: Curves.easeInQuart,
          );

    final exit = isGesture
        ? secondaryAnimation
        : CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutQuart,
            reverseCurve: Curves.easeInQuart,
          );

    final direction =
        Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;

    return AnimatedBuilder(
      animation: Listenable.merge([enter, exit]),
      child: child,
      builder: (BuildContext context, Widget? child) {
        final enterValue = enter.value;
        final exitValue = exit.value;

        final scale = _lerp(0.94, 1, enterValue) * _lerp(1, 0.94, exitValue);
        final dx = (1 - enterValue) * 0.24 * direction -
            exitValue * 0.10 * direction;
        final radius =
            _cornerRadius * math.max(1 - enterValue, exitValue).clamp(0.0, 1.0);
        final opacity = (enterValue / 0.55).clamp(0.0, 1.0);
        final dim = 0.18 * exitValue;

        return FractionalTranslation(
          translation: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: ClipRRect(
                clipBehavior: radius > 0.5 ? Clip.antiAlias : Clip.none,
                borderRadius: BorderRadius.circular(radius),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(dim),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;
}

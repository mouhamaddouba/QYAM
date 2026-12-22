import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Wraps the whole app. When the theme or language changes, it freezes the
/// current frame and opens a growing circle from the finger, revealing the new
/// look underneath (instead of a hard switch).
class AppThemeRevealWidget extends StatefulWidget {
  final Widget child;

  const AppThemeRevealWidget._({
    Key? key,
    required this.child,
  }) : super(
          key: key,
        );

  static final GlobalKey<_AppThemeRevealWidgetState> _key = GlobalKey();

  static Widget wrap(Widget? child) => AppThemeRevealWidget._(
        key: _key,
        child: child ?? const SizedBox.shrink(),
      );

  /// Runs [change] behind a circular reveal that starts from the last touch.
  static Future<void> reveal(VoidCallback change) async {
    final state = _key.currentState;

    if (state == null) {
      change();
      return;
    }

    await state._reveal(change);
  }

  @override
  State<AppThemeRevealWidget> createState() => _AppThemeRevealWidgetState();
}

class _AppThemeRevealWidgetState extends State<AppThemeRevealWidget>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();

  late final AnimationController _controller;

  ui.Image? _snapshot;
  Offset? _lastPointer;
  Offset _origin = Offset.zero;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  Future<void> _reveal(VoidCallback change) async {
    final boundary = _boundaryKey.currentContext?.findRenderObject();

    if (_controller.isAnimating || boundary is! RenderRepaintBoundary) {
      change();
      return;
    }

    ui.Image image;

    try {
      image = await boundary.toImage(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
    } catch (_) {
      change();
      return;
    }

    if (!mounted) {
      image.dispose();
      change();
      return;
    }

    final size = MediaQuery.sizeOf(context);

    setState(() {
      _snapshot = image;
      _origin = _lastPointer ?? size.center(Offset.zero);
    });

    HapticFeedback.lightImpact();
    change();

    await _controller.forward(from: 0);

    if (mounted) {
      setState(() {
        _snapshot?.dispose();
        _snapshot = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (PointerDownEvent event) {
        _lastPointer = event.position;
      },
      child: Stack(
        children: [
          RepaintBoundary(
            key: _boundaryKey,
            // Pages that sink back during navigation reveal this color
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: widget.child,
            ),
          ),
          if (_snapshot != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? child) {
                    final size = MediaQuery.sizeOf(context);
                    final maxRadius = _farthestCorner(size);
                    final t = Curves.easeInOutCubic.transform(
                      _controller.value,
                    );

                    return ClipPath(
                      clipper: _InverseCircleClipper(
                        center: _origin,
                        radius: maxRadius * t,
                      ),
                      child: child,
                    );
                  },
                  child: RawImage(
                    image: _snapshot,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _farthestCorner(Size size) {
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];

    return corners
        .map((corner) => (corner - _origin).distance)
        .reduce(math.max);
  }
}

class _InverseCircleClipper extends CustomClipper<Path> {
  final Offset center;
  final double radius;

  _InverseCircleClipper({
    required this.center,
    required this.radius,
  });

  @override
  Path getClip(Size size) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
      );
  }

  @override
  bool shouldReclip(_InverseCircleClipper oldClipper) =>
      oldClipper.radius != radius || oldClipper.center != center;
}

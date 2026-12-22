import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:qyam_novers_mobile/app/core/values/app_colors.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';

/// A gradient card with soft lights slowly drifting behind its content,
/// like an aurora. Used for summary cards.
class AppAuroraCardWidget extends StatefulWidget {
  final Widget child;
  final Gradient gradient;
  final EdgeInsetsGeometry padding;

  const AppAuroraCardWidget({
    Key? key,
    required this.child,
    required this.gradient,
    this.padding = const EdgeInsetsDirectional.all(
      AppDimensions.paddingOrMargin16,
    ),
  }) : super(
          key: key,
        );

  @override
  State<AppAuroraCardWidget> createState() => _AppAuroraCardWidgetState();
}

class _AppAuroraCardWidgetState extends State<AppAuroraCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        AppDimensions.radius20,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: widget.gradient,
        ),
        child: Stack(
          children: [
            // Drifting lights
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (BuildContext context, Widget? child) {
                    return CustomPaint(
                      painter: _AuroraPainter(
                        t: _controller.value,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Content
            Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final double t;

  _AuroraPainter({
    required this.t,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;

    void light(Color color, double phase, double radiusFactor) {
      final center = Offset(
        size.width * (0.5 + 0.45 * math.cos(angle + phase)),
        size.height * (0.5 + 0.6 * math.sin(angle * 1.3 + phase)),
      );

      canvas.drawCircle(
        center,
        size.shortestSide * radiusFactor,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40)
      );
    }

    light(AppColors.mint.withOpacity(0.35), 0, 0.55);
    light(AppColors.violet.withOpacity(0.45), 2.2, 0.65);
    light(AppColors.white01.withOpacity(0.12), 4.1, 0.4);
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) => oldDelegate.t != t;
}

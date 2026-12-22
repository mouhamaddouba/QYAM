import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';

/// A ring that sweeps to [progress] (0..1) with a soft glowing head.
class AppProgressRingWidget extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final List<Color> colors;
  final Color trackColor;
  final Widget? child;

  const AppProgressRingWidget({
    Key? key,
    required this.progress,
    required this.colors,
    required this.trackColor,
    this.size = 56,
    this.strokeWidth = 6,
    this.child,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0,
        end: progress.clamp(0.0, 1.0),
      ),
      duration: AppMotion.countUp,
      curve: Curves.easeOutQuart,
      builder: (BuildContext context, double value, Widget? child) {
        return CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            progress: value,
            strokeWidth: strokeWidth,
            colors: colors,
            trackColor: trackColor,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final List<Color> colors;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.colors,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (size.shortestSide - strokeWidth) / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;

    canvas.drawCircle(
      center,
      radius,
      track,
    );

    if (progress <= 0) {
      return;
    }

    final sweep = 2 * math.pi * progress;
    final arcRect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: sweep,
        colors: colors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(arcRect);

    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      sweep,
      false,
      arc,
    );

    // Glowing head
    final headAngle = -math.pi / 2 + sweep;
    final head = Offset(
      center.dx + radius * math.cos(headAngle),
      center.dy + radius * math.sin(headAngle),
    );

    canvas.drawCircle(
      head,
      strokeWidth,
      Paint()
        ..color = colors.last.withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors ||
      oldDelegate.trackColor != trackColor;
}

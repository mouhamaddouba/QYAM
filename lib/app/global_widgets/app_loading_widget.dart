import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/values/app_colors.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';
import 'package:qyam_novers_mobile/app/core/values/constants/app_constants.dart';

class AppLoadingWidget extends GetView {
  // Page content
  final Widget? content;
  final Color overlayColor;
  final double overlayColorOpacity;
  final bool isLoading;
  final String titleText;
  final String descriptionText;
  final Color textColor;
  final Color spinColor;
  final double fontSize;
  final double height;

  const AppLoadingWidget({
    super.key,
    this.content,
    this.overlayColor = AppColors.black00,
    this.overlayColorOpacity = AppConstants.appLoadingOpacity,
    this.isLoading = true,
    this.titleText = AppConstants.emptyText,
    this.descriptionText = AppConstants.emptyText,
    this.textColor = AppColors.white01,
    this.spinColor = AppColors.white01,
    this.fontSize = AppDimensions.fontSize18,
    this.height = AppDimensions.paddingOrMargin70,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Page content
          content ?? const SizedBox.shrink(),

          // Overlay
          isLoading
              ? AppOrbitLoaderWidget(
                  color: Theme.of(context).primaryColor,
                )
              : const SizedBox.shrink()
        ],
      ),
    );
  }
}

/// Three drops chasing each other on a circle; they stretch apart and melt
/// back together, so waiting feels alive instead of mechanical.
class AppOrbitLoaderWidget extends StatefulWidget {
  final Color color;
  final double size;

  const AppOrbitLoaderWidget({
    Key? key,
    required this.color,
    this.size = AppDimensions.paddingOrMargin40,
  }) : super(
          key: key,
        );

  @override
  State<AppOrbitLoaderWidget> createState() => _AppOrbitLoaderWidgetState();
}

class _AppOrbitLoaderWidgetState extends State<AppOrbitLoaderWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _OrbitPainter(
          animation: _controller,
          color: widget.color,
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  _OrbitPainter({
    required this.animation,
    required this.color,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final t = animation.value;
    final radius = size.width * 0.32;

    // How far apart the drops are: together -> apart -> together
    final spread = math.sin(t * math.pi);

    for (var i = 0; i < 3; i++) {
      final angle = 2 * math.pi * t +
          i * (2 * math.pi / 3) * spread -
          math.pi / 2;
      final position = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final dotRadius = size.width * (0.13 - i * 0.025);

      canvas.drawCircle(
        position,
        dotRadius,
        Paint()..color = color.withOpacity(1 - i * 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) =>
      oldDelegate.color != color;
}

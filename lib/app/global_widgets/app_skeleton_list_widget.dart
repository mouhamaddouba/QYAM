import 'package:flutter/material.dart';

import 'package:qyam_novers_mobile/app/core/values/app_colors.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';

/// Placeholder cards with a light sweeping across them while the first page
/// of data loads, so the screen keeps its shape instead of a lone spinner.
class AppSkeletonListWidget extends StatefulWidget {
  final int itemCount;
  final double itemHeight;

  const AppSkeletonListWidget({
    Key? key,
    this.itemCount = 6,
    this.itemHeight = AppDimensions.height85,
  }) : super(
          key: key,
        );

  @override
  State<AppSkeletonListWidget> createState() => _AppSkeletonListWidgetState();
}

class _AppSkeletonListWidgetState extends State<AppSkeletonListWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final base = isLight ? AppColors.surfaceVariant : AppColors.darkSurface;
    final highlight =
        isLight ? AppColors.white01 : AppColors.darkSurfaceVariant;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            final dx = -1.5 + 3 * _controller.value;

            return LinearGradient(
              begin: Alignment(dx - 1, -0.3),
              end: Alignment(dx + 1, 0.3),
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppDimensions.paddingOrMargin16,
          vertical: AppDimensions.paddingOrMargin8,
        ),
        itemCount: widget.itemCount,
        itemBuilder: (BuildContext context, int index) {
          return _SkeletonCard(
            height: widget.itemHeight,
            color: base,
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(
            height: AppDimensions.paddingOrMargin10,
          );
        },
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double height;
  final Color color;

  const _SkeletonCard({
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsetsDirectional.all(
        AppDimensions.paddingOrMargin12,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.55),
        borderRadius: BorderRadius.circular(
          AppDimensions.radius16,
        ),
      ),
      child: Row(
        children: [
          // Block
          Container(
            width: height - AppDimensions.paddingOrMargin24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(
                AppDimensions.radius12,
              ),
            ),
          ),

          // Space
          const SizedBox(
            width: AppDimensions.paddingOrMargin12,
          ),

          // Lines
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: _line(),
                ),
                const SizedBox(
                  height: AppDimensions.paddingOrMargin10,
                ),
                FractionallySizedBox(
                  widthFactor: 0.45,
                  child: _line(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line() {
    return Container(
      height: AppDimensions.paddingOrMargin12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          AppDimensions.radius12,
        ),
      ),
    );
  }
}

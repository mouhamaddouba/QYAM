import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:qyam_novers_mobile/app/core/values/app_colors.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';
import 'package:qyam_novers_mobile/app/core/values/constants/app_assets.dart';

import 'package:qyam_novers_mobile/app/global_widgets/app_image_widget.dart';

/// The logo comes into focus from a blur while two soft rings ripple out
/// behind it, then it flies (Hero) into the login screen.
class SplashLogoView extends StatefulWidget {
  const SplashLogoView({
    Key? key,
  }) : super(
          key: key,
        );

  static const String heroTag = 'qyam-logo';

  @override
  State<SplashLogoView> createState() => _SplashLogoViewState();
}

class _SplashLogoViewState extends State<SplashLogoView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final t = _controller.value;
        final logo = Curves.easeOutBack.transform((t / 0.7).clamp(0.0, 1.0));
        final focus = Curves.easeOutCubic.transform((t / 0.6).clamp(0.0, 1.0));

        return Stack(
          alignment: Alignment.center,
          children: [
            // Ripples
            for (final delay in [0.15, 0.35])
              _Ripple(
                progress: ((t - delay) / (1 - delay)).clamp(0.0, 1.0),
                color: isLight ? AppColors.primary : AppColors.darkPrimary,
              ),

            // Logo
            Opacity(
              opacity: focus,
              child: Transform.scale(
                scale: 0.7 + 0.3 * logo,
                child: ImageFiltered(
                  enabled: focus < 1,
                  imageFilter: ImageFilter.blur(
                    sigmaX: 12 * (1 - focus),
                    sigmaY: 12 * (1 - focus),
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
      // AppImageWidget wraps its image in a Hero with this tag
      child: AppImageWidget(
        tag: SplashLogoView.heroTag,
        path: isLight ? AppAssets.logo : AppAssets.logoWhite,
      ),
    );
  }
}

class _Ripple extends StatelessWidget {
  final double progress;
  final Color color;

  const _Ripple({
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final eased = Curves.easeOutCubic.transform(progress);
    final size = AppDimensions.paddingOrMargin100 * 2 * (0.6 + eased);

    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color.withOpacity(0.35 * (1 - eased)),
            width: 2,
          ),
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.10 * (1 - eased)),
              color.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}

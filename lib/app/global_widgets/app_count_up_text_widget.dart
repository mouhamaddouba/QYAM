import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';

/// A number that counts up to its value, like an odometer settling.
class AppCountUpTextWidget extends StatelessWidget {
  final num value;
  final TextStyle? textStyle;
  final String suffix;
  final int fractionDigits;

  const AppCountUpTextWidget({
    Key? key,
    required this.value,
    this.textStyle,
    this.suffix = '',
    this.fractionDigits = 0,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.decimalPattern()
      ..minimumFractionDigits = fractionDigits
      ..maximumFractionDigits = fractionDigits;

    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0,
        end: value.toDouble(),
      ),
      duration: AppMotion.countUp,
      curve: Curves.easeOutExpo,
      builder: (BuildContext context, double animatedValue, Widget? child) {
        return Text(
          '${format.format(animatedValue)}$suffix',
          style: textStyle,
          maxLines: 1,
        );
      },
    );
  }
}

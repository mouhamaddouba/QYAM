import 'package:flutter/material.dart';

/// A live dot with a ring that keeps breathing out, used for "now" states.
class AppPulseDotWidget extends StatefulWidget {
  final Color color;
  final double size;

  const AppPulseDotWidget({
    Key? key,
    required this.color,
    this.size = 8,
  }) : super(
          key: key,
        );

  @override
  State<AppPulseDotWidget> createState() => _AppPulseDotWidgetState();
}

class _AppPulseDotWidgetState extends State<AppPulseDotWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size * 3,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final t = Curves.easeOutCubic.transform(_controller.value);

          return Stack(
            alignment: Alignment.center,
            children: [
              // Breathing ring
              Container(
                width: widget.size * (1 + 2 * t),
                height: widget.size * (1 + 2 * t),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withOpacity(0.45 * (1 - t)),
                ),
              ),

              // Dot
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

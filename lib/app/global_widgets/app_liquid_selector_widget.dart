import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';
import 'package:qyam_novers_mobile/app/core/animations/app_liquid_spring.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';

/// A row of equal items (days, tabs...) with one indicator that flows between
/// them like a drop of liquid: it stretches toward the new item, lands with a
/// small wobble and squeezes a little in height while stretched.
///
/// [itemBuilder] gets `selection` (0..1): how much the indicator covers the
/// item right now, to blend colors smoothly.
class AppLiquidSelectorWidget extends StatefulWidget {
  final int itemCount;
  final int selectedIndex;
  final double height;
  final double? itemWidth;
  final double spacing;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Gradient indicatorGradient;
  final Color? itemBackgroundColor;
  final List<BoxShadow>? indicatorShadow;
  final Widget Function(BuildContext context, int index, double selection)
      itemBuilder;
  final void Function(int index) onTap;

  const AppLiquidSelectorWidget({
    Key? key,
    required this.itemCount,
    required this.selectedIndex,
    required this.itemBuilder,
    required this.onTap,
    required this.indicatorGradient,
    this.height = AppDimensions.paddingOrMargin40,
    this.itemWidth,
    this.spacing = AppDimensions.paddingOrMargin8,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: AppDimensions.paddingOrMargin16,
    ),
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppDimensions.radius12),
    ),
    this.itemBackgroundColor,
    this.indicatorShadow,
  }) : super(
          key: key,
        );

  @override
  State<AppLiquidSelectorWidget> createState() =>
      _AppLiquidSelectorWidgetState();
}

class _AppLiquidSelectorWidgetState extends State<AppLiquidSelectorWidget>
    with TickerProviderStateMixin {
  late final AppLiquidSpring _spring = AppLiquidSpring(
    vsync: this,
    initial: widget.selectedIndex.toDouble(),
  );

  final ScrollController _scrollController = ScrollController();
  double _itemWidth = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToSelected(animate: false),
    );
  }

  @override
  void didUpdateWidget(covariant AppLiquidSelectorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _spring.animateTo(widget.selectedIndex.toDouble());
      _scrollToSelected(animate: true);
    }
  }

  @override
  void dispose() {
    _spring.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelected({required bool animate}) {
    if (!_scrollController.hasClients || _itemWidth == 0) {
      return;
    }

    final position = _scrollController.position;
    final itemCenter = widget.selectedIndex * (_itemWidth + widget.spacing) +
        _itemWidth / 2;
    final target = (itemCenter - position.viewportDimension / 2 +
            widget.padding.horizontal / 2)
        .clamp(position.minScrollExtent, position.maxScrollExtent);

    if (animate) {
      _scrollController.animateTo(
        target,
        duration: AppMotion.slow,
        curve: AppMotion.emphasized,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final available = constraints.maxWidth -
              widget.padding.horizontal -
              widget.spacing * (widget.itemCount - 1);

          _itemWidth = widget.itemWidth ?? available / widget.itemCount;

          final slot = _itemWidth + widget.spacing;
          final contentWidth =
              slot * widget.itemCount - widget.spacing;

          return SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: widget.padding,
            physics: const BouncingScrollPhysics(),
            child: SizedBox(
              width: contentWidth,
              height: widget.height,
              child: AnimatedBuilder(
                animation: _spring.listenable,
                builder: (BuildContext context, Widget? child) {
                  final start = _spring.start * slot;
                  final end = _spring.end * slot + _itemWidth;
                  final stretch = ((end - start) / _itemWidth - 1)
                      .clamp(0.0, 3.0);

                  // Keep the "volume": wider drop, slightly thinner
                  final squeeze = widget.height * 0.10 * (stretch / 3);

                  return Stack(
                    children: [
                      // Liquid indicator
                      PositionedDirectional(
                        start: start,
                        width: (end - start).clamp(
                          _itemWidth * 0.6,
                          contentWidth,
                        ),
                        top: squeeze,
                        bottom: squeeze,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: widget.indicatorGradient,
                            borderRadius: widget.borderRadius,
                            boxShadow: widget.indicatorShadow,
                          ),
                        ),
                      ),

                      // Items
                      Row(
                        children: List.generate(
                          widget.itemCount,
                          (int index) {
                            final selection =
                                (1 - (_spring.center - index).abs())
                                    .clamp(0.0, 1.0);

                            return Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: index == widget.itemCount - 1
                                    ? AppDimensions.zero
                                    : widget.spacing,
                              ),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  widget.onTap(index);
                                },
                                child: Container(
                                  width: _itemWidth,
                                  height: widget.height,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: widget.itemBackgroundColor
                                        ?.withOpacity(1 - selection),
                                    borderRadius: widget.borderRadius,
                                  ),
                                  child: widget.itemBuilder(
                                    context,
                                    index,
                                    selection,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

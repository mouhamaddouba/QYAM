import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:qyam_novers_mobile/app/core/animations/app_liquid_spring.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_icon_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';

import '../core/values/export/export_values.dart';

/// Bottom bar with a liquid pill: the active tab widens to show its label,
/// and the pill flows to the tapped tab with two springs (the front edge leads,
/// the back edge follows) so it stretches like a drop and lands with a wobble.
/// The tabs' widths follow the pill continuously, so nothing jumps.
class AppBottomBarWidget extends StatefulWidget {
  final List<AppTabBarItem> items;
  final int selectedIndex;
  final void Function(int) onTap;
  final bool isBottomIndicator;

  const AppBottomBarWidget({
    Key? key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    this.isBottomIndicator = false,
  })  : assert(items.length <= 5),
        super(key: key);

  @override
  State<AppBottomBarWidget> createState() => _AppBottomBarWidgetState();
}

class _AppBottomBarWidgetState extends State<AppBottomBarWidget>
    with TickerProviderStateMixin {
  late final AppLiquidSpring _spring = AppLiquidSpring(
    vsync: this,
    initial: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(covariant AppBottomBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _spring.animateTo(widget.selectedIndex.toDouble());
    }
  }

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  /// Width of each tab when the selection sits at [position] (in tabs).
  /// The selected tab is twice as wide; the total width never changes.
  List<double> _widths(double totalWidth, double position) {
    final count = widget.items.length;
    final base = totalWidth / (count + 1);

    return List.generate(
      count,
      (int index) =>
          base * (1 + math.max(0.0, 1 - (position - index).abs())),
    );
  }

  double _startOf(List<double> widths, int index) {
    var start = 0.0;
    for (var i = 0; i < index; i++) {
      start += widths[i];
    }
    return start;
  }

  /// Start edge of a fractional position (e.g. 1.4 = between tab 1 and 2)
  double _edge(List<double> widths, double position, {required bool end}) {
    final clamped = position.clamp(0.0, widget.items.length - 1.0);
    final lower = clamped.floor();
    final upper = clamped.ceil();
    final fraction = clamped - lower;

    double edgeOf(int index) =>
        _startOf(widths, index) + (end ? widths[index] : 0);

    // Let the spring overshoot past the last tabs a little
    final overshoot = (position - clamped) * widths[end ? upper : lower];

    return edgeOf(lower) +
        (edgeOf(upper) - edgeOf(lower)) * fraction +
        overshoot;
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final activeColor = Theme.of(context).primaryColor;
    final inactiveColor = isLight
        ? AppColors.onPrimaryContainer.withOpacity(AppConstants.opacity_06)
        : AppColors.darkOnPrimaryContainer.withOpacity(AppConstants.opacity_07);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final totalWidth =
            constraints.maxWidth - AppDimensions.paddingOrMargin16;

        return Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppDimensions.paddingOrMargin8,
          ),
          child: AnimatedBuilder(
            animation: _spring.listenable,
            builder: (BuildContext context, Widget? child) {
              final widths = _widths(totalWidth, _spring.center);
              final start = _edge(widths, _spring.start, end: false);
              final end = _edge(widths, _spring.end, end: true);

              final restingWidth = totalWidth * 2 / (widget.items.length + 1);
              final stretch =
                  ((end - start) / restingWidth - 1).clamp(0.0, 2.0);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Liquid pill
                  PositionedDirectional(
                    start: start + AppDimensions.paddingOrMargin4,
                    width: math.max(
                      AppDimensions.paddingOrMargin40,
                      end - start - AppDimensions.paddingOrMargin8,
                    ),
                    top: AppDimensions.paddingOrMargin8 + 3 * stretch,
                    bottom: AppDimensions.paddingOrMargin8 + 3 * stretch,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isLight
                            ? AppColors.containerTab
                            : AppColors.darkContainerTab,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radius16,
                        ),
                      ),
                    ),
                  ),

                  // Tabs
                  Row(
                    children: List.generate(
                      widget.items.length,
                      (int index) {
                        final item = widget.items[index];
                        final selection =
                            (1 - (_spring.center - index).abs())
                                .clamp(0.0, 1.0);

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (index != widget.selectedIndex) {
                              HapticFeedback.selectionClick();
                            }
                            widget.onTap(index);
                          },
                          child: SizedBox(
                            width: widths[index],
                            height: double.infinity,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Icon
                                    if (item.icon != null)
                                      Transform.scale(
                                        scale: 1 + 0.1 * selection,
                                        child: AppIconWidget(
                                          iconPath: item.icon,
                                          color: Color.lerp(
                                            inactiveColor,
                                            activeColor,
                                            selection,
                                          ),
                                          size: AppDimensions.iconSize25,
                                        ),
                                      ),

                                    // Label revealed while the tab widens
                                    if (item.text != null)
                                      ClipRect(
                                        child: Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          widthFactor: selection,
                                          child: Opacity(
                                            opacity: selection,
                                            child: Padding(
                                              padding:
                                                  EdgeInsetsDirectional.only(
                                                start: AppDimensions.width08,
                                              ),
                                              child: AppTextWidget(
                                                item.text ??
                                                    AppConstants.emptyText,
                                                maxLines:
                                                    AppConstants.maxLines,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontSize: AppDimensions
                                                          .fontSize08.sp,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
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
        );
      },
    );
  }
}

class AppTabBarItem {
  final String? text;
  final String? icon;

  AppTabBarItem({
    this.text,
    this.icon,
  });
}

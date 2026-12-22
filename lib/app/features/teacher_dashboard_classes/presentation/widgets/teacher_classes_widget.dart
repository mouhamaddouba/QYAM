import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/utils/app_date_utils.dart';
import 'package:qyam_novers_mobile/app/core/values/app_colors.dart';
import 'package:qyam_novers_mobile/app/core/values/app_strings.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';
import 'package:qyam_novers_mobile/app/core/values/constants/app_assets.dart';
import 'package:qyam_novers_mobile/app/core/animations/app_motion.dart';

import 'package:qyam_novers_mobile/app/global_widgets/app_icon_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_pulse_dot_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_ticker_builder_widget.dart';

import 'package:qyam_novers_mobile/app/features/teacher_dashboard_classes/domain/entities/teacher_classes.dart';
import 'package:qyam_novers_mobile/app/features/teacher_dashboard_classes/presentation/teacher_dashboard_classes_controller.dart';
import 'package:qyam_novers_mobile/app/features/teacher_dashboard_classes/presentation/widgets/teacher_classes_details_widget.dart';

class TeacherClassesWidget extends GetView<TeacherDashboardClassesController> {
  final TeacherClasses classes;

  const TeacherClassesWidget({
    Key? key,
    required this.classes,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    // Rebuilds every 30 seconds to follow the class happening now
    return AppTickerBuilderWidget(
      builder: (BuildContext context, DateTime now) {
        final status = _status(now);
        final isLight = Theme.of(context).brightness == Brightness.light;

        return AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.smooth,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(
              AppDimensions.radius16,
            ),
            border: Border.all(
              color: status.isLive
                  ? AppColors.mint
                  : isLight
                      ? AppColors.surfaceVariant
                      : AppColors.darkSurfaceVariant,
              width: status.isLive ? 1.6 : 1,
            ),
            boxShadow: status.isLive
                ? [
                    BoxShadow(
                      color: AppColors.mint.withOpacity(0.25),
                      blurRadius: AppDimensions.radius16,
                      offset: const Offset(
                        AppDimensions.zero,
                        AppDimensions.paddingOrMargin6,
                      ),
                    ),
                  ]
                : null,
          ),
          child: SizedBox(
            height: AppDimensions.height85,
            child: Stack(
              children: [
                Row(
                  children: [
                    // The gradient section of the card
                    Expanded(
                      flex: AppDimensions.flexExpand02,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: status.isLive
                              ? AppColors.liveGradient
                              : isLight
                                  ? AppColors.linearGradient01
                                  : AppColors.darkLinearGradient01,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppDimensions.paddingOrMargin12,
                          ),

                          // Time class with icon
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Icon or live dot
                              status.isLive
                                  ? const AppPulseDotWidget(
                                      color: AppColors.onPrimary,
                                    )
                                  : const AppIconWidget(
                                      iconPath: AppAssets.clock,
                                      color: AppColors.onPrimary,
                                      size: AppDimensions.iconSize24,
                                    ),

                              // Space
                              const SizedBox(
                                height: AppDimensions.paddingOrMargin4,
                              ),

                              // Time class
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AppTextWidget(
                                  classes.duration,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppColors.onPrimary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // The white section of the card
                    Expanded(
                      flex: AppDimensions.flexExpand05,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppDimensions.paddingOrMargin16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Name Subject
                            TeacherClassesDetailsWidget(
                              iconPath: AppAssets.subject,
                              title: classes.subjectName,
                              textStyle: Theme.of(context).textTheme.titleSmall,
                            ),

                            // Space
                            const SizedBox(
                              height: AppDimensions.paddingOrMargin8,
                            ),

                            // Name Group
                            TeacherClassesDetailsWidget(
                              iconPath: AppAssets.group,
                              title: classes.groupFullName,
                              textStyle:
                                  Theme.of(context).textTheme.displaySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Badge: now or starting soon
                if (status.badge != null)
                  PositionedDirectional(
                    top: AppDimensions.paddingOrMargin6,
                    end: AppDimensions.paddingOrMargin8,
                    child: _Badge(
                      text: status.badge!,
                      isLive: status.isLive,
                    ),
                  ),

                // How far into the class we are
                if (status.isLive)
                  PositionedDirectional(
                    start: AppDimensions.zero,
                    end: AppDimensions.zero,
                    bottom: AppDimensions.zero,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: status.progress,
                      ),
                      duration: AppMotion.slow,
                      curve: AppMotion.emphasized,
                      builder: (
                        BuildContext context,
                        double value,
                        Widget? child,
                      ) {
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: value,
                            child: Container(
                              height: AppDimensions.paddingOrMargin4,
                              decoration: const BoxDecoration(
                                gradient: AppColors.liveGradient,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  _ClassStatus _status(DateTime now) {
    final todayLabel =
        controller.state().weekDaysConst[AppDateUtils.todayIndexInWeek];

    if (classes.dayLabel != todayLabel) {
      return const _ClassStatus();
    }

    final range = AppDateUtils.parseDuration(
      classes.duration,
      day: now,
    );

    if (range == null) {
      return const _ClassStatus();
    }

    // Happening now
    if (!now.isBefore(range.start) && now.isBefore(range.end)) {
      final total = range.end.difference(range.start).inSeconds;
      final passed = now.difference(range.start).inSeconds;
      final left = range.end.difference(now).inMinutes + 1;

      return _ClassStatus(
        isLive: true,
        progress: total == 0 ? 0 : passed / total,
        badge: '${AppStrings.liveNow.tr} · ${AppStrings.minutesLeft.trParams({
              'minutes': '$left',
            })}',
      );
    }

    // Starting within the hour
    final minutesToStart = range.start.difference(now).inMinutes;
    if (now.isBefore(range.start) && minutesToStart <= 60) {
      return _ClassStatus(
        badge: AppStrings.startsIn.trParams({
          'minutes': '${minutesToStart + 1}',
        }),
      );
    }

    return const _ClassStatus();
  }
}

class _ClassStatus {
  final bool isLive;
  final double progress;
  final String? badge;

  const _ClassStatus({
    this.isLive = false,
    this.progress = 0,
    this.badge,
  });
}

class _Badge extends StatelessWidget {
  final String text;
  final bool isLive;

  const _Badge({
    required this.text,
    required this.isLive,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0,
        end: 1,
      ),
      duration: AppMotion.medium,
      curve: AppMotion.gentleBack,
      builder: (BuildContext context, double value, Widget? child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppDimensions.paddingOrMargin8,
          vertical: AppDimensions.paddingOrMargin2,
        ),
        decoration: BoxDecoration(
          color: isLive
              ? AppColors.mint.withOpacity(0.15)
              : AppColors.amber.withOpacity(0.18),
          borderRadius: BorderRadius.circular(
            AppDimensions.radius12,
          ),
        ),
        child: AppTextWidget(
          text,
          textColor: isLive ? AppColors.mint : AppColors.amber,
          fontWeight: FontWeight.w600,
          fontSize: AppDimensions.fontSize06,
        ),
      ),
    );
  }
}

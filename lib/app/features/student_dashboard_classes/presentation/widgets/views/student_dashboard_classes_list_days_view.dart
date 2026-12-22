import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/utils/app_date_utils.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_liquid_selector_widget.dart';

import 'package:qyam_novers_mobile/app/core/values/export/export_values.dart';

import 'package:qyam_novers_mobile/app/features/student_dashboard_classes/presentation/student_dashboard_classes_controller.dart';
import 'package:qyam_novers_mobile/app/features/student_dashboard_classes/presentation/ui/student_dashboard_classes_ui_event.dart';

class StudentDashboardClassesListDaysView
    extends GetView<StudentDashboardClassesController> {
  const StudentDashboardClassesListDaysView({
    Key? key,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: const EdgeInsetsDirectional.only(
        bottom: AppDimensions.paddingOrMargin8,
      ),
      child: Obx(
        () {
          // Days with a liquid indicator flowing between them
          return AppLiquidSelectorWidget(
            itemCount: controller.state().weekDays.length,
            selectedIndex: controller.state().selectedDay,
            itemWidth: AppDimensions.width94.w,
            height: AppDimensions.paddingOrMargin40,
            indicatorGradient: isLight
                ? AppColors.linearGradient01
                : AppColors.darkLinearGradient01,
            indicatorShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(
                  AppConstants.opacity_06 / 2,
                ),
                blurRadius: AppDimensions.radius12,
                offset: const Offset(
                  AppDimensions.zero,
                  AppDimensions.paddingOrMargin4,
                ),
              ),
            ],
            itemBackgroundColor: Theme.of(context).cardColor,
            onTap: (int index) {
              controller.on(
                event: StudentDashboardClassesUiEvent.selectDays(
                  dayId: index,
                ),
              );
              controller.on(
                event: StudentDashboardClassesUiEvent.filterClassesByDay(
                  filteredData: controller.state().filteredData,
                ),
              );
            },
            itemBuilder: (BuildContext context, int index, double selection) {
              final unselectedColor = isLight
                  ? AppColors.onPrimaryContainer
                  : AppColors.darkOnPrimaryContainer;

              // Day name, today's day carries a small dot under it
              return Stack(
                alignment: Alignment.center,
                children: [
                  AppTextWidget(
                    controller.state().weekDays[index],
                    textColor: Color.lerp(
                      unselectedColor,
                      AppColors.onPrimary,
                      selection,
                    ),
                    textAlign: TextAlign.center,
                    fontSize: AppDimensions.fontSize08.sp,
                    maxLines: AppConstants.maxLines,
                  ),
                  if (index == AppDateUtils.todayIndexInWeek)
                    PositionedDirectional(
                      bottom: AppDimensions.paddingOrMargin4,
                      child: Container(
                        width: AppDimensions.paddingOrMargin4,
                        height: AppDimensions.paddingOrMargin4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.lerp(
                            AppColors.secondary,
                            AppColors.onPrimary,
                            selection,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

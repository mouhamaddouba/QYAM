import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/values/app_colors.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_liquid_selector_widget.dart';
import 'package:qyam_novers_mobile/app/core/values/app_dimensions.dart';

import 'package:qyam_novers_mobile/app/core/values/constants/app_constants.dart';


import 'package:qyam_novers_mobile/app/features/teacher_dashboard_exams/presentation/teacher_dashboard_exams_controller.dart';
import 'package:qyam_novers_mobile/app/features/teacher_dashboard_exams/presentation/ui/teacher_dashboard_exams_ui_event.dart';

class TeacherDashboardExamsTabsView
    extends GetView<TeacherDashboardExamsController> {
  const TeacherDashboardExamsTabsView({
    Key? key,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Obx(
      () {
        // Tabs with a liquid indicator
        return Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppDimensions.paddingOrMargin6,
          ),
          child: AppLiquidSelectorWidget(
            itemCount: AppConstants.numberTabs02,
            selectedIndex: controller.state().selectedTab,
            height: AppDimensions.paddingOrMargin40,
            indicatorGradient: isLight
                ? AppColors.linearGradient01
                : AppColors.darkLinearGradient01,
            itemBackgroundColor: Theme.of(context).cardColor,
            onTap: (int index) {
              controller.on(
                event: TeacherDashboardExamsUiEvent.tabbedChange(
                  selectTab: index,
                ),
              );
            },
            itemBuilder: (BuildContext context, int index, double selection) {
              return AppTextWidget(
                controller.state().tabs[index].tr,
                textColor: Color.lerp(
                  isLight
                      ? AppColors.onPrimaryContainer
                      : AppColors.darkOnPrimaryContainer,
                  AppColors.onPrimary,
                  selection,
                ),
                fontWeight: FontWeight.w600,
                textAlign: TextAlign.center,
              );
            },
          ),
        );
      },
    );
  }
}

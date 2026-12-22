import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/values/export/export_values.dart';

import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_entrance_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_progress_ring_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_count_up_text_widget.dart';

import 'package:qyam_novers_mobile/app/features/student_dashboard_attendances/presentation/student_dashboard_attendances_controller.dart';

/// The month at a glance: present days, absent days and the attendance rate.
class StudentDashboardAttendancesSummaryView
    extends GetView<StudentDashboardAttendancesController> {
  const StudentDashboardAttendancesSummaryView({
    Key? key,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final attendances = controller.state().attendances;

        if (attendances.isEmpty) {
          return const SizedBox.shrink();
        }

        final present =
            attendances.where((element) => element.value == 'p').length;
        final absent = attendances
            .where((element) => element.value != 'p' && element.value != 'NA')
            .length;
        final schoolDays = present + absent;
        final rate = schoolDays == 0 ? 0.0 : present / schoolDays;

        final isLight = Theme.of(context).brightness == Brightness.light;

        return AppEntranceWidget(
          // Replay when the month changes
          key: ValueKey(
            '${controller.state().year}-${controller.state().month}',
          ),
          child: Container(
            margin: const EdgeInsetsDirectional.only(
              bottom: AppDimensions.paddingOrMargin10,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppDimensions.paddingOrMargin12,
              vertical: AppDimensions.paddingOrMargin10,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(
                AppDimensions.radius16,
              ),
              border: Border.all(
                color: isLight
                    ? AppColors.surfaceVariant
                    : AppColors.darkSurfaceVariant,
              ),
            ),
            child: Row(
              children: [
                // Present
                Expanded(
                  child: _StatTile(
                    value: present,
                    label: AppStrings.presentDays.tr,
                    color: AppColors.mint,
                  ),
                ),

                // Absent
                Expanded(
                  child: _StatTile(
                    value: absent,
                    label: AppStrings.absentDays.tr,
                    color: AppColors.rose,
                  ),
                ),

                // Rate
                Row(
                  children: [
                    AppProgressRingWidget(
                      progress: rate,
                      size: AppDimensions.paddingOrMargin50,
                      strokeWidth: AppDimensions.paddingOrMargin4 + 1,
                      colors: [
                        Theme.of(context).primaryColor,
                        AppColors.mint,
                      ],
                      trackColor: isLight
                          ? AppColors.surfaceVariant
                          : AppColors.darkSurfaceVariant,
                      child: AppCountUpTextWidget(
                        value: rate * 100,
                        suffix: '%',
                        textStyle: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: AppDimensions.fontSize06,
                        ),
                      ),
                    ),

                    // Space
                    const SizedBox(
                      width: AppDimensions.paddingOrMargin8,
                    ),

                    AppTextWidget(
                      AppStrings.attendanceRate.tr,
                      textColor: isLight
                          ? AppColors.onSurfaceVariant
                          : AppColors.darkOnSurfaceVariant,
                      fontSize: AppDimensions.fontSize07,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Colored bar
        Container(
          width: AppDimensions.paddingOrMargin4,
          height: AppDimensions.paddingOrMargin32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(
              AppDimensions.radius12,
            ),
          ),
        ),

        // Space
        const SizedBox(
          width: AppDimensions.paddingOrMargin8,
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCountUpTextWidget(
              value: value,
              textStyle: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: AppDimensions.fontSize10,
              ),
            ),
            AppTextWidget(
              label,
              textColor: Theme.of(context).brightness == Brightness.light
                  ? AppColors.onSurfaceVariant
                  : AppColors.darkOnSurfaceVariant,
              fontSize: AppDimensions.fontSize07,
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_count_up_text_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_progress_ring_widget.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'package:qyam_novers_mobile/app/core/values/export/export_values.dart';
import 'package:qyam_novers_mobile/app/features/teacher_dashboard_exams/domain/entities/teacher_exams.dart';
import 'package:qyam_novers_mobile/app/features/teacher_dashboard_exams/presentation/teacher_dashboard_exams_controller.dart';
import 'package:qyam_novers_mobile/app/features/teacher_dashboard_exams/presentation/widgets/teacher_exams_details_widget.dart';

import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';

class TeacherExamWidget extends GetView<TeacherDashboardExamsController> {
  final TeacherExams exams;

  const TeacherExamWidget({
    Key? key,
    required this.exams,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: AppDimensions.height120.h,
        child: Row(
          children: [
            // The gradient section of the card
            Expanded(
              flex: AppDimensions.flexExpand01,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: Theme.of(context).brightness == Brightness.light
                      ? AppColors.linearGradient01
                      : AppColors.darkLinearGradient01,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingOrMargin10,
                  ),

                  // Type exam and mark ring or countdown
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Type exams
                        AppTextWidget(
                          exams.type.capitalizeFirst ?? exams.type,
                          textStyle:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.onPrimary,
                                  ),
                          maxLines: AppConstants.maxLines,
                        ),

                        // Space
                        const SizedBox(
                          height: AppDimensions.paddingOrMargin10,
                        ),

                        _isDone
                            // Mark ring that sweeps to the grade
                            ? AppProgressRingWidget(
                                progress: exams.maxMark == 0
                                    ? 0
                                    : exams.grade / exams.maxMark,
                                size: AppDimensions.paddingOrMargin60,
                                colors: _ringColors,
                                trackColor: AppColors.onPrimary.withOpacity(
                                  AppConstants.opacity_01 * 2,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppCountUpTextWidget(
                                      value: exams.grade,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: AppColors.onPrimary,
                                            height: 1,
                                          ),
                                    ),
                                    AppTextWidget(
                                      '/${exams.maxMark}',
                                      textColor:
                                          AppColors.onPrimary.withOpacity(
                                        AppConstants.opacity_07,
                                      ),
                                      fontSize: AppDimensions.fontSize06,
                                    ),
                                  ],
                                ),
                              )

                            // Countdown to the exam
                            : Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: AppDimensions.paddingOrMargin10,
                                  vertical: AppDimensions.paddingOrMargin6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.onPrimary.withOpacity(
                                    AppConstants.opacity_01 * 2,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radius12,
                                  ),
                                ),
                                child: AppTextWidget(
                                  _countdown,
                                  textColor: AppColors.onPrimary,
                                  fontWeight: FontWeight.w600,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // The white section of the card

            Expanded(
              flex: AppDimensions.flexExpand02,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppDimensions.paddingOrMargin16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Date exams
                    TeacherExamsDetailsWidget(
                      iconPath: AppAssets.calendar,
                      title: DateFormat("yyyy/MM/dd").format(exams.dateAndTime),
                      textStyle: Theme.of(context).textTheme.displayMedium,
                    ),

                    // Space
                    const SizedBox(
                      height: AppDimensions.paddingOrMargin8,
                    ),

                    // Name exams
                    TeacherExamsDetailsWidget(
                      iconPath: AppAssets.subject,
                      title: exams.subjectName,
                      textStyle: Theme.of(context).textTheme.displaySmall,
                    ),

                    // Space
                    const SizedBox(
                      height: AppDimensions.paddingOrMargin8,
                    ),

                    // Day of exams
                    TeacherExamsDetailsWidget(
                      iconPath: AppAssets.day,
                      title: DateFormat("EEEE", "ar").format(exams.dateAndTime),
                      textStyle: Theme.of(context).textTheme.displaySmall,
                    ),

                    // Space
                    const SizedBox(
                      height: AppDimensions.paddingOrMargin8,
                    ),

                    // Hour of exams
                    TeacherExamsDetailsWidget(
                      iconPath: AppAssets.clock,
                      title: DateFormat("hh:mm aa", "ar")
                          .format(exams.dateAndTime),
                      textStyle: Theme.of(context).textTheme.displaySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isDone => exams.dateAndTime.isBefore(DateTime.now());

  // Green for great marks, amber for fair, rose for low
  List<Color> get _ringColors {
    final ratio = exams.maxMark == 0 ? 0 : exams.grade / exams.maxMark;

    if (ratio >= 0.85) {
      return const [AppColors.mint, AppColors.secondaryContainer];
    }

    if (ratio >= 0.65) {
      return const [AppColors.amber, AppColors.onPrimary];
    }

    return const [AppColors.rose, AppColors.onPrimary];
  }

  String get _countdown {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(
      exams.dateAndTime.year,
      exams.dateAndTime.month,
      exams.dateAndTime.day,
    );
    final days = day.difference(today).inDays;

    if (days <= 0) {
      return AppStrings.examToday.tr;
    }

    if (days == 1) {
      return AppStrings.examTomorrow.tr;
    }

    return AppStrings.examInDays.trParams({
      'days': '$days',
    });
  }
}

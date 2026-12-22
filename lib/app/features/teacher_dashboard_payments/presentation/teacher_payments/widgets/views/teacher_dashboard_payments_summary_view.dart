import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'package:qyam_novers_mobile/app/core/themes/app_themes.dart';
import 'package:qyam_novers_mobile/app/core/values/export/export_values.dart';

import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_entrance_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_aurora_card_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_count_up_text_widget.dart';

import 'package:qyam_novers_mobile/app/features/teacher_dashboard_payments/presentation/teacher_payments/teacher_dashboard_payments_controller.dart';

/// Summary on top of the payments: the last payment counting up, its date and
/// how many payments there are, on an aurora card.
class TeacherDashboardPaymentsSummaryView
    extends GetView<TeacherDashboardPaymentsController> {
  const TeacherDashboardPaymentsSummaryView({
    Key? key,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final payments = controller.state().teacherPayments;

        if (payments.isEmpty) {
          return const SizedBox.shrink();
        }

        final lastPayment = payments.first;
        final totalRecords = controller.state().pagedList.totalRecords;
        final count = totalRecords > 0 ? totalRecords : payments.length;

        final labelStyle = TextStyle(
          color: AppColors.onPrimary.withOpacity(AppConstants.opacity_07),
          fontSize: AppDimensions.fontSize07,
          fontFamily: AppThemes.appFontFamily,
        );

        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppDimensions.paddingOrMargin16,
            AppDimensions.zero,
            AppDimensions.paddingOrMargin16,
            AppDimensions.paddingOrMargin12,
          ),
          child: AppEntranceWidget(
            child: AppAuroraCardWidget(
              gradient: Theme.of(context).brightness == Brightness.light
                  ? AppColors.linearGradient01
                  : AppColors.darkLinearGradient01,
              child: Row(
                children: [
                  // Last payment
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.lastPayment.tr,
                          style: labelStyle,
                        ),

                        // Space
                        const SizedBox(
                          height: AppDimensions.paddingOrMargin4,
                        ),

                        // Amount
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: AppCountUpTextWidget(
                            value: lastPayment.pay,
                            suffix: ' ${AppStrings.currency.tr}',
                            textStyle: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppColors.onPrimary,
                                ),
                          ),
                        ),

                        // Space
                        const SizedBox(
                          height: AppDimensions.paddingOrMargin4,
                        ),

                        // Date
                        AppTextWidget(
                          DateFormat('yyyy/MM/dd').format(
                            lastPayment.dateAndTime,
                          ),
                          textColor: AppColors.onPrimary,
                          fontSize: AppDimensions.fontSize07,
                        ),
                      ],
                    ),
                  ),

                  // Count of payments
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppDimensions.paddingOrMargin16,
                      vertical: AppDimensions.paddingOrMargin10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.onPrimary.withOpacity(
                        AppConstants.opacity_01 * 1.5,
                      ),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius16,
                      ),
                    ),
                    child: Column(
                      children: [
                        AppCountUpTextWidget(
                          value: count,
                          textStyle: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: AppColors.onPrimary,
                              ),
                        ),
                        Text(
                          AppStrings.paymentsCount.tr,
                          style: labelStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

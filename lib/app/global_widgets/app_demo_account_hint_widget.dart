import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/values/export/export_values.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_entrance_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_pressable_widget.dart';
import 'package:qyam_novers_mobile/app/global_widgets/app_text_widget.dart';

/// Shown on the login forms while the app runs on the local mock backend:
/// it lists the demo accounts and fills them in with one tap.
class AppDemoAccountHintWidget extends StatelessWidget {
  final VoidCallback onFill;

  const AppDemoAccountHintWidget({
    Key? key,
    required this.onFill,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    if (!AppUrls.useMockApi) {
      return const SizedBox.shrink();
    }

    final color = Theme.of(context).brightness == Brightness.light
        ? AppColors.secondary
        : AppColors.darkSecondary;

    return AppEntranceWidget(
      index: 3,
      child: AppPressableWidget(
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onFill();
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsetsDirectional.all(
              AppDimensions.paddingOrMargin12,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(AppConstants.opacity_01),
              borderRadius: BorderRadius.circular(
                AppDimensions.radius16,
              ),
              border: Border.all(
                color: color.withOpacity(AppConstants.opacity_06 / 2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: color,
                ),

                // Space
                const SizedBox(
                  width: AppDimensions.paddingOrMargin10,
                ),

                Expanded(
                  child: AppTextWidget(
                    AppStrings.demoAccountsHint.tr,
                    textColor: color,
                    fontSize: AppDimensions.fontSize07,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

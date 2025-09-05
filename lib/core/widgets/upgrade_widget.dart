import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';

class UpgradeWidget extends StatelessWidget {
  UpgradeWidget({super.key, this.bottomMargin});

  final double? bottomMargin;

  final SubscriptionService subC = Get.find();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomMargin ?? 70.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            Assets.lockIcon,
            width: 20.w,
            color: AppColors.bodyColor,
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'You need mameeno premium to\naccess this feature.',
                style: appTextStyle(
                  size: 13,
                  color: AppColors.bodyColor,
                  height: 1.2.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          AppButton(
            height: 34.h,
            text: 'Upgrade',
            onPressed: () => subC.showPaywall(),
          ),
        ],
      ),
    );
  }
}

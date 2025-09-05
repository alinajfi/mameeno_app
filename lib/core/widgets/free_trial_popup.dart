import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';

class FreeTrialPopup extends StatelessWidget {
  const FreeTrialPopup({
    super.key,
    this.communityEnabled,
  });

  final bool? communityEnabled;

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      from: 50.h,
      child: Dialog(
        child: Container(
          height: 360,
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    'Welcome',
                    textAlign: TextAlign.center,
                    style: appTextStyle(
                      size: 16,
                      color: AppColors.titleColor,
                      weight: FontWeight.w700,
                      height: 1.65,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      'To your 14 days free trial of Mameeno Premium.',
                      textAlign: TextAlign.center,
                      style: appTextStyle(
                        color: AppColors.titleColor,
                        height: 1.65,
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.check,
                              color: AppColors.secondary2,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Add content to My Way',
                              style: appTextStyle(
                                size: 14,
                                color: AppColors.bodyColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check,
                              color: AppColors.secondary2,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                'Full access to your inner circle',
                                style: appTextStyle(
                                  size: 14,
                                  color: AppColors.bodyColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check,
                              color: AppColors.secondary2,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                'Stay in touch with messaging feature',
                                style: appTextStyle(
                                  size: 14,
                                  color: AppColors.bodyColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check,
                              color: AppColors.secondary2,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                communityEnabled == true
                                    ? 'Access to the motherly community'
                                    : 'Full control on TO DOs',
                                style: appTextStyle(
                                  size: 14,
                                  color: AppColors.bodyColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

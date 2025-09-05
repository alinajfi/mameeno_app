import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class Subscriptions extends StatelessWidget {
  Subscriptions({super.key});

  final SettingsController settingC = Get.find();
  final SubscriptionService subC = Get.find();
  final isIos = Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: topPadding + 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 10.w),
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: SvgPicture.asset(Assets.chevronLeft),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 3.h),
                    child: Text(
                      'Subscriptions',
                      style: appTextStyle(
                        size: 18,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 54.w),
                ],
              ),
            ),
            SizedBox(height: 30.h),
            Obx(() {
              return Container(
                height: 200.h,
                width: double.maxFinite,
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Column(
                  children: [
                    Text(
                      'Active Subscription',
                      style: appTextStyle(),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Type:',
                          style: appTextStyle(),
                        ),
                        Text(
                          subC.subscription.value?.identifier.capitalize ?? '',
                          style: appTextStyle(),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Purchase Date:',
                          style: appTextStyle(),
                        ),
                        Text(
                          formatDate(
                              subC.subscription.value?.latestPurchaseDate),
                          style: appTextStyle(),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Expiration Date:',
                          style: appTextStyle(),
                        ),
                        Text(
                          formatDate(subC.subscription.value?.expirationDate),
                          style: appTextStyle(),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Auto Renew:',
                          style: appTextStyle(),
                        ),
                        Text(
                          subC.subscription.value?.willRenew == true
                              ? 'Yes'
                              : 'No',
                          style: appTextStyle(),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            SizedBox(height: 20.h),
            Text(
              'Cancel',
              style: appTextStyle(),
            ),
          ],
        ),
      ),
    );
  }
}

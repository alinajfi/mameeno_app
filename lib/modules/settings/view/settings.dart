import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';
import 'package:motherly/modules/settings/view/delete_account_popup.dart';
import 'package:motherly/modules/settings/view/feedback.dart';
import 'package:motherly/modules/settings/view/notification_settings.dart';
import 'package:motherly/modules/settings/view/profile_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthController authC = Get.find();

  final SettingsController setC = Get.find();

  final HomeController homeC = Get.find();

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
                      'Settings',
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
            SizedBox(height: 22.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 28.w),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: setC.getUserDetails(),
                  builder: (context, snapshot) {
                    final docs = snapshot.data?.docs;
                    if (docs != null && docs.isNotEmpty) {
                      final data = docs[0];
                      return Row(
                        children: [
                          Container(
                            height: 48.h,
                            width: 48.h,
                            decoration: BoxDecoration(
                              color: AppColors.borderColor,
                              borderRadius: BorderRadius.circular(100.r),
                              image: DecorationImage(
                                fit: BoxFit.cover,
                                image: NetworkImage(
                                  data['image'] ?? '',
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['name'] ?? '',
                                style: appTextStyle(
                                  weight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                FirebaseAuth.instance.currentUser?.email ?? '',
                                style: appTextStyle(
                                  size: 12,
                                  color: AppColors.bodyColor,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => const ProfileSettings());
                            },
                            child: SvgPicture.asset(
                              Assets.editIcon,
                            ),
                          ),
                        ],
                      );
                    } else {
                      return const SizedBox();
                    }
                  }),
            ),
            SizedBox(height: 50.h),
            ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
              onTap: () {
                Get.to(() => NotificationSettings());
              },
              leading: SvgPicture.asset(
                Assets.notificationSettings,
              ),
              title: Text(
                'Notifications',
                style: appTextStyle(
                  weight: FontWeight.w500,
                ),
              ),
            ),
            // ListTile(
            //   contentPadding: EdgeInsets.symmetric(horizontal: 28.w),
            //   onTap: () {
            //     Get.to(() => Subscriptions());
            //   },
            //   leading: SvgPicture.asset(
            //     Assets.dollarIcon,
            //     width: 17.sp,
            //   ),
            //   title: Text(
            //     'Subscriptions',
            //     style: appTextStyle(
            //       weight: FontWeight.w500,
            //     ),
            //   ),
            // ),
            // SizedBox(height: 10.h),
            Container(
              height: 1.h,
              width: double.maxFinite,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              color: AppColors.borderColor,
            ),
            SizedBox(height: 10.h),
            ListTile(
              onTap: () {
                Get.to(() => const FeedbackScreen());
              },
              contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
              leading: SvgPicture.asset(
                Assets.helpAndFeedback,
              ),
              title: Text(
                'Help & Feedback',
                style: appTextStyle(
                  weight: FontWeight.w500,
                ),
              ),
            ),
            ListTile(
              onTap: () {
                showDialog(
                  barrierDismissible: true,
                  context: context,
                  builder: (context) {
                    return DeleteAccountPopup();
                  },
                );
              },
              contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
              leading: SvgPicture.asset(
                Assets.logoutIcon,
              ),
              title: Text(
                'Delete Account',
                style: appTextStyle(
                  weight: FontWeight.w500,
                ),
              ),
            ),
            ListTile(
              onTap: () => authC.logout(),
              contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
              leading: Icon(
                Icons.logout,
                color: AppColors.secondary2,
                size: 16.sp,
              ),
              title: Text(
                'Logout',
                style: appTextStyle(
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

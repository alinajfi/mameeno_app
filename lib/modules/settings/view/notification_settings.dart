import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class NotificationSettings extends StatelessWidget {
  NotificationSettings({super.key});

  final SettingsController settingC = Get.find();
  final NotificationController notificationC = Get.find();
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
                      'Notifications',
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
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: settingC.getUserDetails(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: SizedBox(
                      height: 20.h,
                      width: 20.h,
                      child: const CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 1.5,
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error Loading Notification Settings!',
                      style: appTextStyle(
                        weight: FontWeight.w500,
                      ),
                    ),
                  );
                } else {
                  final data = snapshot.data?.docs[0];
                  return Column(
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: 14.w, right: 14.w),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.borderColor,
                            ),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.only(
                            left: 12.w,
                            right: 12.w,
                            bottom: 4.h,
                            top: 4.h,
                          ),
                          title: Text(
                            'Turn On Notifications',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                          trailing: Container(
                            width: 34.w,
                            height: 34.h,
                            padding: EdgeInsets.only(top: 4.h),
                            child: FittedBox(
                              child: CupertinoSwitch(
                                value: data?['notifications_enabled'] ?? false,
                                onChanged: (value) async {
                                  if (value == true) {
                                    final status = await notificationC
                                        .requestNotificationPermission();
                                    if (status ==
                                        AuthorizationStatus.authorized) {
                                      settingC.updateNotificationPref(
                                        'notifications_enabled',
                                        value,
                                      );
                                    }
                                  } else {
                                    settingC.updateNotificationPref(
                                      'notifications_enabled',
                                      value,
                                    );
                                  }
                                },
                                activeColor: AppColors.switchColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 14.w, right: 14.w),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.borderColor,
                            ),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.only(
                            left: 12.w,
                            right: 12.w,
                            bottom: 4.h,
                            top: 4.h,
                          ),
                          title: Text(
                            'Messaging',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                          trailing: Container(
                            width: 34.w,
                            height: 34.h,
                            padding: EdgeInsets.only(top: 4.h),
                            child: FittedBox(
                              child: CupertinoSwitch(
                                value: data?['notify_on_message'] ?? false,
                                onChanged: (value) {
                                  if (data?['notifications_enabled'] ?? false) {
                                    settingC.updateNotificationPref(
                                      'notify_on_message',
                                      value,
                                    );
                                  }
                                },
                                activeColor: AppColors.switchColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 14.w, right: 14.w),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.borderColor,
                            ),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.only(
                            left: 12.w,
                            right: 12.w,
                            bottom: 4.h,
                            top: 4.h,
                          ),
                          title: Text(
                            'New Post',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                          trailing: Container(
                            width: 34.w,
                            height: 34.h,
                            padding: EdgeInsets.only(top: 4.h),
                            child: FittedBox(
                              child: CupertinoSwitch(
                                value: data?['notify_on_post'] ?? false,
                                onChanged: (value) {
                                  if (data?['notifications_enabled'] ?? false) {
                                    settingC.updateNotificationPref(
                                      'notify_on_post',
                                      value,
                                    );
                                  }
                                },
                                activeColor: AppColors.switchColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 14.w, right: 14.w),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.borderColor,
                            ),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.only(
                            left: 12.w,
                            right: 12.w,
                            bottom: 4.h,
                            top: 4.h,
                          ),
                          title: Text(
                            'Engagement on your posts',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                          trailing: Container(
                            width: 34.w,
                            height: 34.h,
                            padding: EdgeInsets.only(top: 4.h),
                            child: FittedBox(
                              child: CupertinoSwitch(
                                value: data?['notify_on_engagement'] ?? false,
                                onChanged: (value) {
                                  if (data?['notifications_enabled'] ?? false) {
                                    settingC.updateNotificationPref(
                                      'notify_on_engagement',
                                      value,
                                    );
                                  }
                                },
                                activeColor: AppColors.switchColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Container(
                      //   margin: EdgeInsets.only(left: 14.w, right: 14.w),
                      //   decoration: const BoxDecoration(
                      //     border: Border(
                      //       bottom: BorderSide(
                      //         color: AppColors.borderColor,
                      //       ),
                      //     ),
                      //   ),
                      //   child: ListTile(
                      //     contentPadding: EdgeInsets.only(
                      //       left: 12.w,
                      //       right: 12.w,
                      //       bottom: 4.h,
                      //       top: 4.h,
                      //     ),
                      //     title: Text(
                      //       'Task Reminder',
                      //       style: appTextStyle(
                      //         weight: FontWeight.w500,
                      //       ),
                      //     ),
                      //     trailing: Container(
                      //       width: 34.w,
                      //       height: 34.h,
                      //       padding: EdgeInsets.only(top: 4.h),
                      //       child: FittedBox(
                      //         child: CupertinoSwitch(
                      //           value: data?['notify_on_task'] ?? false,
                      //           onChanged: (value) {
                      //             if (data?['notifications_enabled'] ?? false) {
                      //               settingC.updateNotificationPref(
                      //                 'notify_on_task',
                      //                 value,
                      //               );
                      //             }
                      //           },
                      //           activeColor: AppColors.switchColor,
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

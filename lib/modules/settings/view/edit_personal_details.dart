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
import 'package:motherly/core/widgets/edit_address_sheet.dart';
import 'package:motherly/core/widgets/edit_personal_detail_sheet.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';
import 'package:motherly/modules/settings/view/change_password.dart';

class EditPersonalDetails extends StatelessWidget {
  EditPersonalDetails({super.key});

  final SettingsController setC = Get.find();
  final HomeController homeC = Get.find();

  final isIos = Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: setC.getUserDetails(),
          builder: (context, snapshot) {
            final data = snapshot.data?.docs[0];
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                            'Personal Details',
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
                  SizedBox(height: 18.h),
                  EditPersonalDetailWidget(
                    icon: Assets.personalDetails,
                    title: 'Name',
                    value: data?['name'] ?? '',
                    type: 'name',
                  ),
                  EditPersonalDetailWidget(
                    icon: Assets.emailIcon,
                    title: 'Email',
                    value: FirebaseAuth.instance.currentUser?.email ?? '',
                    type: 'email',
                  ),
                  EditPersonalDetailWidget(
                    icon: Assets.phoneIcon,
                    title: 'Phone',
                    value: data?['phone'] ?? '',
                    type: 'phone',
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.to(() => ChangePassword());
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 16.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 20.h,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.borderColor,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            Assets.lockIcon,
                            color: AppColors.secondary2,
                          ),
                          SizedBox(width: 28.w),
                          Text(
                            'Change Password',
                            style: appTextStyle(weight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Address',
                              style: appTextStyle(
                                weight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) {
                                    return EditAddressSheet(
                                      country: data?['country'] ?? '',
                                      state: data?['state'] ?? '',
                                      city: data?['city'] ?? '',
                                    );
                                  },
                                );
                              },
                              child: SvgPicture.asset(
                                Assets.editIcon,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${data?['city'] ?? ''} ${data?['state'] ?? ''} ${data?['country'] ?? ''}',
                          style: appTextStyle(
                            color: AppColors.bodyColor,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class EditPersonalDetailWidget extends StatelessWidget {
  const EditPersonalDetailWidget({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.type,
  });

  final String title;
  final String value;
  final String icon;
  final String type;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 22.h,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.borderColor,
          ),
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            color: AppColors.secondary2,
          ),
          SizedBox(width: 28.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextStyle(
                  size: 12,
                  color: AppColors.bodyColor,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                value,
                style: appTextStyle(weight: FontWeight.w500),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) {
                    return EditPersonalDetailSheet(
                      title: title,
                      fieldType: type,
                      value: value,
                    );
                  });
            },
            child: SvgPicture.asset(
              Assets.editIcon,
            ),
          ),
        ],
      ),
    );
  }
}

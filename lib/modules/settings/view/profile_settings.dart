import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/core/widgets/edit_baby_sex_sheet.dart';
import 'package:motherly/core/widgets/edit_due_date_sheet.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';
import 'package:motherly/modules/settings/view/edit_personal_details.dart';
import 'package:motherly/modules/settings/view/update_profile_image.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({super.key, this.showBackIcon});
  final bool? showBackIcon;

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  final SettingsController setC = Get.find();
  File? profileImage;

  void onImagePick() async {
    final XFile? image =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      Get.to(() => UpdateProfileImage(image: File(image.path)));
    }
  }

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
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: topPadding +
                          (widget.showBackIcon == false ? 28.h : 10.h),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        widget.showBackIcon == false
                            ? SizedBox(width: 54.w)
                            : Padding(
                                padding: EdgeInsets.only(left: 10.w),
                                child: IconButton(
                                  onPressed: () => Get.back(),
                                  icon: SvgPicture.asset(Assets.chevronLeft),
                                ),
                              ),
                        Padding(
                          padding: EdgeInsets.only(top: 3.h),
                          child: Text(
                            'Profile',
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
                  SizedBox(height: 34.h),
                  Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    children: [
                      Container(
                        height: 100.h,
                        width: 100.h,
                        decoration: BoxDecoration(
                          color: AppColors.greyButton,
                          borderRadius: BorderRadius.circular(100.r),
                          image: DecorationImage(
                            image: NetworkImage(data?['image'] ?? ''),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onImagePick,
                        child: Container(
                          height: 34.h,
                          width: 34.h,
                          padding: EdgeInsets.all(7.w),
                          decoration: BoxDecoration(
                            color: AppColors.secondary2,
                            borderRadius: BorderRadius.circular(100.r),
                            border: Border.all(
                              width: 3.5.sp,
                              color: AppColors.white,
                            ),
                          ),
                          child: SvgPicture.asset(
                            Assets.addIcon,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 50.h),
                  ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
                    onTap: () {
                      Get.to(() => EditPersonalDetails());
                    },
                    leading: SvgPicture.asset(
                      Assets.personalDetails,
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Details',
                          style: appTextStyle(
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Name, Email, Password, Phone',
                          style: appTextStyle(
                            size: 12,
                            color: AppColors.bodyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    height: 1.h,
                    width: double.maxFinite,
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    color: AppColors.borderColor,
                  ),
                  SizedBox(height: 10.h),
                  ListTile(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) {
                          return EditBabySexSheet(
                            title: 'Baby\'s Sex',
                            value: data?['baby_sex'],
                          );
                        },
                      );
                    },
                    contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
                    leading: SvgPicture.asset(
                      Assets.babySexIcon,
                    ),
                    title: Text(
                      'Baby\'s Sex',
                      style: appTextStyle(
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) {
                          return EditDueDateSheet(
                            title: 'Due Date',
                            value: data?['due_date'] != null
                                ? data!['due_date'].toDate()
                                : null,
                          );
                        },
                      );
                    },
                    contentPadding: EdgeInsets.symmetric(horizontal: 30.w),
                    leading: SvgPicture.asset(
                      Assets.dueDateIcon,
                    ),
                    title: Text(
                      'Due Date',
                      style: appTextStyle(
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              );
            }),
      ),
    );
  }
}

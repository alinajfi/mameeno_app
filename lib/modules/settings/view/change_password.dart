import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class ChangePassword extends StatelessWidget {
  ChangePassword({super.key});

  final SettingsController setC = Get.find();
  final TextEditingController passC = TextEditingController();
  final TextEditingController confirmPassC = TextEditingController();
  final isIos = Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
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
                      'Change Password',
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
            SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 100.h),
                  AppTextField(
                    controller: passC,
                    obscure: true,
                    icon: Assets.lockIcon,
                    hint: 'New password',
                  ),
                  SizedBox(height: 26.h),
                  AppTextField(
                    controller: confirmPassC,
                    obscure: true,
                    icon: Assets.lockIcon,
                    hint: 'Confirm password',
                  ),
                  SizedBox(height: 70.h),
                  Obx(() {
                    return AppButton(
                      text: setC.showLogout.value ? 'Logout' : 'Update',
                      width: double.maxFinite,
                      margin: EdgeInsets.symmetric(horizontal: 70.w),
                      radius: 16,
                      loading: setC.updating.value,
                      onPressed: () {
                        if (setC.showLogout.value) {
                          final AuthController authC = Get.find();
                          authC.logout();
                          setC.showLogout.value = false;
                        } else {
                          setC.updatePassword(
                            passC.text.trim(),
                            confirmPassC.text.trim(),
                          );
                        }
                      },
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

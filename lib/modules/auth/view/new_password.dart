import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/view/login.dart';

class NewPassword extends StatelessWidget {
  NewPassword({super.key});

  final TextEditingController passC = TextEditingController();
  final TextEditingController confirmPassC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: 154.h),
                  Column(
                    children: [
                      Text(
                        'New Password',
                        style: appTextStyle(
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 70.h),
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
                      SizedBox(height: 28.h),
                      AppButton(
                        text: 'Update and Login',
                        width: double.maxFinite,
                        margin: EdgeInsets.symmetric(horizontal: 70.w),
                        radius: 16,
                        onPressed: () {
                          Get.offAll(() => Login());
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 40.h),
                child: IconButton(
                  onPressed: () => Get.back(),
                  icon: SvgPicture.asset(Assets.chevronLeft),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

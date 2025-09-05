import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';

class ForgotPassword extends StatelessWidget {
  ForgotPassword({super.key});
  final TextEditingController emailC = TextEditingController();
  final AuthController authC = Get.find();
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
                        'Forgot Password',
                        style: appTextStyle(
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 70.h),
                      AppTextField(
                        controller: emailC,
                        inputType: TextInputType.emailAddress,
                        icon: Assets.emailIcon,
                        hint: 'Email address',
                      ),
                      SizedBox(height: 26.h),
                      Obx(() {
                        return AppButton(
                          text: authC.sentForgotEmail.value
                              ? 'Login'
                              : 'Send Email',
                          width: double.maxFinite,
                          margin: EdgeInsets.symmetric(horizontal: 70.w),
                          loading: authC.sendingForgotEmail.value,
                          radius: 16,
                          onPressed: () {
                            if (authC.sentForgotEmail.value) {
                              Get.back();
                            } else {
                              authC.sendPasswordResetEmail(emailC.text.trim());
                            }
                          },
                        );
                      }),
                      SizedBox(height: 12.h),
                      GestureDetector(
                        onTap: () {
                          if (!authC.sendingForgotEmail.value) {
                            authC.sendPasswordResetEmail(emailC.text.trim());
                          }
                        },
                        child: Text(
                          'Resend',
                          style: appTextStyle(
                            color: AppColors.primary,
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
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

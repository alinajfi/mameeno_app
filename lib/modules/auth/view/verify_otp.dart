import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:pinput/pinput.dart';

class VerifyOtp extends StatelessWidget {
  VerifyOtp({super.key, this.fromSignup, this.email, this.password});
  final bool? fromSignup;
  final String? email;
  final String? password;

  final TextEditingController controller = TextEditingController();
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
                        'OTP Code',
                        style: appTextStyle(
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'Please check your spam folder in case\nyou haven\'t received an email.',
                        textAlign: TextAlign.center,
                        style: appTextStyle(
                          size: 14,
                          color: AppColors.bodyColor,
                          weight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 30.h),
                      Pinput(
                        controller: controller,
                        cursor: Container(
                          height: 20.h,
                          width: 2.w,
                          color: AppColors.primary,
                        ),
                        defaultPinTheme: PinTheme(
                          width: 66.w,
                          height: 52.h,
                          margin: EdgeInsets.symmetric(horizontal: 2.w),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColors.borderColor, width: 2),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          textStyle: appTextStyle(
                            color: AppColors.bodyColor,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(height: 26.h),
                      Obx(() {
                        return Visibility(
                          visible: authC.signupError.value.isNotEmpty,
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 34.w),
                                child: Text(
                                  authC.signupError.value,
                                  textAlign: TextAlign.center,
                                  style: appTextStyle(
                                    size: 14,
                                    color: Colors.redAccent,
                                    weight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              SizedBox(height: 26.h),
                            ],
                          ),
                        );
                      }),
                      Obx(() {
                        return AppButton(
                          text: 'Done',
                          width: double.maxFinite,
                          margin: EdgeInsets.symmetric(horizontal: 70.w),
                          radius: 16,
                          loading: authC.signingUp.value,
                          onPressed: () {
                            authC.verifyOTP(
                              controller.text,
                              fromSignup ?? false,
                              email!,
                              password!,
                            );
                          },
                        );
                      }),
                      SizedBox(height: 22.h),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'Resend',
                          style: appTextStyle(
                            color: AppColors.primary,
                            size: 14,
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

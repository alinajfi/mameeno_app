import 'package:flutter/gestures.dart';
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

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final AuthController authC = Get.find();
  final TextEditingController emailC = TextEditingController();
  final TextEditingController passwordC = TextEditingController();
  final RxBool obscurePassword = true.obs; // Add this for password visibility

  bool termsAccepted = false;

  @override
  Widget build(BuildContext context) {
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 154.h),
                  Column(
                    children: [
                      Text(
                        'Sign Up',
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
                      // AppTextField(
                      //   controller: passwordC,
                      //   obscure: true,
                      //   icon: Assets.lockIcon,
                      //   hint: 'Password',
                      // ),
                      Obx(() => AppTextField(
                            // ← Wrapped in Obx()
                            controller: passwordC,
                            obscure: obscurePassword.value, // ← Now reactive
                            icon: Assets.lockIcon,
                            hint: 'Password',
                            trailing: GestureDetector(
                              // ← Now eye icon
                              onTap: () {
                                obscurePassword.value = !obscurePassword.value;
                              },
                              child: Icon(
                                obscurePassword.value
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.bodyColor,
                                size: 20,
                              ),
                            ),
                          )),
                      SizedBox(height: 8.h),
                      Padding(
                        padding: EdgeInsets.only(right: 6.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 38.w,
                              child: Checkbox(
                                  side: BorderSide(
                                    color: AppColors.bodyColor.withOpacity(0.3),
                                    width: 2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  value: termsAccepted,
                                  onChanged: (value) {
                                    setState(() {
                                      termsAccepted = value ?? false;
                                    });
                                  }),
                            ),
                            RichText(
                              text: TextSpan(
                                text: 'Accept ',
                                style: appTextStyle(size: 12),
                                children: [
                                  TextSpan(
                                    text: 'Terms of Service',
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () async {
                                        // final url = Uri.parse(
                                        //   'https://www.sites.google.com/view/take2solutions/home',
                                        // );
                                        // if (!await launchUrl(
                                        //   url,
                                        //   mode: LaunchMode.inAppWebView,
                                        // )) {
                                        //   throw Exception(
                                        //       'Could not launch Privacy Policy $url');
                                        // }
                                      },
                                    style: appTextStyle(
                                      size: 12.sp,
                                      weight: FontWeight.w500,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' and ',
                                    style: appTextStyle(size: 12),
                                  ),
                                  TextSpan(
                                    text: 'Privacy Policy.',
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () async {
                                        // final url = Uri.parse(
                                        //   'https://www.sites.google.com/view/take2solutions/home',
                                        // );
                                        // if (!await launchUrl(
                                        //   url,
                                        //   mode: LaunchMode.inAppWebView,
                                        // )) {
                                        //   throw Exception(
                                        //       'Could not launch Privacy Policy $url');
                                        // }
                                      },
                                    style: appTextStyle(
                                      size: 12.sp,
                                      weight: FontWeight.w500,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32.h),
                      Obx(() {
                        return AppButton(
                          text: 'Sign Up',
                          width: double.maxFinite,
                          margin: EdgeInsets.symmetric(horizontal: 70.w),
                          radius: 16,
                          loading: authC.sendingSignupOtp.value,
                          textColor: termsAccepted
                              ? AppColors.white
                              : AppColors.titleColor,
                          backgroundColor: termsAccepted
                              ? AppColors.primary
                              : AppColors.greyButton,
                          onPressed: termsAccepted
                              ? () async {
                                  authC.sendSignupOTP(
                                    emailC.text.trim(),
                                    passwordC.text.trim(),
                                  );
                                }
                              : null,
                        );
                      }),
                      SizedBox(height: 32.h),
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
        bottomNavigationBar: Container(
          margin: EdgeInsets.only(top: 60.h),
          height: 96.h,
          child: Column(
            children: [
              Text(
                'Already have an account?',
                style: appTextStyle(
                  color: AppColors.bodyColor,
                ),
              ),
              SizedBox(height: 6.h),
              GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Text(
                  'Login',
                  style: appTextStyle(
                    color: AppColors.primary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

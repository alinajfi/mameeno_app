import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/auth/view/forgot_password.dart';
import 'package:motherly/modules/auth/view/signup.dart';

class Login extends StatelessWidget {
  Login({super.key});

  final TextEditingController emailC = TextEditingController();
  final TextEditingController passwordC = TextEditingController();
  final AuthController authC = Get.find();
  final RxBool obscurePassword = true.obs; // Add this for password visibility

  @override
  Widget build(BuildContext context) {
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(height: 154.h),
              Column(
                children: [
                  Text(
                    'Login',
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
                  Obx(() => AppTextField(
                        controller: passwordC,
                        obscure: obscurePassword.value,
                        icon: Assets.lockIcon,
                        hint: 'Password',
                        trailing: GestureDetector(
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
                  SizedBox(height: 12.h),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.w),
                      child: GestureDetector(
                        onTap: () {
                          Get.to(() => ForgotPassword());
                        },
                        child: Text(
                          'Forgot your password?',
                          style: appTextStyle(
                            size: 12,
                            color: AppColors.bodyColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 28.h),
                  Obx(() {
                    return AppButton(
                      text: 'Login',
                      width: double.maxFinite,
                      margin: EdgeInsets.symmetric(horizontal: 70.w),
                      radius: 16,
                      loading: authC.loggingIn.value,
                      onPressed: () {
                        authC.login(emailC.text.trim(), passwordC.text.trim());
                      },
                    );
                  }),
                  SizedBox(height: 30.h),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          margin: EdgeInsets.only(top: 60.h),
          height: 96.h,
          child: Column(
            children: [
              Text(
                'Don\'t have an account?',
                style: appTextStyle(
                  color: AppColors.bodyColor,
                ),
              ),
              SizedBox(height: 6.h),
              GestureDetector(
                onTap: () {
                  Get.to(() => const Signup());
                },
                child: Text(
                  'Sign Up',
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

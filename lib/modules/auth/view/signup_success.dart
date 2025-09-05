import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/onboarding/features_onboarding.dart';

class SignupSuccess extends StatelessWidget {
  const SignupSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              Assets.signupSuccess,
            ),
            SizedBox(height: 36.h),
            Text(
              'Yay - You Signed Up\nSuccessfully!',
              textAlign: TextAlign.center,
              style: appTextStyle(
                size: 30,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          margin: EdgeInsets.only(bottom: 56.h),
          child: AppButton(
            text: 'Continue',
            width: double.maxFinite,
            margin: EdgeInsets.symmetric(horizontal: 70.w),
            radius: 16,
            onPressed: () {
              Get.offAll(() => const FeaturesOnboarding());
            },
          ),
        ),
      ),
    );
  }
}

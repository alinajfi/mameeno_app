import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommunityPopup extends StatelessWidget {
  const CommunityPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      from: 50.h,
      child: Dialog(
        child: Container(
          height: 383.h,
          width: double.maxFinite,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            children: [
              Text(
                'By using Mameeno, you agree to respect all members and their opinions, avoid discriminatory or offensive language, and engage in positive discussions. Disrespectful behavior, hate speech, or sharing private information without consent is prohibited. Violations may result in content removal or account suspension. Click "Accept" to agree and continue.',
                textAlign: TextAlign.center,
                style: appTextStyle(
                  color: AppColors.bodyColor,
                  height: 1.65,
                ),
              ),
              SizedBox(height: 14.h),
              AppButton(
                height: 52,
                text: 'Accept',
                width: double.maxFinite,
                margin: EdgeInsets.only(left: 10.w, right: 10.w),
                backgroundColor: AppColors.primary,
                textColor: AppColors.white,
                radius: 16,
                onPressed: () async {
                  final CommunityController comC = Get.find();
                  comC.showCommunityPopup.value = false;
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  prefs.setBool(
                    AppConst.SHOW_COMMUNITY_POPUP,
                    false,
                  );
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

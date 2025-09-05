import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';

class DeleteAccountPopup extends StatelessWidget {
  DeleteAccountPopup({super.key});
  final AuthController authC = Get.find();
  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      from: 50.h,
      child: Dialog(
        child: Container(
          height: 256.h,
          width: double.maxFinite,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            children: [
              Text(
                'Delete Account',
                textAlign: TextAlign.center,
                style: appTextStyle(
                  size: 16,
                  color: AppColors.titleColor,
                  height: 1.65,
                  weight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Are you sure, you want to delete your account? This action will delete your account permanently!',
                textAlign: TextAlign.center,
                style: appTextStyle(
                  color: AppColors.bodyColor,
                  height: 1.65,
                ),
              ),
              SizedBox(height: 50.h),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      height: 46,
                      text: 'Cancel',
                      width: double.maxFinite,
                      backgroundColor: AppColors.greyButton,
                      textColor: AppColors.titleColor,
                      radius: 16,
                      onPressed: () => Get.back(),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Obx(() {
                      return AppButton(
                        height: 46,
                        text: 'Delete',
                        width: double.maxFinite,
                        backgroundColor: AppColors.primary,
                        textColor: AppColors.white,
                        radius: 16,
                        loading: authC.deletingAccount.value,
                        onPressed: () async {
                          await authC.deleteAccount();
                        },
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

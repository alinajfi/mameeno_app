import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';

class ConfirmationPopup extends StatelessWidget {
  ConfirmationPopup({
    super.key,
    required this.title,
    required this.description,
    required this.onConfirm,
  });
  final String title;
  final String description;
  final Function() onConfirm;

  final TextEditingController codeC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      from: 50.h,
      child: Dialog(
        child: Container(
          height: 227.h,
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              bottom: 16.h,
              top: 20.h,
            ),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: appTextStyle(
                    size: 16,
                    color: AppColors.titleColor,
                    weight: FontWeight.w700,
                    height: 1.65,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: appTextStyle(
                    color: AppColors.bodyColor,
                    height: 1.65,
                  ),
                ),
                SizedBox(height: 46.h),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        height: 46,
                        text: 'Cancel',
                        width: double.maxFinite,
                        backgroundColor: AppColors.primary,
                        textColor: AppColors.white,
                        radius: 16,
                        onPressed: () => Get.back(),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: AppButton(
                        height: 46,
                        text: 'Confirm',
                        width: double.maxFinite,
                        backgroundColor: AppColors.primary,
                        textColor: AppColors.white,
                        radius: 16,
                        onPressed: onConfirm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

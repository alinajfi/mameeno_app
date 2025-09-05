import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.height,
    this.backgroundColor,
    this.textColor,
    required this.text,
    this.width,
    this.margin,
    this.radius,
    this.loading,
    this.loadingColor,
    this.onPressed,
  });

  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final String text;
  final double? width;
  final EdgeInsets? margin;
  final double? radius;
  final bool? loading;
  final Color? loadingColor;
  final Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height?.h ?? 48.h,
      width: width,
      margin: margin,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: backgroundColor ?? AppColors.primary,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius?.r ?? 8.r),
          ),
        ),
        onPressed: onPressed,
        child: loading == true
            ? SizedBox(
                height: 20.h,
                width: 20.h,
                child: CircularProgressIndicator(
                  color: loadingColor ?? AppColors.white,
                  strokeWidth: 1.5,
                ),
              )
            : Text(
                text,
                style: appTextStyle(
                  weight: FontWeight.w500,
                  color: textColor ?? AppColors.white,
                ),
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';

class BackgroundShapes extends StatelessWidget {
  const BackgroundShapes({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.maxFinite,
      width: double.maxFinite,
      color: AppColors.bgColor,
      child: Stack(
        children: [
          Positioned(
            top: 128.h,
            left: 27.w,
            child: Opacity(
              opacity: 0.5,
              child: SvgPicture.asset(Assets.bgShape1),
            ),
          ),
          Positioned(
            top: 59.h,
            right: 0,
            child: Opacity(
              opacity: 0.4,
              child: SvgPicture.asset(Assets.bgShape2),
            ),
          ),
          Positioned(
            bottom: 170.h,
            left: 0,
            child: Opacity(
              opacity: 0.5,
              child: SvgPicture.asset(Assets.bgShape3),
            ),
          ),
          Positioned(
            bottom: 30.h,
            right: 0,
            child: Opacity(
              opacity: 0.5,
              child: SvgPicture.asset(Assets.bgShape4),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

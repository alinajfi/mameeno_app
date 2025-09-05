import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:motherly/core/utils/app_colors.dart';

TextStyle appTextStyle({
  double? size,
  FontWeight? weight,
  Color? color,
  double? height,
  double? spacing,
  TextDecoration? decoration,
}) {
  return TextStyle(
    fontSize: size?.sp ?? 14.sp,
    fontWeight: weight ?? FontWeight.w400,
    color: color ?? AppColors.titleColor,
    height: height,
    letterSpacing: spacing,
    decoration: decoration,
    decorationColor: color,
  );
}

String formatDate(String? date) {
  if (date != null) {
    DateTime dateTime = DateTime.parse(date);

    String formattedDate = DateFormat('dd/MM/yyyy').format(dateTime);
    return formattedDate;
  } else {
    return '';
  }
}

String convertDateTime(String inputDateTimeString) {
  // Parse the input string into a DateTime object
  DateTime dateTime = DateTime.parse(inputDateTimeString);

  // Format the date part
  String formattedDate = DateFormat('dd/MM/yyyy').format(dateTime);

  // Format the time part
  String formattedTime = DateFormat('h:mm a').format(dateTime);

  // Convert the time to lowercase
  formattedTime = formattedTime.toLowerCase();

  // Combine the formatted date and time
  String result = '$formattedDate $formattedTime';

  return result;
}

Duration getDateDifference(DateTime from, DateTime to) {
  final difference = to.difference(from);
  return difference;
}

SnackbarController showSnackBar(
  String title,
  String message, {
  int? duration,
  bool? isError,
}) {
  return Get.snackbar(
    title,
    message,
    titleText: Text(
      title,
      style: appTextStyle(
        color: isError ?? false ? Colors.redAccent : AppColors.primary,
        size: 17,
        weight: FontWeight.w600,
        height: 0,
      ),
    ),
    messageText: Text(
      message,
      style: appTextStyle(
        color: AppColors.titleColor,
        size: 13,
        height: 0,
      ),
    ),
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
    margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.w),
    borderRadius: 8.r,
    duration: Duration(seconds: duration ?? 4),
    backgroundColor:
        isError ?? false ? AppColors.lightRed : AppColors.lightPrimary,
  );
}

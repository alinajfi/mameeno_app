import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class OfferingSheet extends StatefulWidget {
  const OfferingSheet({super.key});

  @override
  State<OfferingSheet> createState() => _OfferingSheetState();
}

class _OfferingSheetState extends State<OfferingSheet> {
  final isIos = Platform.isIOS;
  bool loading = true;
  Offering? offering;
  Package? selectedPackage;
  String errorMessage = '';

  void getOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      if (offerings.current != null) {
        setState(() {
          offering = offerings.current;
          selectedPackage = offerings.current?.monthly;
        });
      }
    } on PlatformException catch (e, stack) {
      print(e.message);
      print(stack);
      setState(() {
        loading = false;
        errorMessage =
            'Error loading subscription packages, please try again or contact with us.';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getOfferings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 4.w,
              top: 10.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Mameeno Premium',
                  style: appTextStyle(
                    size: 20,
                    color: AppColors.titleColor,
                    weight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  padding: EdgeInsets.only(top: 4.w),
                  icon: Icon(
                    Icons.close,
                    size: 26.sp,
                    color: AppColors.titleColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check,
                      color: AppColors.secondary2,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Add content to My Way',
                      style: appTextStyle(
                        size: 16,
                        color: AppColors.bodyColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    const Icon(
                      Icons.check,
                      color: AppColors.secondary2,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Full access to your inner circle',
                      style: appTextStyle(
                        size: 16,
                        color: AppColors.bodyColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check,
                      color: AppColors.secondary2,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'Stay in touch with messaging feature',
                        style: appTextStyle(
                          size: 16,
                          color: AppColors.bodyColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    const Icon(
                      Icons.check,
                      color: AppColors.secondary2,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      "Access to the mameeno community",
                      style: appTextStyle(
                        size: 16,
                        color: AppColors.bodyColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                offering != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Try 14 days for free. Then ${offering?.availablePackages[0].storeProduct.priceString} ${offering?.availablePackages[0].packageType.name.capitalize}',
                            style: appTextStyle(
                              size: 14,
                              color: AppColors.titleColor,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          Column(
                            children:
                                offering!.availablePackages.map((package) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedPackage = package;
                                  });
                                },
                                child: Container(
                                  height: 60.h,
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 16.w),
                                  margin: EdgeInsets.only(bottom: 10.h),
                                  decoration: BoxDecoration(
                                    color: selectedPackage == package
                                        ? AppColors.primary
                                        : AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        package.packageType.name.capitalize ??
                                            '',
                                        style: appTextStyle(
                                          size: 18,
                                          color: selectedPackage == package
                                              ? AppColors.white
                                              : Colors.black,
                                          weight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        package.storeProduct.priceString ?? '',
                                        style: appTextStyle(
                                          size: 18,
                                          color: selectedPackage == package
                                              ? AppColors.white
                                              : Colors.black,
                                          weight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          SizedBox(height: 10.h),
                        ],
                      )
                    : const SizedBox(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Terms of Service',
                      style: appTextStyle(
                        size: 12,
                        color: AppColors.primary,
                        weight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      ' and ',
                      style: appTextStyle(
                        size: 12,
                        color: AppColors.bodyColor,
                      ),
                    ),
                    Text(
                      'Privacy Policy',
                      style: appTextStyle(
                        size: 12,
                        color: AppColors.primary,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

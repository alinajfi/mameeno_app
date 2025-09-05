import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:share_plus/share_plus.dart';

class ReferralPopup extends StatefulWidget {
  const ReferralPopup({
    super.key,
  });

  @override
  State<ReferralPopup> createState() => _ReferralPopupState();
}

class _ReferralPopupState extends State<ReferralPopup> {
  var user = {};

  void getUser() async {
    final collection = FirebaseFirestore.instance.collection('users');
    final doc =
        await collection.doc(FirebaseAuth.instance.currentUser?.uid).get();
    if (doc.exists) {
      user = doc.data()!;
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    getUser();
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      from: 50.h,
      child: Dialog(
        child: Container(
          height: 325.h,
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: const Icon(
                    Icons.close,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 24.w, right: 24.w, bottom: 20.h),
                child: Column(
                  children: [
                    Text(
                      user['referral_code'] ?? '',
                      textAlign: TextAlign.center,
                      style: appTextStyle(
                        size: 28,
                        color: AppColors.titleColor,
                        weight: FontWeight.w700,
                        height: 1.65,
                      ),
                    ),
                    Text(
                      'Share this code with your partner, family member or fellow pregnant girlfriend, so that they can see your selection in My Way and to discuss any topics related to your pregnancy or postpartum, easily.',
                      textAlign: TextAlign.center,
                      style: appTextStyle(
                        color: AppColors.bodyColor,
                        height: 1.65,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    AppButton(
                      height: 52,
                      text: 'Share',
                      width: double.maxFinite,
                      margin: EdgeInsets.only(left: 10.w, right: 10.w),
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.white,
                      radius: 16,
                      onPressed: () {
                        Share.share(
                          '${user['name'] ?? 'A user'} has invited you to join their Inner Circle on Mameeno. Want to accept the invite?\n1. Download Mameeno in your App store / Play store\n2. Sign up\n3. Insert the code: ${user['referral_code']} to connect.',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

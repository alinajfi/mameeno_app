import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';

class JoinCirclePopup extends StatefulWidget {
  const JoinCirclePopup({
    super.key,
  });

  @override
  State<JoinCirclePopup> createState() => _ReferralPopupState();
}

class _ReferralPopupState extends State<JoinCirclePopup> {
  var user = {};
  final TextEditingController codeC = TextEditingController();
  final HomeController homec = Get.find();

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
          height: 370,
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
                child: Column(
                  children: [
                    Text(
                      'Join Inner Circle',
                      textAlign: TextAlign.center,
                      style: appTextStyle(
                        size: 16,
                        color: AppColors.titleColor,
                        weight: FontWeight.w700,
                        height: 1.65,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'Enter the referral code to join an\nInner Circle:',
                      textAlign: TextAlign.center,
                      style: appTextStyle(
                        color: AppColors.bodyColor,
                        height: 1.65,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    AppTextField(
                      margin: EdgeInsets.zero,
                      controller: codeC,
                      hint: 'Add Code',
                      maxLength: 6,
                    ),
                    SizedBox(height: 50.h),
                    Obx(() {
                      return AppButton(
                        height: 52,
                        text: 'Join now',
                        width: 226.w,
                        backgroundColor: AppColors.primary,
                        textColor: AppColors.white,
                        radius: 16,
                        loading: homec.joiningCircle.value,
                        onPressed: () {
                          homec.joinCircle(codeC.text.trim());
                        },
                      );
                    }),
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

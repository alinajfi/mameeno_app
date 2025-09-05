import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController feedbackC = TextEditingController();
  double rating = 4;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: topPadding + 10.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 10.w),
                  child: IconButton(
                    onPressed: () => Get.back(),
                    icon: SvgPicture.asset(Assets.chevronLeft),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 3.h),
                  child: Text(
                    'Feedback',
                    style: appTextStyle(
                      size: 18,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 54.w),
              ],
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 42.h),
                Text(
                  'Feedback',
                  style: appTextStyle(
                    color: AppColors.primary,
                    size: 24,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  'How satisfied are you with the app?',
                  style: appTextStyle(
                    color: AppColors.bodyColor,
                    size: 14,
                    height: 1.7,
                  ),
                ),
                SizedBox(height: 16.h),
                RatingBar.builder(
                  initialRating: 4,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: false,
                  itemCount: 5,
                  glow: false,
                  itemPadding: EdgeInsets.symmetric(horizontal: 3.w),
                  unratedColor: AppColors.grey.withOpacity(0.3),
                  itemBuilder: (context, _) => const Icon(
                    Icons.star_rate_rounded,
                    color: AppColors.ratingStarColor,
                  ),
                  onRatingUpdate: (value) {
                    setState(() {
                      rating = value;
                    });
                  },
                ),
                SizedBox(height: 30.h),
                IntrinsicHeight(
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: 100.h,
                      maxHeight: 200.h,
                    ),
                    child: AppTextField(
                      controller: feedbackC,
                      hint: 'Enter Feedback',
                      maxLines: null,
                      expandable: true,
                      verticalAlign: Alignment.topLeft,
                      contentPadding: EdgeInsets.only(top: 12.h, bottom: 12.h),
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                AppButton(
                  text: 'Submit',
                  width: double.maxFinite,
                  margin: EdgeInsets.symmetric(horizontal: 70.w),
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.white,
                  radius: 16,
                  onPressed: () {
                    AuthController authC = Get.find();
                    final user = authC.currentUser.value;
                    if (user != null) {
                      FirebaseFirestore.instance.collection('feedback').add({
                        'userId': user.uid,
                        'userEmail': user.email ?? '',
                        'rating': rating,
                        'feedback': feedbackC.text,
                        'createdAt': Timestamp.now(),
                        'checked': false,
                      }).then((value) {
                        Get.back();
                        showSnackBar(
                          'Your feedback matters!',
                          'Thank you for giving feedback on our service.',
                          isError: false,
                        );
                      });
                    }
                  },
                ),
                SizedBox(height: 22.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

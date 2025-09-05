import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/auth/view/create_profile.dart';
import 'package:motherly/modules/auth/view/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeaturesOnboarding extends StatefulWidget {
  const FeaturesOnboarding({super.key});

  @override
  State<FeaturesOnboarding> createState() => _FeaturesOnboardingState();
}

class _FeaturesOnboardingState extends State<FeaturesOnboarding> {
  PageController controller = PageController();
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
                top: 56.h, left: 88.w, right: 88.w, bottom: 42.h),
            child: Column(
              children: [
                Text(
                  'Welcome to',
                  style: appTextStyle(size: 21.sp, weight: FontWeight.w700),
                ),
                SizedBox(height: 2.h),
                Image.asset(Assets.logo),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              reverse: false,
              physics: const NeverScrollableScrollPhysics(),
              controller: controller,
              children: [
                Column(
                  children: [
                    Flexible(
                      flex: 9,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 56.w),
                        child: SvgPicture.asset(
                          Assets.walkthrough1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your journey to confident motherhood starts here. 🌸',
                            textAlign: TextAlign.center,
                            style: appTextStyle(
                              size: 19,
                              weight: FontWeight.w500,
                              color: AppColors.primary,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(
                            height: 14.h,
                          ),
                          Text(
                            '✨ Unbiased guidance for every stage of motherhood.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '✨ Templates, Task Tracker & other resources',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '✨ Community Support from moms like you.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 12.h,
                          ),
                          Align(
                            child: Text(
                              'And much more!',
                              style: appTextStyle(
                                size: 15,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10.h,
                          ),
                          Container(
                            alignment: Alignment.center,
                            width: double.maxFinite,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffE4F8F8),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              'Let’s make motherhood your way. 💕',
                              style: appTextStyle(
                                size: 16,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Flexible(
                      flex: 7,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: SvgPicture.asset(
                          Assets.overview2,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            child: Text(
                              'How Should You Get Started? 🤩',
                              textAlign: TextAlign.center,
                              style: appTextStyle(
                                size: 19,
                                weight: FontWeight.w500,
                                color: AppColors.primary,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 14.h,
                          ),
                          Text(
                            '🌟 Pick Your Module: Choose one of the 4 modules that best fits your stage.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '🌟 Explore & Learn: Dive into topics you’re curious about.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '🌟 Make It Yours: Add your favorites to “My Way” and build your personalized guide.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Flexible(
                      flex: 7,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: SvgPicture.asset(
                          Assets.overview3,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            child: Text(
                              'Share the Love! 💌',
                              textAlign: TextAlign.center,
                              style: appTextStyle(
                                size: 19,
                                weight: FontWeight.w500,
                                color: AppColors.primary,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 14.h,
                          ),
                          Text(
                            'Want to keep your loved ones in the loop? Share your personalized “My Way” plan with your Inner Circle.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 16.h,
                          ),
                          Text(
                            '👫 Invite your husband, partner, friend, or mom to join you on Mameeno. Together, you can stay connected and supported every step of the way.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Flexible(
                      flex: 7,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: SvgPicture.asset(
                          Assets.overview4,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            child: Text(
                              'Lightbulb Moment? 💡',
                              textAlign: TextAlign.center,
                              style: appTextStyle(
                                size: 19,
                                weight: FontWeight.w500,
                                color: AppColors.primary,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 16.h,
                          ),
                          Text(
                            'When inspiration strikes while exploring Mameeno, we’ve got you covered!',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '✅ Jot down tasks effortlessly in your TO DO List.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '✅ Stay organized and keep track of everything motherhood brings your way.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            'Motherhood made manageable, one step at a time. 🌟',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Flexible(
                      flex: 7,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Image.asset(Assets.overview5),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            child: Text(
                              'Time to Connect, Share & Laugh! 🎉',
                              textAlign: TextAlign.center,
                              style: appTextStyle(
                                size: 19,
                                weight: FontWeight.w500,
                                color: AppColors.primary,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 14.h,
                          ),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Join the ',
                                  style: appTextStyle(
                                    size: 13,
                                    weight: FontWeight.w500,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Community',
                                  style: appTextStyle(
                                    size: 13,
                                    weight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      '—your judgment-free zone for all things motherhood.',
                                  style: appTextStyle(
                                    size: 13,
                                    weight: FontWeight.w500,
                                    height: 1.3.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '💬 Read and comment on articles that get real about pregnancy and postpartum.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '😂 Explore “Shorts”, sharing your story, swapping tips, and enjoy a laugh with other moms.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '✨ Have Your Say by suggesting topics and help shape the conversation.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Flexible(
                      flex: 9,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 56.w),
                        child: SvgPicture.asset(
                          Assets.walkthrough1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            child: Text(
                              'Enjoy Your 14-Day Free Trial! 🎁',
                              textAlign: TextAlign.center,
                              style: appTextStyle(
                                size: 19,
                                weight: FontWeight.w500,
                                color: AppColors.primary,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 14.h,
                          ),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Explore ',
                                  style: appTextStyle(
                                    size: 13,
                                    weight: FontWeight.w500,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Mameeno Premium',
                                  style: appTextStyle(
                                    size: 13,
                                    weight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' with no limits for the next14 days—completely free!',
                                  style: appTextStyle(
                                    size: 13,
                                    weight: FontWeight.w500,
                                    height: 1.3.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            '🌟 After your trial, choose what works best: a monthly subscription or a one-time upgrade.',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(
                            height: 8.h,
                          ),
                          Text(
                            'Your journey, your choice. No pressure, just support. 💕',
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.symmetric(horizontal: 18.w),
        height: 120.h,
        child: Column(
          children: [
            SizedBox(
              width: 80.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (dotIndex) {
                    return Container(
                      height: 6.w,
                      width: dotIndex == index ? 20.w : 6.w,
                      decoration: BoxDecoration(
                        color: dotIndex == index
                            ? AppColors.grey
                            : AppColors.greyButton,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              height: 30.h,
            ),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Skip',
                    backgroundColor: AppColors.greyButton,
                    textColor: AppColors.titleColor,
                    onPressed: () {
                      Get.off(() => Login());
                    },
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: AppButton(
                    text: index == 5 ? '👉 Get started!' : '👉 Got it!',
                    textColor: AppColors.white,
                    onPressed: () async {
                      if (index < 5) {
                        await controller.animateToPage(
                          index + 1,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                        );
                        setState(() {
                          index++;
                        });
                      } else {
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        prefs.setBool(AppConst.NEW_USER, false);
                        Get.offAll(() => const CreateProfile());
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

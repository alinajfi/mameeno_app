import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/auth/view/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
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
            child: Image.asset(Assets.logo),
          ),
          Expanded(
            child: PageView(
              reverse: false,
              physics: const ClampingScrollPhysics(), // CHANGED: Enable swiping
              controller: controller,
              onPageChanged: (newIndex) {
                // ADDED: Handle swipe changes
                setState(() {
                  index = newIndex;
                });
              },
              children: [
                Column(
                  children: [
                    Container(
                      height: 300.h,
                      padding: EdgeInsets.symmetric(horizontal: 56.w),
                      child: SvgPicture.asset(
                        Assets.walkthrough1,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 110.h,
                      margin: EdgeInsets.symmetric(horizontal: 18.w),
                      child: Text(
                        'Navigate motherhood\nwith confidence.',
                        textAlign: TextAlign.center,
                        style: appTextStyle(
                          size: 27,
                          weight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Container(
                      height: 300.h,
                      padding: EdgeInsets.symmetric(horizontal: 56.w),
                      child: SvgPicture.asset(
                        Assets.walkthrough2,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 110.h,
                      margin: EdgeInsets.symmetric(horizontal: 18.w),
                      child: Text(
                        'Bias and judgement-free\nadvice.',
                        textAlign: TextAlign.center,
                        style: appTextStyle(
                          size: 27,
                          weight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                Column(
                  children: [
                    Container(
                      height: 300.h,
                      padding: EdgeInsets.symmetric(horizontal: 56.w),
                      child: SvgPicture.asset(
                        Assets.walkthrough3,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 110.h,
                      margin: EdgeInsets.symmetric(horizontal: 18.w),
                      child: Text(
                        'Empowering women every\nstep of their pregnancy &\npostpartum.',
                        textAlign: TextAlign.center,
                        style: appTextStyle(
                          size: 27,
                          weight: FontWeight.w400,
                          height: 1.25,
                        ),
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
        height: 160.h,
        child: Column(
          children: [
            SizedBox(
              width: 42.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  3,
                  (dotIndex) {
                    return GestureDetector(
                      // ADDED: Make dots clickable
                      onTap: () {
                        controller.animateToPage(
                          dotIndex,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                        setState(() {
                          index = dotIndex;
                        });
                      },
                      child: Container(
                        height: 6.w,
                        width: dotIndex == index ? 20.w : 6.w,
                        decoration: BoxDecoration(
                          color: dotIndex == index
                              ? AppColors.grey
                              : AppColors.greyButton,
                          borderRadius: BorderRadius.circular(10),
                        ),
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
                    text: index == 2 ? 'Get Started' : 'Next',
                    textColor: AppColors.white,
                    onPressed: () async {
                      if (index < 2) {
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
                        Get.off(() => Login());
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

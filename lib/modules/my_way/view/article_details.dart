import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/like_button.dart';
import 'package:motherly/modules/home/controller/modules_controller.dart';
import 'package:motherly/modules/my_way/controller/my_way_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleDetails extends StatefulWidget {
  const ArticleDetails({super.key, required this.option});
  final dynamic option;

  @override
  State<ArticleDetails> createState() => _ArticleDetailsState();
}

class _ArticleDetailsState extends State<ArticleDetails> {
  final isIos = Platform.isIOS;
  final MyWayController wayC = Get.find();
  final ModulesController moduleC = Get.find();
  final SubscriptionService subC = Get.find();
  bool added = false;

  void checkAdded(String id) async {
    bool success = await moduleC.checkAdded(id);
    print('Success: $success');
    setState(() {
      added = success;
    });
  }

  Future<void> openLink(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  void initState() {
    super.initState();
    checkAdded(widget.option.id);
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            height: 68.h,
            width: double.maxFinite,
            margin: EdgeInsets.only(top: topPadding.h + 6.h),
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderColor,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  icon: SvgPicture.asset(Assets.chevronLeft),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 3.h),
                  child: Text(
                    widget.option['module'] ?? '',
                    style: appTextStyle(
                      size: 18,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 38.w),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      widget.option['topicTitle'],
                      style: appTextStyle(weight: FontWeight.w500),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Container(
                    height: 220.h,
                    margin: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      color: AppColors.borderColor,
                      borderRadius: BorderRadius.circular(16.r),
                      image: DecorationImage(
                        image: NetworkImage(
                          widget.option['topicImage'] ?? '',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      widget.option['option']['title'] ?? '',
                      style: appTextStyle(
                        size: 18,
                        weight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      widget.option['option']['description'] ?? '',
                      style: appTextStyle(
                        color: AppColors.bodyColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Visibility(
                    visible: widget.option['option']['links'].length > 0,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'Further Resources',
                        style: appTextStyle(
                          size: 16,
                          weight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      right: 16.w,
                      left: 16.w,
                      top: 5.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                          widget.option['option']['links'].length, (index) {
                        return GestureDetector(
                          onTap: () {
                            openLink(
                              widget.option['option']['links'][index]['link'],
                            );
                          },
                          child: Text(
                            widget.option['option']['links'][index]['name'],
                            style: appTextStyle(
                              size: 15,
                              color: AppColors.secondary1,
                              decoration: TextDecoration.underline,
                              height: 1.7.sp,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Obx(() {
                    return !subC.isPro.value
                        ? const SizedBox()
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Add To - ',
                                style: appTextStyle(
                                  color: AppColors.primary,
                                  height: 1.55.h,
                                ),
                              ),
                              LikeButton(
                                isLiked: added,
                                onTap: (
                                  bool isLiked,
                                  AnimationController controller,
                                ) async {
                                  controller
                                      .reverse()
                                      .then((value) => controller.forward());
                                  if (added) {
                                    await moduleC
                                        .removeFromAdded(widget.option.id)
                                        .then((value) {
                                      setState(() {
                                        added = false;
                                      });
                                    });
                                  } else {
                                    await moduleC
                                        .addToMyWay2(
                                      widget.option['module'],
                                      widget.option['topicTitle'],
                                      widget.option['topicImage'],
                                      widget.option['optionId'],
                                      widget.option['option'],
                                    )
                                        .then((value) {
                                      setState(() {
                                        added = true;
                                      });
                                    });
                                  }
                                },
                              ),
                              Text(
                                ' - My Way',
                                style: appTextStyle(
                                  color: AppColors.primary,
                                  size: 14,
                                  height: 1.55.h,
                                ),
                              ),
                            ],
                          );
                  }),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

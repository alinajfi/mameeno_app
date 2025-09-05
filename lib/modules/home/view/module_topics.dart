import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/home/controller/modules_controller.dart';
import 'package:motherly/modules/home/view/module_topic_detail.dart';

class ModuleTopics extends StatelessWidget {
  ModuleTopics({super.key, this.title, this.intro, this.id});
  final String? id;
  final String? title;
  final String? intro;

  final isIos = Platform.isIOS;
  final ModulesController moduleC = Get.find();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    title ?? '',
                    style: appTextStyle(
                      size: 18,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 44.w),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Introduction',
                          style: appTextStyle(
                            size: 18,
                            weight: FontWeight.w700,
                            color: AppColors.titleColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          intro ?? '',
                          style: appTextStyle(
                            color: AppColors.bodyColor,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Divider(
                    color: AppColors.borderColor,
                    height: 20.h,
                  ),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: moduleC.getTopics(id ?? ""),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: SizedBox(
                            height: 20.h,
                            width: 20.h,
                            child: const CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 1.5,
                            ),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error Loading Topics!',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                        );
                      } else {
                        final topics = snapshot.data?.docs ?? [];

                        return ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 0.h,
                          ),
                          children: List.generate(topics.length, (index) {
                            return GestureDetector(
                              onTap: () => Get.to(
                                () => ModuleTopicDetail(
                                  moduleId: id ?? '',
                                  moduleName: title ?? '',
                                  topicId: topics[index].id,
                                  title: topics[index]['title'] ?? '',
                                  description:
                                      topics[index]['description'] ?? '',
                                  image: topics[index]['image'] ?? '',
                                  index: index + 1,
                                ),
                              ),
                              child: Container(
                                height: 60.h,
                                width: double.maxFinite,
                                color: AppColors.white,
                                margin: EdgeInsets.only(bottom: 16.h),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${index + 1}. ${topics[index]['title'] ?? ''}',
                                      style: appTextStyle(
                                        size: 16,
                                        color: AppColors.secondary1,
                                        weight: FontWeight.w500,
                                        height: 1.5.h,
                                      ),
                                    ),
                                    Text(
                                      topics[index]['description'] ?? '',
                                      maxLines: 1,
                                      style: appTextStyle(
                                        color: AppColors.bodyColor,
                                        size: 12,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          }),
                        );
                      }
                    },
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

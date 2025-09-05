import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:motherly/modules/community/view/post_details.dart';

class UserPosts extends StatelessWidget {
  UserPosts({
    super.key,
    required this.userId,
    required this.userName,
  });

  final String userId;
  final String userName;

  final isIos = Platform.isIOS;
  final CommunityController communityC = Get.find();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return Scaffold(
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
                    userName,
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
          SizedBox(height: 22.h),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: communityC.getUserPosts(userId),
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
                    'Error Loading Posts!',
                    style: appTextStyle(
                      weight: FontWeight.w500,
                    ),
                  ),
                );
              } else if (snapshot.data?.size == 0) {
                return Center(
                  child: Text(
                    'No post has been added!',
                    style: appTextStyle(
                      weight: FontWeight.w500,
                    ),
                  ),
                );
              } else {
                final data = snapshot.data?.docs ?? [];
                return Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      bottom: 30.h,
                    ),
                    itemCount: data.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 164.h,
                      mainAxisSpacing: 18.h,
                    ),
                    itemBuilder: (_, index) {
                      return GestureDetector(
                        onTap: () {
                          Get.to(
                            () => PostDetails(
                              details: data[index],
                              fromUserPosts: true,
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 7.5.w),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.borderColor,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                height: 105.h,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    fit: BoxFit.cover,
                                    image: NetworkImage(data[index]['image']),
                                  ),
                                  color: AppColors.borderColor,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              SizedBox(height: 11.h),
                              Text(
                                data[index]['title'],
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: appTextStyle(
                                  color: AppColors.bodyColor,
                                  height: 1.3,
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

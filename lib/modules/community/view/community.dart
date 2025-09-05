import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/upgrade_widget.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:motherly/modules/community/view/create_post.dart';
import 'package:motherly/modules/community/view/post_details.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';

class Community extends StatelessWidget {
  Community({super.key});

  final CommunityController communityC = Get.find();
  final SubscriptionService subC = Get.find();
  final HomeController homeC = Get.find();
  final bool _usePaymentSystem = false;

  final isIos = Platform.isIOS;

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
            padding: EdgeInsets.only(left: 20.w, right: 6.w),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderColor,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Community',
                  style: appTextStyle(
                    size: 18,
                    weight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                _usePaymentSystem
                    ? Obx(() {
                        return subC.isPro.value
                            ? PopupMenuButton(
                                onSelected: (value) {
                                  communityC.filterBy.value = value;
                                },
                                padding: EdgeInsets.zero,
                                color: AppColors.white,
                                itemBuilder: (context) {
                                  return [
                                    PopupMenuItem(
                                      value: 'My Posts',
                                      child: Text(
                                        'My Posts',
                                        style: appTextStyle(),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'Latest',
                                      child: Text(
                                        'Latest',
                                        style: appTextStyle(),
                                      ),
                                    ),
                                  ];
                                },
                                icon: Container(
                                  height: 24.h,
                                  width: 24.h,
                                  margin: EdgeInsets.only(top: 3.h),
                                  child: SvgPicture.asset(
                                    Assets.filterIcon,
                                  ),
                                ),
                              )
                            : const SizedBox();
                      })
                    : PopupMenuButton(
                        onSelected: (value) {
                          communityC.filterBy.value = value;
                        },
                        padding: EdgeInsets.zero,
                        color: AppColors.white,
                        itemBuilder: (context) {
                          return [
                            PopupMenuItem(
                              value: 'My Posts',
                              child: Text(
                                'My Posts',
                                style: appTextStyle(),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'Latest',
                              child: Text(
                                'Latest',
                                style: appTextStyle(),
                              ),
                            ),
                          ];
                        },
                        icon: Container(
                          height: 24.h,
                          width: 24.h,
                          margin: EdgeInsets.only(top: 3.h),
                          child: SvgPicture.asset(
                            Assets.filterIcon,
                          ),
                        ),
                      ),
              ],
            ),
          ),
          Expanded(
            child: _usePaymentSystem
                ? Obx(() {
                    return !subC.isPro.value
                        ? UpgradeWidget()
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(height: 22.h),
                                Padding(
                                  padding: EdgeInsets.only(left: 20.w),
                                  child: Text(
                                    communityC.filterBy.value,
                                    style: appTextStyle(
                                      size: 18,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 18.h),
                                SizedBox(
                                  width: double.maxFinite,
                                  child: StreamBuilder<
                                      QuerySnapshot<Map<String, dynamic>>>(
                                    stream: communityC.getPosts(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return Center(
                                          child: SizedBox(
                                            height: 20.h,
                                            width: 20.h,
                                            child:
                                                const CircularProgressIndicator(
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

                                        return GridView.builder(
                                          shrinkWrap: true,
                                          padding: EdgeInsets.only(
                                            left: 20.w,
                                            right: 20.w,
                                            bottom: 190.h,
                                          ),
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: data.length,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            mainAxisExtent: 164.h,
                                            mainAxisSpacing: 18.h,
                                          ),
                                          itemBuilder: (_, index) {
                                            final isCurrentUser =
                                                homeC.user['id'] ==
                                                    data[index]['userID'];
                                            return GestureDetector(
                                              onTap: () {
                                                Get.to(
                                                  () => PostDetails(
                                                    details: data[index],
                                                  ),
                                                );
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 7.5.w),
                                                decoration: const BoxDecoration(
                                                  border: Border(
                                                    bottom: BorderSide(
                                                      color:
                                                          AppColors.borderColor,
                                                    ),
                                                  ),
                                                ),
                                                child: Column(
                                                  children: [
                                                    Stack(
                                                      children: [
                                                        Container(
                                                          height: 105.h,
                                                          decoration:
                                                              BoxDecoration(
                                                            image:
                                                                DecorationImage(
                                                              fit: BoxFit.cover,
                                                              image: NetworkImage(
                                                                  data[index][
                                                                      'image']),
                                                            ),
                                                            color: AppColors
                                                                .borderColor,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        16.r),
                                                          ),
                                                        ),
                                                        Visibility(
                                                          visible:
                                                              isCurrentUser,
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .end,
                                                            children: [
                                                              Container(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                  horizontal:
                                                                      10.w,
                                                                  vertical: 6.h,
                                                                ),
                                                                margin:
                                                                    EdgeInsets
                                                                        .only(
                                                                  top: 4.sp,
                                                                  right: 4.sp,
                                                                ),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color:
                                                                      AppColors
                                                                          .white,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              100.r),
                                                                ),
                                                                child: Text(
                                                                  data[index][
                                                                      'status'],
                                                                  maxLines: 1,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style:
                                                                      appTextStyle(
                                                                    size: 10,
                                                                    color: AppColors
                                                                        .titleColor,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 11.h),
                                                    Text(
                                                      data[index]['title'],
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: appTextStyle(
                                                        color:
                                                            AppColors.bodyColor,
                                                        height: 1.3,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                  })
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(height: 22.h),
                        Padding(
                          padding: EdgeInsets.only(left: 20.w),
                          child: Text(
                            communityC.filterBy.value,
                            style: appTextStyle(
                              size: 18,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
                        SizedBox(
                          width: double.maxFinite,
                          child: StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>>(
                            stream: communityC.getPosts(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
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

                                return GridView.builder(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.only(
                                    left: 20.w,
                                    right: 20.w,
                                    bottom: 190.h,
                                  ),
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: data.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisExtent: 164.h,
                                    mainAxisSpacing: 18.h,
                                  ),
                                  itemBuilder: (_, index) {
                                    final isCurrentUser = homeC.user['id'] ==
                                        data[index]['userID'];
                                    return GestureDetector(
                                      onTap: () {
                                        Get.to(
                                          () => PostDetails(
                                            details: data[index],
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 7.5.w),
                                        decoration: const BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: AppColors.borderColor,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Stack(
                                              children: [
                                                Container(
                                                  height: 105.h,
                                                  decoration: BoxDecoration(
                                                    image: DecorationImage(
                                                      fit: BoxFit.cover,
                                                      image: NetworkImage(
                                                          data[index]['image']),
                                                    ),
                                                    color:
                                                        AppColors.borderColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16.r),
                                                  ),
                                                ),
                                                Visibility(
                                                  visible: isCurrentUser,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                          horizontal: 10.w,
                                                          vertical: 6.h,
                                                        ),
                                                        margin: EdgeInsets.only(
                                                          top: 4.sp,
                                                          right: 4.sp,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      100.r),
                                                        ),
                                                        child: Text(
                                                          data[index]['status'],
                                                          maxLines: 1,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: appTextStyle(
                                                            size: 10,
                                                            color: AppColors
                                                                .titleColor,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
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
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: AppButton(
          height: 52,
          text: 'New Post',
          width: double.maxFinite,
          margin: EdgeInsets.only(bottom: 96.h, left: 70.w, right: 70.w),
          backgroundColor: AppColors.lightPrimary,
          textColor: AppColors.primary,
          radius: 16,
          onPressed: () {
            if (_usePaymentSystem) {
              if (subC.isPro.value) {
                showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) {
                      return const CreatePost();
                    });
              } else {
                subC.showPaywall();
              }
            } else {
              showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) {
                    return const CreatePost();
                  });
            }
          }),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/my_way_articles_listview.dart';
import 'package:motherly/core/widgets/profile_appbar.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/my_way/controller/my_way_controller.dart';

class MyWay extends StatelessWidget {
  MyWay({super.key});
  final MyWayController wayC = Get.put(MyWayController());
  final SubscriptionService subC = Get.find();
  final HomeController homeC = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProfileAppBar(),
          Expanded(
            child: Obx(() {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 18.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hey ${homeC.user['name']}',
                            style: appTextStyle(
                              size: 20,
                              weight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            'Check out the list of YOUR preferences here:',
                            style: appTextStyle(
                              size: 14,
                              weight: FontWeight.w700,
                              color: AppColors.bodyColor,
                            ),
                          ),
                          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream: wayC.getCircle(),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Center(
                                  child: Text(
                                    'Error Loading Circle!',
                                    style: appTextStyle(
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              } else {
                                final data = snapshot.data?.docs ?? [];
                                return data.isNotEmpty
                                    ? Column(
                                        children: [
                                          SizedBox(height: 16.h),
                                          AppButton(
                                            height: 36.h,
                                            text: 'View Circle',
                                            onPressed: () {
                                              showModalBottomSheet(
                                                isScrollControlled: true,
                                                context: context,
                                                backgroundColor:
                                                    AppColors.white,
                                                constraints: BoxConstraints(
                                                  minHeight: 300.h,
                                                  maxHeight: 500.h,
                                                ),
                                                builder: (context) {
                                                  return CircleMyWay();
                                                },
                                              );
                                            },
                                          ),
                                        ],
                                      )
                                    : const SizedBox();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 28.h),
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: wayC.getOptions(),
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
                              'Error Loading My Way!',
                              style: appTextStyle(
                                weight: FontWeight.w500,
                              ),
                            ),
                          );
                        } else {
                          final data = snapshot.data?.docs ?? [];
                          final pregnancy = data
                              .where((item) => item['module'] == 'Pregnancy');
                          final birthPrep = data.where(
                              (item) => item['module'] == 'Birth Preparation');
                          final ppMom = data.where(
                              (item) => item['module'] == 'Postpartum - Mama');
                          final ppBaby = data.where(
                              (item) => item['module'] == 'Postpartum - Baby');
                          return data.isNotEmpty
                              ? Column(
                                  children: [
                                    pregnancy.isNotEmpty
                                        ? MyWayArticlesListView(
                                            heading: 'PREGNANCY',
                                            options: pregnancy.toList(),
                                          )
                                        : const SizedBox(),
                                    birthPrep.isNotEmpty
                                        ? MyWayArticlesListView(
                                            heading: 'Birth Preparation',
                                            options: birthPrep.toList(),
                                          )
                                        : const SizedBox(),
                                    ppMom.isNotEmpty
                                        ? MyWayArticlesListView(
                                            heading: 'Postpartum - Mama',
                                            options: ppMom.toList(),
                                          )
                                        : const SizedBox(),
                                    ppBaby.isNotEmpty
                                        ? MyWayArticlesListView(
                                            heading: 'Postpartum - Baby',
                                            options: ppBaby.toList(),
                                          )
                                        : const SizedBox(),
                                  ],
                                )
                              : Align(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 40.w,
                                    ),
                                    child: Text(
                                      'Browse through the 4 modules, adding your preferences to My Way which will\nshow up here.',
                                      textAlign: TextAlign.center,
                                      style: appTextStyle(),
                                    ),
                                  ),
                                );
                        }
                      },
                    ),
                    SizedBox(height: 110.h),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class CircleMyWay extends StatelessWidget {
  CircleMyWay({
    super.key,
  });

  final MyWayController wayC = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                child: Container(
                  width: 36.sp,
                  height: 2.sp,
                  decoration: BoxDecoration(
                    color: AppColors.grey,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'View the preferences of your circle.',
                textAlign: TextAlign.center,
                style: appTextStyle(
                  size: 16,
                  weight: FontWeight.w500,
                  color: AppColors.titleColor,
                ),
              ),
              SizedBox(height: 20.h),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: wayC.getCircle(),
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
                        'Error Loading Circle!',
                        style: appTextStyle(
                          weight: FontWeight.w500,
                        ),
                      ),
                    );
                  } else {
                    final data = snapshot.data?.docs ?? [];

                    return Column(
                      children: List.generate(data.length, (index) {
                        return Obx(() {
                          final userId =
                              FirebaseAuth.instance.currentUser?.uid ?? '';
                          return GestureDetector(
                            onTap: () {
                              if (index == data.length) {
                                wayC.userId.value = userId;
                              } else {
                                wayC.userId.value = data[index]['id'];
                              }
                            },
                            child: Container(
                              height: 50.h,
                              width: double.maxFinite,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              margin: EdgeInsets.only(bottom: 8.h),
                              alignment: Alignment.centerLeft,
                              color: wayC.userId.value == data[index]['id']
                                  ? AppColors.lightPrimary
                                  : Colors.transparent,
                              child: Text(
                                data[index]['name'] ?? '',
                                style: appTextStyle(
                                  weight: FontWeight.w500,
                                  size: 16,
                                ),
                              ),
                            ),
                          );
                        });
                      }),
                    );
                  }
                },
              ),
              Obx(() {
                return GestureDetector(
                  onTap: () {
                    wayC.userId.value = wayC.myId.value;
                  },
                  child: Container(
                    height: 50.h,
                    width: double.maxFinite,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    margin: EdgeInsets.only(bottom: 8.h),
                    alignment: Alignment.centerLeft,
                    color: wayC.userId.value == wayC.myId.value
                        ? AppColors.lightPrimary
                        : Colors.transparent,
                    child: Text(
                      'My Way',
                      style: appTextStyle(
                        weight: FontWeight.w500,
                        size: 16,
                      ),
                    ),
                  ),
                );
              })
            ],
          ),
          AppButton(
            margin: EdgeInsets.only(bottom: 20.h),
            width: 200.w,
            text: 'Done',
            onPressed: () => Get.back(),
          ),
        ],
      ),
    );
  }
}

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/settings/view/settings.dart';

class ProfileAppBar extends StatefulWidget {
  const ProfileAppBar({
    super.key,
  });

  @override
  State<ProfileAppBar> createState() => _ProfileAppBarState();
}

class _ProfileAppBarState extends State<ProfileAppBar> {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser;
  late Stream<DocumentSnapshot<Map<String, dynamic>>> userStream;
  final isIos = Platform.isIOS;

  @override
  void initState() {
    super.initState();
    if (user != null) {
      userStream = FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return Container(
      height: 68.h,
      width: double.maxFinite,
      margin: EdgeInsets.only(top: topPadding.h + 6.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.borderColor,
          ),
        ),
      ),
      child: Row(
        children: [
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: userStream,
              builder: (context, snapshot) {
                final data = snapshot.data?.data();
                if (snapshot.hasError) {
                  return Text(
                    'Profile Loading Error!',
                    style: appTextStyle(
                      weight: FontWeight.w700,
                    ),
                  );
                }
                return Row(
                  children: [
                    Container(
                      height: 38.h,
                      width: 38.h,
                      decoration: BoxDecoration(
                        color: AppColors.borderColor,
                        borderRadius: BorderRadius.circular(100.r),
                        image: data != null && data['image'] != ''
                            ? DecorationImage(
                                fit: BoxFit.cover,
                                image: NetworkImage(
                                  data['image'],
                                ),
                              )
                            : null,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      data != null && data['name'] != ''
                          ? data['name']
                          : 'App User',
                      style: appTextStyle(
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              }),

          const Spacer(),
          // Stack(
          //   alignment: AlignmentDirectional.topEnd,
          //   children: [
          //     SvgPicture.asset(
          //       Assets.bellIcon,
          //     ),
          //     Padding(
          //       padding: EdgeInsets.only(right: 3.w),
          //       child: CircleAvatar(
          //         backgroundColor: AppColors.primary,
          //         radius: 4.r,
          //       ),
          //     ),
          //   ],
          // ),
          // SizedBox(width: 12.w),
          GestureDetector(
            onTap: () {
              Get.to(() => const SettingsScreen());
            },
            child: SvgPicture.asset(
              Assets.settingIcon,
            ),
          ),
        ],
      ),
    );
  }
}

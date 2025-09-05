import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/confirmation_popup.dart';
import 'package:motherly/core/widgets/join_circle_popup.dart';
import 'package:motherly/core/widgets/referral_popup.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';

class InnerCircleWidget extends StatefulWidget {
  const InnerCircleWidget({
    super.key,
  });

  @override
  State<InnerCircleWidget> createState() => _InnerCircleWidgetState();
}

class _InnerCircleWidgetState extends State<InnerCircleWidget> {
  final HomeController homeC = Get.find();
  final ChatController chatC = Get.find();
  final SubscriptionService subC = Get.find();
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser;
  late Stream<QuerySnapshot<Map<String, dynamic>>> userStream;

  @override
  void initState() {
    super.initState();
    if (user != null) {
      userStream = FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('circle')
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INNER CIRCLE',
                style: appTextStyle(
                  size: 18,
                  weight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () {
                  showDialog(
                    barrierDismissible: false,
                    context: context,
                    builder: (context) {
                      return const JoinCirclePopup();
                    },
                  );
                },
                child: Container(
                  height: 35.h,
                  width: 35.h,
                  decoration: BoxDecoration(
                    color: AppColors.circleInviteButton,
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.modulesContainer,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            height: 124.h,
            width: double.maxFinite,
            padding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 13.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.homeTopContainer,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: userStream,
                builder: (context, snapshot) {
                  final data = snapshot.data;

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading inner circle!',
                        style: appTextStyle(
                          weight: FontWeight.w500,
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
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
                  }
                  return GridView.builder(
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.1,
                      mainAxisExtent: 31.h,
                      crossAxisSpacing: 26.w,
                    ),
                    itemBuilder: (_, index) {
                      final friends = data?.docs ?? [];
                      return index < friends.length
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      homeC.onCircleFriendTap(
                                          homeC.user['id'],
                                          friends[index]['id'],
                                          homeC.user['name'],
                                          friends[index]['name'],
                                          homeC.user['image'],
                                          friends[index]['image']);
                                    },
                                    child: Text(
                                      '${index + 1}. ${friends[index]['name']}',
                                      style: appTextStyle(
                                        color: AppColors.primary,
                                      ),
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      barrierDismissible: false,
                                      context: context,
                                      builder: (context) {
                                        return ConfirmationPopup(
                                          title: 'Confirm Delete',
                                          description:
                                              'You are about to remove this user from your inner circle?',
                                          onConfirm: () {
                                            homeC.deleteFromCircle(
                                              friends[index].id,
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                                  child: Container(
                                    height: 22.h,
                                    width: 22.h,
                                    padding: EdgeInsets.all(5.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.lightRed,
                                      borderRadius: BorderRadius.circular(50.r),
                                    ),
                                    child: SvgPicture.asset(
                                      Assets.deleteIcon,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (subC.isPro.value) {
                                      showDialog(
                                        barrierDismissible: false,
                                        context: context,
                                        builder: (context) {
                                          return const ReferralPopup();
                                        },
                                      );
                                    } else {
                                      subC.showPaywall();
                                    }
                                  },
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    margin: EdgeInsets.only(top: 6.h),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 0.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.circleInviteButton,
                                      borderRadius:
                                          BorderRadius.circular(100.r),
                                    ),
                                    child: Text(
                                      '${index + 1}. Invite',
                                      style: appTextStyle(
                                        color: AppColors.modulesContainer,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                    },
                  );
                }),
          ),
        ],
      ),
    );
  }
}

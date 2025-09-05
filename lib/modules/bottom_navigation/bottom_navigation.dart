import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/free_trial_popup.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:motherly/modules/community/view/community.dart';
import 'package:motherly/modules/community/view/community_popup.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/home/controller/todos_controller.dart';
import 'package:motherly/modules/home/view/create_todo.dart';
import 'package:motherly/modules/home/view/home.dart';
import 'package:motherly/modules/messages/view/messages.dart';
import 'package:motherly/modules/my_way/view/my_way.dart';
import 'package:motherly/modules/settings/view/profile_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavigation extends StatefulWidget {
  const BottomNavigation({super.key, this.enableCommunity = true});
  final bool? enableCommunity;

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  final HomeController homeC = Get.put(HomeController());
  final TodosController todoC = Get.find();
  final SubscriptionService subC = Get.find();

  int activeIndex = 0;
  bool showCommunityPopup = true;
  final isIos = Platform.isIOS;
  List<Widget> pages = [
    const Home(),
    MyWay(),
    const Messages(),
    Community(),
  ];

  Future<dynamic> getCurrentUserData() async {
    final id = FirebaseAuth.instance.currentUser!.uid;
    final collection = FirebaseFirestore.instance.collection('users');
    final userData = await collection.doc(id).get();
    if (widget.enableCommunity == false) {
      pages.removeAt(3);
      pages.add(const ProfileSettings(showBackIcon: false));
    }
    return userData.data()!;
  }

  DateTime formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return dateTime;
  }

  void checkTrialPeriod(BuildContext context) async {
    final SubscriptionService subC = Get.find();
    final user = await getCurrentUserData();
    final createdAt = formatTimestamp(user['created_at']);
    final trial = getDateDifference(createdAt, DateTime.now()).inDays;
    print('Trial Left: $trial');
    if (trial < 14) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final show = prefs.getBool(AppConst.SHOW_TRIAL_POPUP) ?? true;
      if (subC.isPro.value == false) {
        subC.isPro.value = true;
        if (show) {
          showDialog(
            barrierDismissible: false,
            context: context,
            builder: (context) {
              return FreeTrialPopup(
                communityEnabled: widget.enableCommunity,
              );
            },
          );
          prefs.setBool(AppConst.SHOW_TRIAL_POPUP, false);
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    checkTrialPeriod(context);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        alignment: AlignmentDirectional.bottomCenter,
        children: [
          pages[activeIndex],

          // Bottom Navigation Bar...
          SizedBox(
            height: 116.h,
            child: Stack(
              alignment: AlignmentDirectional.center,
              children: [
                Container(
                  margin: EdgeInsets.only(top: 50.h),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.035),
                        blurRadius: 25,
                        spreadRadius: 15,
                        offset: const Offset(0, -10),
                      ),
                    ],
                  ),
                ),
                CustomPaint(
                  size: Size(screenWidth, 116.h),
                  painter: BottomBarShapePainter(screenWidth),
                ),
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                        context: context,
                        isDismissible: todoC.creatingTodo.value == false,
                        isScrollControlled: true,
                        builder: (context) {
                          return const CreateTodo();
                        });
                  },
                  child: Container(
                    height: 56.w,
                    width: 56.w,
                    padding: EdgeInsets.all(20.w),
                    margin: EdgeInsets.only(
                      bottom:
                          isIos ? screenHeight * 0.015 : screenHeight * 0.017,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: SvgPicture.asset(
                      Assets.addIcon,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: isIos ? 30.h : 40.h,
                    left: 26.w,
                    right: 10.w,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: 56.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              BottomNavigationItem(
                                label: 'Home',
                                inActiveIcon: Assets.homeInactive,
                                activeIcon: Assets.homeActive,
                                isActive: activeIndex == 0,
                                onSelect: () {
                                  setState(() {
                                    activeIndex = 0;
                                  });
                                },
                              ),
                              BottomNavigationItem(
                                label: 'My Way',
                                inActiveIcon: Assets.heartInactive,
                                activeIcon: Assets.heartActive,
                                isActive: activeIndex == 1,
                                onSelect: () {
                                  setState(() {
                                    activeIndex = 1;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: 38.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              BottomNavigationItem(
                                label: 'Message',
                                inActiveIcon: Assets.messageInactive,
                                activeIcon: Assets.messageInactive,
                                isActive: activeIndex == 2,
                                onSelect: () {
                                  setState(() {
                                    activeIndex = 2;
                                  });
                                },
                              ),
                              widget.enableCommunity == true
                                  ? BottomNavigationItem(
                                      label: 'Community',
                                      inActiveIcon: Assets.peopleInactive,
                                      activeIcon: Assets.peopleInactive,
                                      isActive: activeIndex == 3,
                                      onSelect: () async {
                                        setState(() {
                                          activeIndex = 3;
                                        });
                                        final CommunityController comC =
                                            Get.find();
                                        if (comC.showCommunityPopup.value) {
                                          showDialog(
                                            barrierDismissible: false,
                                            context: context,
                                            builder: (context) {
                                              return const CommunityPopup();
                                            },
                                          );
                                        }
                                      },
                                    )
                                  : Padding(
                                      padding: EdgeInsets.only(right: 10.w),
                                      child: BottomNavigationItem(
                                        label: 'Profile',
                                        inActiveIcon: Assets.userIcon,
                                        activeIcon: Assets.userIcon,
                                        iconSize: 16.sp,
                                        isActive: activeIndex == 3,
                                        onSelect: () {
                                          setState(() {
                                            activeIndex = 3;
                                          });
                                        },
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------- Bottom Bar Item --------------------------------

class BottomNavigationItem extends StatelessWidget {
  const BottomNavigationItem({
    super.key,
    required this.label,
    required this.inActiveIcon,
    required this.activeIcon,
    required this.isActive,
    required this.onSelect,
    this.iconSize,
  });

  final String label;
  final String inActiveIcon;
  final String activeIcon;
  final bool isActive;

  final Function() onSelect;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: Container(
        color: AppColors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              isActive ? activeIcon : inActiveIcon,
              color: isActive ? AppColors.primary : null,
              width: iconSize,
            ),
            Text(
              label,
              style: appTextStyle(
                color: isActive ? AppColors.primary : AppColors.bodyColor,
                size: 12,
                spacing: -0.24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- Bottom Bar Custom Shape --------------------------------

class BottomBarShapePainter extends CustomPainter {
  final double screenWidth;

  BottomBarShapePainter(this.screenWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path path = Path()
      ..moveTo(screenWidth, 136.h)
      ..lineTo(screenWidth, 38.h)
      ..lineTo(screenWidth * 0.6311, 38.h)
      ..cubicTo(screenWidth * 0.608, 38.h, screenWidth * 0.5893, 45.0142.h,
          screenWidth * 0.5873, 53.6667.h)
      ..cubicTo(screenWidth * 0.5853, 70.9716.h, screenWidth * 0.5448, 85.h,
          screenWidth * 0.5058, 85.h)
      ..lineTo(screenWidth * 0.4975, 85.h)
      ..cubicTo(screenWidth * 0.4505, 85.h, screenWidth * 0.4141, 70.9716.h,
          screenWidth * 0.4141, 53.6667.h)
      ..cubicTo(screenWidth * 0.4141, 45.0142.h, screenWidth * 0.3954, 38.h,
          screenWidth * 0.3715, 38.h)
      ..lineTo(0, 38.h)
      ..lineTo(0, 136.h)
      ..close();

    // Draw the path
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

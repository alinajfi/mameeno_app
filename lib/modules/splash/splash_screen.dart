import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/auth/controller/profile_controller.dart';
import 'package:motherly/modules/auth/view/login.dart';
import 'package:motherly/modules/bottom_navigation/bottom_navigation.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:motherly/modules/home/controller/todos_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';
import 'package:motherly/modules/onboarding/onboarding_screen.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Future<bool> checkCommunityEnabled() async {
    final firebase = FirebaseFirestore.instance;
    final snapshot = await firebase.collection('config').get();
    final data = snapshot.docs.first.data();
    return data['enable_community'];
  }

  void navigation() async {
    Get.put(AuthController(), permanent: true);
    Get.put(ProfileController(), permanent: true);
    Get.put(SubscriptionService(), permanent: true);
    Get.put(TodosController());
    Get.put(ChatController());
    Get.put(SettingsController());
    final notificationC = Get.put(NotificationController(), permanent: true);
    final communityC = Get.put(CommunityController(), permanent: true);
    await notificationC.getFcmToken();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await Future.delayed(const Duration(seconds: 3));
    final isNewUser = prefs.getBool(AppConst.NEW_USER) ?? true;
    final enableCommunity = await checkCommunityEnabled();

    communityC.showCommunityPopup.value =
        prefs.getBool(AppConst.SHOW_COMMUNITY_POPUP) ?? true;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Get.off(() => BottomNavigation(enableCommunity: enableCommunity));
    } else if (isNewUser) {
      Get.off(() => const OnBoardingScreen());
    } else {
      Get.off(() => Login());
    }
  }

  @override
  void initState() {
    super.initState();
    navigation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Container(
        height: double.maxFinite,
        width: double.maxFinite,
        padding: EdgeInsets.symmetric(horizontal: 64.w),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              Assets.shapesBg,
            ),
            fit: BoxFit.fitWidth,
          ),
        ),
        child: Image.asset(Assets.logo),
      ),
    );
  }
}

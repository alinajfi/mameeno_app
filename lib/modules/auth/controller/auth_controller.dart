import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/core/utils/app_consts.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/auth/view/login.dart';
import 'package:motherly/modules/auth/view/new_password.dart';
import 'package:motherly/modules/auth/view/signup_success.dart';
import 'package:motherly/modules/auth/view/verify_otp.dart';
import 'package:motherly/modules/bottom_navigation/bottom_navigation.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final String _mailerSendApiKey = AppConst.MAILER_SEND_TOKEN;
  Rxn<User?> currentUser = Rxn<User?>();
  Rxn<CustomerInfo?> subscriptionInfo = Rxn<CustomerInfo?>();
  RxBool sendingSignupOtp = false.obs;
  RxBool signingUp = false.obs;
  RxBool loggingIn = false.obs;
  RxBool sendingForgotEmail = false.obs;
  RxBool sentForgotEmail = false.obs;
  RxBool deletingAccount = false.obs;
  RxString sentOtp = ''.obs;
  RxString signupError = ''.obs;

  // Email/Password Signup with OTP verification
  Future<bool> signUp(String email, String password) async {
    try {
      signupError.value = '';
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      currentUser.value = userCredential.user;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString(AppConst.USER_ID, currentUser.value!.uid);
      // Login user to revenue cat
      final info = await Purchases.logIn(currentUser.value!.uid);
      if (info.created) {
        subscriptionInfo.value = info.customerInfo;
      }
      return true;
    } on FirebaseAuthException catch (e) {
      signupError.value =
          e.message ?? 'Something went wrong, please try again.';
      return false;
    }
  }

  // Verify OTP and complete signup
  Future<void> verifyOTP(
    String otp,
    bool fromSignup,
    String email,
    String password,
  ) async {
    if (sentOtp.value == otp) {
      if (fromSignup == true) {
        signingUp.value = true;
        final accountCreated = await signUp(email, password);
        signingUp.value = false;
        if (accountCreated) {
          Get.offAll(() => const SignupSuccess());
        }
      } else {
        Get.back();
        Get.off(() => NewPassword());
      }
    } else {
      showSnackBar(
        'Invalid OTP!',
        'Please enter the otp received on your email',
        isError: true,
      );
    }
  }

  Future<void> sendSignupOTP(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      showSnackBar(
        'Warning!',
        'Email and password is required.',
        isError: true,
      );
      return;
    }
    if (!GetUtils.isEmail(email)) {
      showSnackBar(
        'Email Warning!',
        'Please enter a valid email address.',
        isError: true,
      );
      return;
    }
    if (password.isNotEmpty && password.length < 6) {
      showSnackBar(
        'Password Warning!',
        'Password should have at least 6 characters.',
        isError: true,
      );
      return;
    }
    sendingSignupOtp.value = true;
    final sent = await sendOTP(email);
    sendingSignupOtp.value = false;
    if (sent) {
      Get.to(
        VerifyOtp(
          fromSignup: true,
          email: email,
          password: password,
        ),
      );
    }
  }

  Future<bool> sendOTP(String email) async {
    try {
      final random = Random().nextInt(9000) + 1000;
      sentOtp.value = random.toString();
      final response = await http.post(
        Uri.parse("https://api.mailersend.com/v1/email"),
        headers: {
          "Content-Type": "application/json",
          "X-Requested-With": "XMLHttpRequest",
          "Authorization": "Bearer $_mailerSendApiKey",
        },
        body: jsonEncode({
          "to": [
            {
              'email': email,
            },
          ],
          "template_id": AppConst.OTP_TEMPLATE_ID,
          "variables": [
            {
              "email": email,
              "substitutions": [
                {
                  "var": "variable",
                  "value": sentOtp.value,
                }
              ]
            }
          ],
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 202) {
        print('OTP email sent...');
        print(response.body);
        return true;
      } else {
        print(email);
        print(response.body);

        throw Exception("Failed to send OTP verification email");
      }
    } catch (e) {
      showSnackBar(
        'OTP Error!',
        'Something went wrong, please try again in a while.',
        isError: true,
      );
      print('Error sending otp: $e');
      return false;
    }
  }

  // Email/Password Login (unchanged)
  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      showSnackBar(
        'Warning!',
        'Email and password is required.',
        isError: true,
      );
      return;
    }
    try {
      loggingIn.value = true;
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      currentUser.value = credential.user;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user?.uid)
          .update({
        'fcm': await NotificationController().getFcmToken(),
      });
      // Login user to revenue cat
      final info = await Purchases.logIn(currentUser.value!.uid);
      if (info.created) {
        subscriptionInfo.value = info.customerInfo;
      }
      final enableCommunity = await checkCommunityEnabled();
      Get.offAll(() => BottomNavigation(enableCommunity: enableCommunity));
      loggingIn.value = false;
    } on FirebaseAuthException catch (e) {
      showSnackBar(
        'Login Error!',
        e.message ?? 'Something went wrong, please try again in a while.',
        duration: 5,
        isError: true,
      );
      loggingIn.value = false;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (email.isEmpty) {
      showSnackBar(
        'Warning!',
        'Email address is required.',
        isError: true,
      );
      return;
    }
    try {
      sendingForgotEmail.value = true;
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      sendingForgotEmail.value = false;
      sentForgotEmail.value = true;
      showSnackBar(
        'Email Sent!',
        'Check your email address and follow the instructions.',
      );
    } on FirebaseAuthException {
      showSnackBar(
        'Error!',
        'Error sending email, please try again.',
        isError: true,
      );
      sendingForgotEmail.value = false;
    }
  }

  Future<void> deleteAccount() async {
    try {
      if (_firebaseAuth.currentUser != null) {
        deletingAccount.value = true;
        final uid = _firebaseAuth.currentUser!.uid;
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();
        await _firebaseAuth.currentUser!.delete();
        await Purchases.logOut();
        currentUser.value = null;
        Get.offAll(() => Login());
      }
    } catch (e) {
      print(e);
    } finally {
      deletingAccount.value = false;
    }
  }

  Future<void> logout() async {
    final ChatController chatC = Get.find();
    await chatC.updateOnlineStatus(false);
    await _firebaseAuth.signOut();
    await Purchases.logOut();
    currentUser.value = null;
    Get.offAll(() => Login());
  }

  Future<bool> checkCommunityEnabled() async {
    final firebase = FirebaseFirestore.instance;
    final snapshot = await firebase.collection('config').get();
    final data = snapshot.docs.first.data();
    return data['enable_community'];
  }

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _firebaseAuth.currentUser;
    print('Current User: ${currentUser.value?.email}');
  }
}

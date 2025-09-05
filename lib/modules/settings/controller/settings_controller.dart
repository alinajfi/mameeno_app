import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/auth/controller/profile_controller.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';

class SettingsController extends GetxController {
  RxBool updating = false.obs;
  RxBool showLogout = false.obs;
  RxString emailVerifying = ''.obs;

  Stream<QuerySnapshot<Map<String, dynamic>>> getUserDetails() {
    final HomeController homeC = Get.find();
    String id = homeC.user['id'];
    final collection = FirebaseFirestore.instance.collection('users');
    final data = collection.where('id', isEqualTo: id).snapshots();
    return data;
  }

  Future<void> updateNotificationPref(String key, bool value) async {
    final HomeController homeC = Get.find();
    final NotificationController notificationC = Get.find();
    String id = homeC.user['id'];
    final collection = FirebaseFirestore.instance.collection('users');
    if (key == 'notifications_enabled') {
      notificationC.setNotificationPref(value);
      await collection.doc(id).update({
        'notifications_enabled': value,
        'notify_on_message': value,
        'notify_on_post': value,
        'notify_on_engagement': value,
        'notify_on_task': value,
      });
    } else {
      await collection.doc(id).update({
        key: value,
      });
    }
  }

  Future<void> updateEmail(String email) async {
    showLogout.value = false;
    updating.value = true;
    try {
      await FirebaseAuth.instance.currentUser
          ?.verifyBeforeUpdateEmail(email)
          .then((value) {
        updating.value = false;
        AuthController authC = Get.find();
        authC.logout();
        showSnackBar(
          'Verification Email Sent!',
          'Your email will be updated once you verify this email address.',
        );
      });
    } on FirebaseException catch (e) {
      updating.value = false;
      showLogout.value = true;
      showSnackBar(
        'Error Updating Email!',
        e.message ?? 'Please login again to continue.',
        isError: true,
      );
    }
  }

  Future<void> updatePersonalData(
    String type,
    String value, {
    String? country,
    String? state,
    String? city,
    DateTime? dueDate,
  }) async {
    final HomeController homeC = Get.find();
    String id = homeC.user['id'];
    final collection = FirebaseFirestore.instance.collection('users');
    Map<String, dynamic> data = {};
    switch (type) {
      case 'name':
        data = {'name': value};
        break;
      case 'phone':
        data = {'phone': value};
        break;
      case 'image':
        data = {'image': value};
        break;
      case 'babySex':
        data = {'baby_sex': value};
        break;
      case 'dueDate':
        data = {'due_date': dueDate};
        break;
      case 'address':
        data = {
          'country': country,
          'state': state,
          'city': city,
        };
        break;
    }
    updating.value = true;
    try {
      print(data);
      await collection.doc(id).update(data).then((value) {
        Get.back();
        updating.value = false;
      });
    } on FirebaseException catch (e) {
      updating.value = false;
      showSnackBar(
        'Error!',
        e.message ?? 'Please try again...',
        isError: true,
      );
    }
  }

  Future<bool> updateImage(File image) async {
    final ProfileController profileC = Get.find();
    updating.value = true;
    final imageUrl = await profileC.uploadImage(image);
    if (imageUrl.isNotEmpty) {
      await updatePersonalData('image', imageUrl);
      return true;
    } else {
      showSnackBar(
        'Error Updating Image!',
        'Please try again or choose another image.',
        isError: true,
      );
      return false;
    }
  }

  Future<void> updatePassword(String newPass, String confirmPass) async {
    if (newPass.isEmpty || confirmPass.isEmpty) {
      showSnackBar(
        'Warning!',
        'Both fields are required to update password.',
        isError: true,
      );
      return;
    }
    if (newPass != confirmPass) {
      showSnackBar(
        'Passwords do not match!',
        'Make sure you enter same password in both fields.',
        isError: true,
      );
      return;
    }
    updating.value = true;
    showLogout.value = false;
    try {
      await FirebaseAuth.instance.currentUser!
          .updatePassword(newPass)
          .then((value) async {
        AuthController authC = Get.find();
        await authC.logout();
        updating.value = false;
        showSnackBar(
          'Password Updated!',
          'Kindly use your new password to login.',
        );
      });
    } on FirebaseException catch (e) {
      updating.value = false;
      showLogout.value = true;
      showSnackBar(
        'Error Updating Password!',
        e.message ?? 'Please login again to continue.',
        isError: true,
      );
    }
  }

  String formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    DateFormat dateFormat = DateFormat('MMMM d, yyyy');
    return dateFormat.format(dateTime);
  }
}

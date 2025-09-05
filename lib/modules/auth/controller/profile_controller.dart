import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/bottom_navigation/bottom_navigation.dart';

class ProfileController extends GetxController {
  final _rnd = Random();
  RxBool creatingProfile = false.obs;
  RxBool skipping = false.obs;
  RxString name = ''.obs;
  Rx<File> image = File('').obs;
  RxString countryCode = ''.obs;
  RxString phone = ''.obs;
  RxString country = ''.obs;
  RxString state = ''.obs;
  RxString city = ''.obs;
  RxString babySex = ''.obs;
  Rx<DateTime> dueDate = DateTime.now().obs;

  static const _chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  String getRandomString(int length) => String.fromCharCodes(
        Iterable.generate(
          length,
          (_) => _chars.codeUnitAt(
            _rnd.nextInt(_chars.length),
          ),
        ),
      );

  Future<String> generateUniqueReferralCode() async {
    String referralCode;
    bool isUnique = false;
    do {
      referralCode = getRandomString(6); // Adjust length as needed
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('referral_code', isEqualTo: referralCode)
          .get();

      isUnique = querySnapshot.size == 0;
    } while (!isUnique);

    return referralCode;
  }

  Future<String> uploadImage(File imageFile) async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child(
            'images/${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
      final uploadTask = storageRef.putFile(imageFile);
      final snapshot = await uploadTask.whenComplete(() => null);
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return '';
    }
  }

  Future<void> createProfile(
    String id,
    String name,
    File image,
    String email,
    String phone,
    String country,
    String state,
    String city,
    String? babySex,
    DateTime? dueDate,
  ) async {
    try {
      creatingProfile.value = true;
      final fcmToken = await FirebaseMessaging.instance.getToken();
      final userCollection = FirebaseFirestore.instance.collection('users');
      final userDocument = userCollection.doc(id);

      String imageUrl = '';
      if (image.path.isNotEmpty) {
        imageUrl = await uploadImage(image);
      }

      final referralCode = await generateUniqueReferralCode();

      await userDocument.set({
        'id': id,
        'name': name,
        'email': email,
        'image': imageUrl,
        'phone': phone,
        'country': country,
        'state': state,
        'city': city,
        'baby_sex': babySex,
        'due_date': dueDate,
        'fcm': fcmToken,
        'referral_code': referralCode,
        'is_online': true,
        'notifications_enabled': false,
        'notify_on_message': false,
        'notify_on_post': false,
        'notify_on_task': false,
        'notify_on_engagement': false,
        'created_at': DateTime.now(),
      });
      Get.offAll(() => const BottomNavigation(enableCommunity: true));
      creatingProfile.value = false;
    } on FirebaseException {
      showSnackBar(
        'Profile Creation Error!',
        'Please skip for now to continue using the app.',
        isError: true,
      );
      creatingProfile.value = false;
    }
  }
}

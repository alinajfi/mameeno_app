import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';
import 'package:motherly/modules/messages/view/chat_screen.dart';

class HomeController extends GetxController {
  RxBool joiningCircle = false.obs;
  RxInt moduleTopicDetailListView = 0.obs;
  RxString selectedModule = 'pregnancy'.obs;
  RxMap<String, dynamic> user = <String, dynamic>{}.obs;

  void getCurrentUserData() async {
    final id = FirebaseAuth.instance.currentUser!.uid;
    final collection = FirebaseFirestore.instance.collection('users');
    final userData = await collection.doc(id).get();
    user.value = userData.data()!;
  }

  void joinCircle(String code) async {
    try {
      final auth = FirebaseAuth.instance;
      final id = auth.currentUser?.uid;
      final firestore = FirebaseFirestore.instance;
      final collection = firestore.collection('users');

      if (code.isEmpty) {
        showSnackBar(
          'No Referral Code!',
          'Enter a referral code to continue.',
          isError: true,
        );
        return;
      }

      joiningCircle.value = true;
      final existingUser = await collection
          .doc(id)
          .collection('circle')
          .where('referral_code', isEqualTo: code)
          .get();

      // Check if user already in circle
      if (existingUser.docs.isNotEmpty) {
        final user = existingUser.docs[0].data();

        showSnackBar(
          'User Already Added!',
          '${user['name']} is already in your circle.',
        );
        joiningCircle.value = false;
        return;
      }

      // Check if the referral code is valid or It's not you
      final user =
          await collection.where('referral_code', isEqualTo: code).get();

      if (user.docs.isEmpty) {
        showSnackBar(
          'Invalid Code!',
          'There is no user with this referral code.',
          isError: true,
        );
        joiningCircle.value = false;
        return;
      }

      if (user.docs[0]['id'] == id) {
        showSnackBar(
          'It\'s your code!',
          'You are the creator of this circle.',
        );
        joiningCircle.value = false;
        return;
      }

      final userData = user.docs[0];
      //Add other user to your circle
      await collection.doc(id).collection('circle').add(
        {
          'id': userData['id'],
          'name': userData['name'],
          'image': userData['image'],
          'referral_code': userData['referral_code'],
          'fcm': userData['fcm'],
        },
      ).then((value) async {
        Get.back();
        showSnackBar(
          'Added to Circle!',
          '${userData['name']} successfully added to your circle.',
        );
        if (userData['notifications_enabled'] ?? false) {
          NotificationController notificationC = Get.find();
          await notificationC.sendNotification(
            userData['fcm'],
            '${user.docs[0]['name']} has been added you',
            'You can now message and view My Way of each other.',
            'inner_circle',
            '',
          );
        }
      });

      // Add current user to other user's circle
      final existingCurrentUser = await collection
          .doc(userData['id'])
          .collection('circle')
          .where('id', isEqualTo: id)
          .get();
      if (existingCurrentUser.docs.isEmpty) {
        final currentUserData = await collection.doc(id).get();
        await collection.doc(userData['id']).collection('circle').add(
          {
            'id': currentUserData['id'],
            'name': currentUserData['name'],
            'image': currentUserData['image'],
            'referral_code': currentUserData['referral_code'],
            'fcm': currentUserData['fcm'],
          },
        );
      }
      joiningCircle.value = false;
    } on FirebaseException catch (e) {
      joiningCircle.value = false;
      showSnackBar(
        'Something went wrong!',
        e.message ?? 'Please try again in a while.',
      );
    }
  }

  void deleteFromCircle(String docId) async {
    try {
      final auth = FirebaseAuth.instance;
      final id = auth.currentUser?.uid;
      final collection = FirebaseFirestore.instance.collection('users');
      await collection
          .doc(id)
          .collection('circle')
          .doc(docId)
          .delete()
          .then((value) {
        Get.back();
      });
    } on FirebaseException catch (e) {
      showSnackBar(
        'Error Deleting User!',
        e.message ?? 'Please try again in a while.',
      );
    }
  }

  // ---------------------------------------------------------------------------

  void onCircleFriendTap(
    String user1Id,
    String user2Id,
    String user1Name,
    String user2Name,
    String user1Image,
    String user2Image,
  ) async {
    final ChatController chatC = Get.find();
    String? chatId;
    final roomId = await chatC.findChatRoom(user1Id, user2Id);
    if (roomId != null) {
      chatId = roomId;
    } else {
      final roomId = await chatC.createChatRoom(
        user1Id,
        user2Id,
        user1Name,
        user2Name,
        user1Image,
        user2Image,
      );
      chatId = roomId;
    }

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(user2Id).get();

    if (chatId != null) {
      Get.to(
        () => ChatScreen(
          chatroomId: chatId!,
          name: user2Name,
          image: user2Image,
          user1Id: user1Id,
          user2Id: user2Id,
          isActive: doc['is_online'] ?? false,
        ),
      );
    }
  }

  @override
  void onInit() {
    super.onInit();
    getCurrentUserData();
  }
}

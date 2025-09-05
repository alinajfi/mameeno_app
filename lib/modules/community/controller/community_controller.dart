import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/auth/controller/profile_controller.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';

class CommunityController extends GetxController {
  RxBool showCommunityPopup = false.obs;
  RxBool creatingPost = false.obs;
  RxBool addCommentLoading = false.obs;
  RxString filterBy = 'Latest'.obs;

  Future<void> createPost(
    String title,
    String desc,
    List<String> tagsList,
    File? image,
  ) async {
    final ProfileController profileC = Get.find();
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    final name = homeC.user['name'];

    if (title.isEmpty || desc.isEmpty || tagsList.isEmpty) {
      showSnackBar(
        'Warning!',
        'All fields are required to create a post.',
        isError: true,
      );
      return;
    }

    try {
      creatingPost.value = true;
      List<String> editedTags = [];
      for (var tag in tagsList) {
        final formattedTag =
            tag[0] == ' ' ? tag.replaceFirst(' ', '').trim() : tag.trim();
        editedTags.add(formattedTag);
      }

      String imageUrl = '';
      if (image != null) {
        imageUrl = await profileC.uploadImage(image);
      }

      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final collection = firestore.collection('posts');
      await collection.add(
        {
          'userID': id,
          'author': name,
          'image': imageUrl,
          'title': title,
          'description': desc,
          'tags': editedTags,
          'createdAt': DateTime.now(),
          'status': 'In Review',
        },
      ).then((value) async {
        creatingPost.value = false;
        Get.back();
        NotificationController notificationC = Get.find();
        await notificationC.sendNotification(
          'token',
          'New Post From ${homeC.user['name']}',
          title,
          'post',
          value.id,
          topic: 'motherly_users',
        );

        // showSnackBar(
        //   'Post Uploaded!',
        //   'You post has been successfully uploaded.',
        // );
      });
    } catch (e) {
      creatingPost.value = false;
    }
  }

  Future<void> updatePost({
    required String postId,
    required String title,
    required String desc,
    required String imageUrl,
    File? image,
  }) async {
    final ProfileController profileC = Get.find();

    if (title.isEmpty || desc.isEmpty) {
      showSnackBar(
        'Warning!',
        'Title and description is required.',
        isError: true,
      );
      return;
    }

    try {
      creatingPost.value = true;
      if (image != null) {
        imageUrl = await profileC.uploadImage(image);
      }

      final collection = FirebaseFirestore.instance.collection('posts');
      await collection.doc(postId).update({
        'title': title,
        'description': desc,
        'image': imageUrl,
        'status': 'In Review',
      }).then((value) async {
        creatingPost.value = false;
        Get.back();
        Get.back();
      });
    } catch (e) {
      print(e);
      creatingPost.value = false;
    }
  }

  Future<void> deletePost({required String postId}) async {
    final collection = FirebaseFirestore.instance.collection('posts');
    await collection.doc(postId).delete();
    Get.back();
    Get.back();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getPosts() {
    final HomeController homeC = Get.find();
    String id = homeC.user['id'];
    final collection = FirebaseFirestore.instance.collection('posts');
    Stream<QuerySnapshot<Map<String, dynamic>>> posts =
        collection.orderBy('createdAt', descending: true).snapshots();
    if (filterBy.value == 'My Posts') {
      posts = collection.where('userID', isEqualTo: id).snapshots();
    }
    if (filterBy.value == 'Latest') {
      posts = collection.where('status', isEqualTo: 'Approved').snapshots();
    }
    return posts;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getUserPosts(String id) {
    final collection = FirebaseFirestore.instance.collection('posts');
    Stream<QuerySnapshot<Map<String, dynamic>>> posts =
        collection.orderBy('createdAt', descending: true).snapshots();

    posts = collection.where('userID', isEqualTo: id).snapshots();

    return posts;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getComments(
      {required String postId}) {
    final HomeController homeC = Get.find();
    String id = homeC.user['id'];
    final collection = FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('comments');

    Stream<QuerySnapshot<Map<String, dynamic>>> comments = collection
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots();

    return comments;
  }

  Stream<bool> getLikes({required String postId}) {
    final HomeController homeC = Get.find();
    String id = homeC.user['id'];

    return FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(id)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  Future<void> likePost({
    required String postId,
    required String title,
    required String userId,
  }) async {
    final HomeController homeC = Get.find();

    try {
      final collection = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('likes')
          .doc(homeC.user['id']);
      await collection.set({
        'userID': homeC.user['id'],
        'name': homeC.user['name'],
        'image': homeC.user['image'],
        'createdAt': DateTime.now(),
      });

      // Send Notification
      if (homeC.user['id'] != userId) {
        final recipient = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
        final data = recipient.data();
        if (data?['notify_on_engagement'] ?? false) {
          NotificationController notificationC = Get.find();
          await notificationC.sendNotification(
            data?['fcm'],
            '${homeC.user['name']} Liked Your Post',
            title,
            'post',
            postId,
          );
        }
      }
    } on Exception catch (e) {
      print(e.toString());
    }
  }

  Future<void> dislikePost({required String postId}) async {
    final HomeController homeC = Get.find();

    try {
      final collection = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('likes')
          .doc(homeC.user['id']);
      await collection.delete();
    } on Exception catch (e) {
      print(e.toString());
    }
  }

  Future<void> addComment(
      {required String postId,
      required String title,
      required String userId,
      required String comment}) async {
    final HomeController homeC = Get.find();

    try {
      final collection = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments');

      addCommentLoading(true);
      await collection.add({
        'userID': homeC.user['id'],
        'name': homeC.user['name'],
        'image': homeC.user['image'],
        'comment': comment.trim(),
        'createdAt': DateTime.now(),
      });
      addCommentLoading(false);
      // Send Notification
      if (userId.isNotEmpty && homeC.user['id'] != userId) {
        final recipient = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
        final data = recipient.data();
        if (data?['notify_on_engagement'] ?? false) {
          NotificationController notificationC = Get.find();
          await notificationC.sendNotification(
            data?['fcm'],
            '${homeC.user['name']} Commented On Your Post',
            comment.trim(),
            'post',
            postId,
          );
        }
      }
    } on Exception catch (e) {
      addCommentLoading(false);

      print(e.toString());
    }
  }

  Future<void> editComment(
    String postId,
    String commentId,
    String comment,
  ) async {
    final collection = FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('comments');
    await collection.doc(commentId).update({'comment': comment});
  }

  Future<void> deleteComment(String postId, String commentId) async {
    final collection = FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('comments');
    await collection.doc(commentId).delete();
  }

  String formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    DateFormat dateFormat = DateFormat('MMMM d, yyyy');
    return dateFormat.format(dateTime);
  }
}

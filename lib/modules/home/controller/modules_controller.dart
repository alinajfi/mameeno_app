import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';

class ModulesController extends GetxController {
  Stream<QuerySnapshot<Map<String, dynamic>>> getModules() {
    final collection = FirebaseFirestore.instance.collection('modules');
    return collection.orderBy('createdAt', descending: false).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTopics(String moduleId) {
    final modules = FirebaseFirestore.instance.collection('modules');
    final topics = modules.doc(moduleId).collection('topics');
    return topics.orderBy('createdAt').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getOptions(
    String moduleId,
    String topicId,
  ) {
    final modules = FirebaseFirestore.instance.collection('modules');
    final topics = modules.doc(moduleId).collection('topics');
    final options = topics.doc(topicId).collection('options');
    return options.orderBy('createdAt').snapshots();
  }

  Future addToMyWay(
    String module,
    String topicTitle,
    String topicImage,
    dynamic option,
  ) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    final firestore = FirebaseFirestore.instance;
    try {
      final collection =
          firestore.collection('users').doc(id).collection('my_way');
      await collection.doc(option.id).set(
        {
          'userId': id,
          'module': module,
          'topicTitle': topicTitle,
          'topicImage': topicImage,
          'optionId': option.id,
          'option': {
            'title': option['title'],
            'description': option['description'],
            'links': option['links'],
          },
        },
      );
    } catch (e) {
      print(e);
    }
  }

  Future addToMyWay2(
    String module,
    String topicTitle,
    String topicImage,
    String optionId,
    dynamic option,
  ) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    final firestore = FirebaseFirestore.instance;
    try {
      final collection =
          firestore.collection('users').doc(id).collection('my_way');
      await collection.doc(optionId).set(
        {
          'userId': id,
          'module': module,
          'topicTitle': topicTitle,
          'topicImage': topicImage,
          'optionId': optionId,
          'option': {
            'title': option['title'],
            'description': option['description'],
            'links': option['links'],
          },
        },
      );
    } catch (e) {
      print(e);
    }
  }

  Future removeFromAdded(
    String optionId,
  ) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    final firestore = FirebaseFirestore.instance;
    try {
      final collection =
          firestore.collection('users').doc(id).collection('my_way');
      await collection.doc(optionId).delete();
    } catch (e) {
      print(e);
    }
  }

  Future<bool> checkAdded(String id) async {
    final HomeController homeC = Get.find();
    final userId = homeC.user['id'];
    final firestore = FirebaseFirestore.instance;
    try {
      final collection =
          firestore.collection('users').doc(userId).collection('my_way');
      final docs = await collection.where('optionId', isEqualTo: id).get();
      print('Size: ${docs.size}');
      if (docs.size > 0) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }
}

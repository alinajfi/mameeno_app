import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class MyWayController extends GetxController {
  RxString myId = ''.obs;
  RxString userId = ''.obs;

  Stream<QuerySnapshot<Map<String, dynamic>>> getOptions() {
    final user = FirebaseFirestore.instance.collection('users');
    final myWay = user.doc(userId.value).collection('my_way');
    return myWay.snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getCircle() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final user = FirebaseFirestore.instance.collection('users');
    final circle = user.doc(userId).collection('circle');
    return circle.snapshots();
  }

  @override
  void onInit() {
    super.onInit();
    userId.value = FirebaseAuth.instance.currentUser?.uid ?? '';
    myId.value = FirebaseAuth.instance.currentUser?.uid ?? '';
  }
}

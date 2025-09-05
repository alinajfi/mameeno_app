import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/home/view/todos.dart';

class TodosController extends GetxController {
  RxString selectedTab = 'open'.obs;
  RxBool creatingTodo = false.obs;

  Future<void> createTodo(
    String title,
    String desc,
    DateTime dueDate, {
    bool? fromTodos,
  }) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(id);
      final todo = userDoc.collection('todo');
      creatingTodo.value = true;
      await todo.add({
        'title': title,
        'description': desc,
        'dueDate': dueDate,
        'status': 'open',
      }).then((value) {
        creatingTodo.value = false;
        selectedTab.value = 'open';
        fromTodos == true ? Get.back() : Get.off(() => Todos());
        creatingTodo.value = false;
      });
    } on FirebaseException catch (e) {
      print('Error creating todo: $e');
      creatingTodo.value = false;
    }
  }

  Future<void> updateTodo(
    String todoId,
    String title,
    String desc,
    DateTime dueDate,
  ) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(id);
      final todo = userDoc.collection('todo').doc(todoId);
      creatingTodo.value = true;
      await todo.update({
        'title': title,
        'description': desc,
        'dueDate': dueDate,
      }).then((value) {
        creatingTodo.value = false;
        Get.back();
      });
    } on FirebaseException catch (e) {
      print('Error updating todo: $e');
      creatingTodo.value = false;
    }
  }

  Future<void> updateStatus(String todoId, String status) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    final userDoc = FirebaseFirestore.instance.collection('users').doc(id);
    final todo = userDoc.collection('todo').doc(todoId);
    await todo.update({'status': status}).then((value) {
      selectedTab.value = status;
    });
  }

  Future<void> deleteTodo(String todoId) async {
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    final userDoc = FirebaseFirestore.instance.collection('users').doc(id);
    final todo = userDoc.collection('todo').doc(todoId);
    await todo.delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTodos() {
    final HomeController homeC = Get.find();
    String id = homeC.user['id'];
    final userDoc = FirebaseFirestore.instance.collection('users').doc(id);
    final collection = userDoc.collection('todo');
    final todos = collection
        .where(
          'status',
          isEqualTo: selectedTab.value,
        )
        .orderBy('dueDate', descending: false)
        .snapshots();
    return todos;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getLastTodo() {
    final user = FirebaseAuth.instance.currentUser;
    String id = user?.uid ?? '';
    final userDoc = FirebaseFirestore.instance.collection('users').doc(id);
    final collection = userDoc.collection('todo');
    final todos = collection
        .where('status', isNotEqualTo: 'completed')
        .orderBy('dueDate', descending: false)
        .limit(3)
        .snapshots();
    return todos;
  }

  String formatTimestamp(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    DateFormat dateFormat = DateFormat('MMMM d, yyyy');
    return dateFormat.format(dateTime);
  }
}

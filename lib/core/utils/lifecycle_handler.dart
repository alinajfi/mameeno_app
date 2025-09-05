import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class LifecycleHandler extends WidgetsBindingObserver {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        _updateUserStatus(true);
        break;
      case AppLifecycleState.inactive:
        _updateUserStatus(false);
        break;
      case AppLifecycleState.paused:
        _updateUserStatus(false);
        break;
      case AppLifecycleState.detached:
        _updateUserStatus(false);
        break;
      case AppLifecycleState.hidden:
      // TODO: Handle this case.
    }
  }

  void _updateUserStatus(bool isOnline) async {
    var user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update(
        {'is_online': isOnline},
      );

      var chatSnapshots = await _firestore
          .collection('chatrooms')
          .where('user1Id', isEqualTo: user.uid)
          .get();

      for (var doc in chatSnapshots.docs) {
        await _firestore.collection('chatrooms').doc(doc.id).update({
          'user1IsOnline': isOnline,
        });
      }

      chatSnapshots = await _firestore
          .collection('chatrooms')
          .where('user2Id', isEqualTo: user.uid)
          .get();

      for (var doc in chatSnapshots.docs) {
        await _firestore.collection('chatrooms').doc(doc.id).update({
          'user2IsOnline': isOnline,
        });
      }
    }
  }
}

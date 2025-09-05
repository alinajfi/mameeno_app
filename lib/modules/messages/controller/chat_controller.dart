import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:motherly/core/services/notification_service/notification_controller.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:rxdart/rxdart.dart' as rxDart;

class ChatController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  var messages = <MessageModel>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    updateOnlineStatus(true);
  }

  Future<void> sendMessage(
    String chatroomId,
    String user1Id,
    String user2Id,
    String text, {
    String? imageUrl,
  }) async {
    if (text.trim().isEmpty && imageUrl == null) {
      return;
    }

    try {
      var user = _auth.currentUser;
      if (user == null) {
        throw Exception("No user logged in");
      }

      var newMessage = MessageModel(
        senderId: user.uid,
        text: text,
        imageUrl: imageUrl,
        timestamp: Timestamp.now(),
        isRead: false,
      );

      var chatroomRef = _firestore.collection('chatrooms').doc(chatroomId);
      await chatroomRef.collection('messages').add(newMessage.toMap());
      var chatRoomDoc = await chatroomRef.get();
      await chatroomRef.update({
        'lastMessage': text.isNotEmpty ? text : 'image',
        'lastMessageTimestamp': Timestamp.now(),
        'user1UnReads': chatRoomDoc['user1Id'] == user.uid
            ? 0
            : chatRoomDoc['user1OnChat']
                ? 0
                : FieldValue.increment(1),
        'user2UnReads': chatRoomDoc['user2Id'] == user.uid
            ? 0
            : chatRoomDoc['user2OnChat']
                ? 0
                : FieldValue.increment(1),
      });

      // Send Notification

      final recipientOnChat = user.uid == user1Id
          ? chatRoomDoc['user2OnChat']
          : chatRoomDoc['user1OnChat'];
      if (recipientOnChat == false) {
        final recipientId = user.uid == user1Id ? user2Id : user1Id;
        final recipient =
            await _firestore.collection('users').doc(recipientId).get();

        final data = recipient.data();
        if (data?['notifications_enabled'] ?? false) {
          NotificationController notificationC = Get.find();
          await notificationC.sendNotification(
            data?['fcm'],
            'New Message',
            'You have received a message from ${data?['name']}',
            'message',
            chatroomId,
          );
        }
      }
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  Stream<List<QueryDocumentSnapshot>> getUserChatRooms() {
    final HomeController homeC = Get.find();
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    String userId = homeC.user['id'];

    Stream<QuerySnapshot> user1Chats = firestore
        .collection('chatrooms')
        .where('user1Id', isEqualTo: userId)
        .snapshots();

    Stream<QuerySnapshot> user2Chats = firestore
        .collection('chatrooms')
        .where('user2Id', isEqualTo: userId)
        .snapshots();

    return rxDart.Rx.combineLatest2(user1Chats, user2Chats,
        (QuerySnapshot a, QuerySnapshot b) {
      return a.docs + b.docs;
    });
  }

  Future<String?> findChatRoom(String user1Id, String user2Id) async {
    var chatSnapshot1 = await _firestore
        .collection('chatrooms')
        .where('user1Id', isEqualTo: user1Id)
        .where('user2Id', isEqualTo: user2Id)
        .get();

    if (chatSnapshot1.docs.isNotEmpty) {
      return chatSnapshot1.docs.first.id;
    }

    var chatSnapshot2 = await _firestore
        .collection('chatrooms')
        .where('user1Id', isEqualTo: user2Id)
        .where('user2Id', isEqualTo: user1Id)
        .get();

    if (chatSnapshot2.docs.isNotEmpty) {
      return chatSnapshot2.docs.first.id;
    }

    return null;
  }

  Future<String?> createChatRoom(
    String user1Id,
    String user2Id,
    String user1Name,
    String user2Name,
    String user1Image,
    String user2Image,
  ) async {
    try {
      var chatroomRef = await _firestore.collection('chatrooms').add({
        'user1Id': user1Id,
        'user2Id': user2Id,
        'user1Name': user1Name,
        'user2Name': user2Name,
        'user1Image': user1Image,
        'user2Image': user2Image,
        'user1IsOnline': false,
        'user2IsOnline': false,
        'lastMessage': 'There is no message yet...',
        'lastMessageTimestamp': null,
        'user1UnReads': 0,
        'user2UnReads': 0,
        'user1OnChat': true,
        'user2OnChat': false,
      });

      return chatroomRef.id;
    } catch (e) {
      print('Error creating chat room: $e');
      return null;
    }
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    var user = _auth.currentUser;
    if (user != null) {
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

  String formatTimestamp(Timestamp? timestamp) {
    if (timestamp != null) {
      DateTime dateTime = timestamp.toDate();
      Duration difference = DateTime.now().difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'Just Now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} h';
      } else {
        return DateFormat('dd-MM-yyyy').format(dateTime);
      }
    } else {
      return '';
    }
  }
}

class MessageModel {
  String? id;
  String? senderId;
  String? text;
  String? imageUrl;
  Timestamp? timestamp;
  bool? isRead;

  MessageModel({
    this.id,
    this.senderId,
    this.text,
    this.imageUrl,
    this.timestamp,
    this.isRead = false,
  });

  factory MessageModel.fromDocumentSnapshot(DocumentSnapshot doc) {
    return MessageModel(
      id: doc.id,
      senderId: doc['senderId'],
      text: doc['text'] ?? '',
      imageUrl: doc['imageUrl'] ?? '',
      timestamp: doc['timestamp'],
      isRead: doc['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'imageUrl': imageUrl,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }
}

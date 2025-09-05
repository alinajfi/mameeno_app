import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:motherly/modules/community/view/post_details.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/messages/view/messages.dart';
import 'package:path_provider/path_provider.dart';

class NotificationService {
  static FirebaseMessaging? _firebaseMessaging;
  static FlutterLocalNotificationsPlugin localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static FirebaseMessaging get firebaseMessaging =>
      NotificationService._firebaseMessaging ?? FirebaseMessaging.instance;

  static Future<void> initNotifications() async {
    NotificationService._firebaseMessaging = FirebaseMessaging.instance;
    await initializeLocalNotifications();
    await onMessage();
  }

  static Future<void> initializeLocalNotifications() async {
    const InitializationSettings initSettings = InitializationSettings(
        android: AndroidInitializationSettings("@mipmap/ic_launcher"),
        iOS: DarwinInitializationSettings());

    /// on did receive notification response = for when app is text_opened via notification while in foreground on android
    await NotificationService.localNotificationsPlugin.initialize(initSettings,
        onDidReceiveNotificationResponse: onTapNotification);

    /// need this for ios foregournd notification
    await NotificationService.firebaseMessaging
        .setForegroundNotificationPresentationOptions(
      alert: true, // Required to display a heads up notification
      badge: true,
      sound: true,
    );
  }

  static NotificationDetails platformChannelSpecifics({String? bigPicture}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        "high_importance_channel",
        "Tapday Users",
        priority: Priority.max,
        importance: Importance.max,
        styleInformation: bigPicture != null
            ? BigPictureStyleInformation(
                FilePathAndroidBitmap(bigPicture),
                hideExpandedLargeIcon: false,
              )
            : null,
      ),
      iOS: DarwinNotificationDetails(
        threadIdentifier: "thread1",
        attachments: bigPicture != null
            ? <DarwinNotificationAttachment>[
                DarwinNotificationAttachment(bigPicture, hideThumbnail: false),
              ]
            : null,
      ),
    );
  }

  /// when app is in the foreground
  static Future<void> onTapNotification(NotificationResponse? response) async {
    if (response?.payload != null) {
      final Map<dynamic, dynamic> data = convertPayload(response!.payload!);
      print('Notification Payload: $data');
      await navigateFromNotification(data);
    }
  }

  static Future<void> navigateFromNotification(
      Map<dynamic, dynamic>? data) async {
    if (data != null && data['type'] != null && data['value'] != null) {
      final type = data['type'];
      final value = data['value'];
      switch (type) {
        case 'message':
          Get.to(() => const Messages());
          break;
        case 'post':
          HomeController homeC = Get.find();
          final id = homeC.user['id'];
          final posts = await FirebaseFirestore.instance
              .collection('posts')
              .where('userID', isEqualTo: id)
              .get();
          final data = posts.docs.firstWhere((post) => post.id == value);
          Get.to(() => PostDetails(details: data));
          break;
      }
    }
  }

  // static handleDynamicDataPages(String value) async {
  //   if (value.contains('Product')) {
  //     final products = await ShopifyStore.instance.getProductsByIds([value]);
  //     if (products != null && products.isNotEmpty) {
  //       router.push(
  //         ProductDetailPage.routePath,
  //         extra: ProductDetailPageArgs(
  //           product: products[0],
  //           images: products[0].images,
  //         ),
  //       );
  //     }
  //     return true;
  //   }
  //   if (value.contains('Collection')) {
  //     final collection = await ShopifyStore.instance.getCollectionById(value);
  //     if (collection != null) {
  //       router.push(
  //         ProductsByCollectionScreen.routePath,
  //         extra: ProductByCollectionArgs(
  //           collectionTitle: collection.title,
  //           collectionId: collection.id,
  //         ),
  //       );
  //     }
  //     return true;
  //   }
  //
  //   if (value.contains('http://') || value.contains('https://')) {
  //     router.push(
  //       WebViewProduct.routePath,
  //       extra: ProductWebViewArgs(
  //         value,
  //         'TAPDAY',
  //         false,
  //       ),
  //     );
  //     return true;
  //   }
  //
  //   return false;
  // }

  static Map convertPayload(String payload) {
    if (payload != "{}") {
      final String data = payload.substring(1, payload.length - 1);
      final List<String> split = [];
      final List<String> list = data.split(",");
      for (var s in list) {
        split.addAll(s.split(": "));
      }

      final Map mapped = {};
      for (int i = 0; i < split.length + 1; i++) {
        if (i % 2 == 1) {
          mapped.addAll({split[i - 1].trim().toString(): split[i].trim()});
        }
      }
      return mapped;
    }
    return {};
  }

  static Future<void> onMessage() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      // if (FCMProvider._refreshNotifications != null) await FCMProvider._refreshNotifications!(true);
      // if this is available when Platform.isIOS, you'll receive the notification twice
      final bigPicture = message.data.containsKey('notification_image')
          ? await NotificationService.downloadAndSaveFile(
              message.data['notification_image'],
              "notification_image",
            )
          : null;
      if (Platform.isAndroid) {
        await NotificationService.localNotificationsPlugin.show(
          0,
          message.notification?.title,
          message.notification?.body,
          platformChannelSpecifics(bigPicture: bigPicture),
          payload: message.data.toString(),
        );
      }
      print('Notification Payload: ${message.data.toString()}');
    });
  }

  static Future<String> downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName.png';
    final http.Response response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  // Future<String> getAccessToken() async {
  //   // Load the service account key JSON file
  //   final serviceAccountJson = File('path/to/service_account.json')
  //       .readAsStringSync(); // Replace with your service account file path
  //   final serviceAccountCredentials =
  //       auth.ServiceAccountCredentials.fromJson(serviceAccountJson);
  //
  //   final scopes = [firestore.FirestoreApi.firestoreScope];
  //   final authClient =
  //       await auth.clientViaServiceAccount(serviceAccountCredentials, scopes);
  //   final credentials = authClient.credentials;
  //   return credentials.accessToken.data;
  // }
}

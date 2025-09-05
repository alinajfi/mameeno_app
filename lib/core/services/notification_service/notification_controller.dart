// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:motherly/core/services/notification_service/notification_service.dart';
import 'package:unify_fcm/unify_fcm.dart';

class NotificationController extends GetxController {
  final notificationPlugin = FlutterLocalNotificationsPlugin();

  void checkNotificationEnabled() async {}

  void setNotificationPref(bool value) async {
    if (value == false) {
      cancelScheduledNotifications();
      unSubscribeTopic('motherly_users');
    } else {
      subscribeTopic('motherly_users');
    }
  }

  Future<String?> getServerKey() async {
    String? token = await UnifyServices.genTokenFromServiceAcc(
      serviceAccount: {
        "type": "service_account",
        "project_id": "motherly-1a8ce",
        "private_key_id": "617a327e8c4ce8c4aaf6978b774b3e83dfd9fce7",
        "private_key":
            "-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQDjqoigRKrSVWlU\n3jFjG5BLaTTTWsohp9WZssyeFOh6FVWn+ib0zitz20y0coBa1q8Zx5V2gV3Ucpf4\n/ytgaF4Kfqu3SpHWr3HTU9lMJDA6JSav1DCdH37ck02NZrDEjvxleiQyGIQ6VWTD\n4QG4wc7TvLvUc9sY3KciZjphFRM5/yFT+GrK+vkiAKuOatAPsuSIjGz18+h8RAJO\nWVinp756pI1vOpiZn0QdzC72708HaTKwrFKH4RGX7WR+R73DgP/lMUzKLAyl4710\nZrnSfCBxGG82lVpQCWnKALmlRO0hyOoX845+V+WKPIp99YqqbxFmUuGr8lA7v5ET\nMVggV0tTAgMBAAECggEAPmagmiUYGRyWCU/5g2urqi/E7eVln8Hr1vvd/7pFWij8\n2FTFVrYnzNKf/JmhusQ7LDq7Kccdm7xpETOHhR42IHRFxrBmtsxRy5Wg6rDEkztZ\nljn3tSlL0VOCny41Zzq1zW6j+yMjIwYC33mNykE82mZRqVK0C+V23gPdHnzzTyKt\nZGta/hxZAWCQ2sPULF7v+UciukT2ix5OfHtoipqsI1HEdNrn3d5cDUgPX71HPasL\noYinEIGaIKQnVmXE/dtn1DmFS2s4Ws3MtBjrfZKHoKWIn9z3P0dunsDcwWwgzIzA\n5HvGGYuDw+dLUU7gYu33RX7fT6VXbjePW4tOGg0CyQKBgQD62QrTAVjfAc9EjgUV\nNBSQjappKfxGTCOxXL5co6mBtfBSy33e9WtLzHV5HBdsk5tpWEu4BmOETnE8wMSy\n+E1NGUXI4aijw2DTGbCmxUrEi9SPsDUpFvuFyngYEt1IHaMpNDw9fkWJhYM+6Tko\nvkkzifQMK2Qso9QlkXRXg0DSRQKBgQDoV5oonoDWXRwttKtZdc3WcxfFf2JStMRp\n7gBTnpcskIQtF39DKFNaW+ln+SH6ftSYLvkAMClqidOaVDEP2BgKa498XryPv5Qn\nDZK451cqVyzaY4IUsBZmdDQ59ZU0GyQ8i+rQJdRYv7eU970HNt0Uzt9JIbAVxpft\nJr9F/8rMtwKBgGmNlNFvOq80Orw1Koxeity8z91Krn4CIe7LAMtIjtYm8cZVHFUK\nXijaEwBwQqcMgZPVdJ8uCQguXdXbo6lPdG+h18yMsAKg/wg1QjEaybhkwn/n/Kaa\npiIJLXmrznM/DV4UPdj+XlJc3PpG9yde0ryeKxRH2fIyyd05FISSlV8lAoGALuR3\nVZlf8WPLayIaryyKhaym8JJcGssnFSYW5MmOQ01Lj/o9EiXSZNtGCVkL1Y3BhJF+\nad5OjZURowU4/bSkbX318KkCL5T/5r3jjfQK8J21jMImn9xGORlc7RG2slSEBMBM\nfQQVjm/rMmKpwQn+ptN110G4UzzIrvFyC0Or/5MCgYAKpgCGMHik8zJD0oqEoJWS\n2NcawmrwWzj/5qFB8vrMzUWuk+Klq9zTpnRyazIT3Sy9eUGrEPYLDT+riSL3B7xy\nZ77OjwaIFzTT1XvAI8V32BIPrBkbziC+eGV0oGkrt0IjMXZFw8aEzpZpZ7pXW+Vu\nC/9AFPsCkzVRqUJiUNMdCg==\n-----END PRIVATE KEY-----\n",
        "client_email":
            "firebase-adminsdk-5gy1g@motherly-1a8ce.iam.gserviceaccount.com",
        "client_id": "109684107188795295622",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url":
            "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url":
            "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-5gy1g%40motherly-1a8ce.iam.gserviceaccount.com",
        "universe_domain": "googleapis.com"
      },
    );
    print(token);
    return token;
  }

  Future<void> sendNotification(
    String token,
    String title,
    String body,
    String type,
    String value, {
    String? topic,
  }) async {
    final url = Uri.parse(
        'https://fcm.googleapis.com/v1/projects/motherly-1a8ce/messages:send');

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await getServerKey()}',
    };

    final payload = {
      "message": topic != null
          ? {
              "topic": topic,
              "notification": {
                "title": title,
                "body": body,
              },
              'data': {
                'click_action': 'FLUTTER_NOTIFICATION_CLICK',
                'type': type,
                'value': value,
              },
            }
          : {
              "token": token,
              "notification": {
                "title": title,
                "body": body,
              },
              'data': {
                'click_action': 'FLUTTER_NOTIFICATION_CLICK',
                'type': type,
                'value': value,
              },
            },
    };

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      print('Notification sent successfully');
    } else {
      print('Failed to send notification: ${response.body}');
    }
  }

  Future<void> sendScheduledNotification(
    String title,
    String body,
    Duration duration,
  ) async {
    final scheduledTime = DateTime.now().add(duration);
    // Convert scheduled time to RFC3339 UTC format
    final String scheduleTime = scheduledTime.toUtc().toIso8601String();
    final token = await getFcmToken();

    final Map<String, dynamic> message = {
      'message': {
        'token': token,
        'notification': {
          'title': title,
          'body': body,
        },
        'android': {
          'ttl': '86400s', // Time to live (maximum 24 hours)
          'scheduledTime': scheduleTime,
        },
        'apns': {
          'headers': {
            'apns-expiration': (scheduledTime.millisecondsSinceEpoch / 1000)
                .round()
                .toString(),
          },
        },
        'data': {
          'type': 'scheduled',
        }
      },
    };

    final response = await http.post(
      Uri.parse(''),
      headers: {
        'Authorization': 'key=${''}',
        'Content-Type': 'application/json',
      },
      body: json.encode(message),
    );

    if (response.statusCode != 200) {
      throw Exception('Error sending notification: ${response.body}');
    }

    print('Scheduled notification sent successfully: ${response.body}');
  }

  Future<void> schedulePeriodicNotifications() async {
    await notificationPlugin.cancel(1);
    await notificationPlugin
        .periodicallyShow(
          1, // notification ID
          'Complete Checkout Now',
          'You have products in your cart.',
          RepeatInterval.daily,
          NotificationService.platformChannelSpecifics(),
          payload: {'click_action': 'FLUTTER_NOTIFICATION_CLICK'}.toString(),
        )
        .then(
          (value) => print('Notification Scheduled with ID = 1....'),
        );
  }

  void cancelScheduledNotifications() async {
    await notificationPlugin.cancel(1);
    print('Notifications with ID = 1 Cancelled........');
  }

  void subscribeTopic(String topic) async {
    FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  Future<void> unSubscribeTopic(String topic) async {
    FirebaseMessaging.instance.unsubscribeFromTopic(topic);
  }

  Future<String> getFcmToken() async {
    //TODO UnComment the token line
    final token = await FirebaseMessaging.instance.getToken() ?? '';
    log("FCM Token is :: $token");
    return token;
  }

  Future<AuthorizationStatus> requestNotificationPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      return AuthorizationStatus.authorized;
    }
    return settings.authorizationStatus;
  }
}

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/auth/controller/profile_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';

class SendImageScreen extends StatefulWidget {
  const SendImageScreen({
    super.key,
    required this.chatRoomId,
    required this.user1Id,
    required this.user2Id,
    required this.image,
  });
  final String chatRoomId;
  final String user1Id;
  final String user2Id;
  final File image;

  @override
  State<SendImageScreen> createState() => _SendImageScreenState();
}

class _SendImageScreenState extends State<SendImageScreen> {
  bool loading = false;

  Future<bool> sendImage(File image) async {
    try {
      final ProfileController profileC = Get.find();
      final ChatController chatC = Get.find();
      setState(() {
        loading = true;
      });
      final url = await profileC.uploadImage(image);
      if (url.isNotEmpty) {
        await chatC.sendMessage(
          widget.chatRoomId,
          widget.user1Id,
          widget.user2Id,
          '',
          imageUrl: url,
        );
      }
      setState(() {
        loading = false;
      });
      return true;
    } on FirebaseException {
      showSnackBar(
        'Error!',
        'Error sending image, please try later.',
        isError: true,
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => loading ? false : true,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: EdgeInsets.only(top: 14.h),
            child: loading
                ? const SizedBox()
                : IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.white,
                    ),
                  ),
          ),
        ),
        body: Center(
          child: Image.file(widget.image),
        ),
        bottomNavigationBar: AppButton(
          height: 52,
          text: 'Send',
          margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          width: double.maxFinite,
          backgroundColor: AppColors.secondary2,
          textColor: AppColors.white,
          radius: 16,
          loading: loading,
          onPressed: () async {
            if (!loading) {
              final success = await sendImage(widget.image);
              if (success) {
                Get.back();
              }
            }
          },
        ),
      ),
    );
  }
}

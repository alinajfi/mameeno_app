import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/chat_head.dart';
import 'package:motherly/core/widgets/upgrade_widget.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';

class Messages extends StatefulWidget {
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  final ChatController chatC = Get.find();
  final HomeController homeC = Get.find();
  final SubscriptionService subC = Get.find();

  final isIos = Platform.isIOS;

  static const bool _usePaymentSystem =
      false; // Set to true to re-enable payments

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            height: 68.h,
            width: double.maxFinite,
            margin: EdgeInsets.only(top: topPadding.h + 6.h),
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderColor,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Message',
                  style: appTextStyle(
                    size: 18,
                    weight: FontWeight.w700,
                  ),
                ),
                // const Spacer(),
                // Container(
                //   height: 20.h,
                //   width: 20.h,
                //   margin: EdgeInsets.only(top: 2.h),
                //   child: SvgPicture.asset(
                //     Assets.searchIcon,
                //   ),
                // ),
                // SizedBox(width: 20.w),
                // SizedBox(
                //   height: 20.h,
                //   width: 20.h,
                //   child: SvgPicture.asset(
                //     Assets.createChatIcon,
                //   ),
                // ),
              ],
            ),
          ),
          Expanded(
            child: _usePaymentSystem
                ? Obx(
                    () {
                      return !subC.isPro.value
                          ? UpgradeWidget()
                          : StreamBuilder<List<QueryDocumentSnapshot>>(
                              stream: chatC.getUserChatRooms(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: SizedBox(
                                      height: 20.h,
                                      width: 20.h,
                                      child: const CircularProgressIndicator(
                                        color: AppColors.primary,
                                        strokeWidth: 1.5,
                                      ),
                                    ),
                                  );
                                } else if (snapshot.hasError) {
                                  return Center(
                                    child: Text(
                                      'Error Loading Messages!',
                                      style: appTextStyle(
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                } else if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return Center(
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 70.h),
                                      child: Text(
                                        'No Messages Yet!',
                                        style: appTextStyle(
                                          weight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  );
                                } else {
                                  final id = homeC.user['id'];
                                  final chatRooms = snapshot.data ?? [];
                                  return ListView(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 20.h),
                                    children: List.generate(
                                      chatRooms.length,
                                      (index) {
                                        final chatRoom = chatRooms[index];
                                        return ChatHead(
                                          chatRoomId: chatRoom.id,
                                          user1Id: chatRoom['user1Id'],
                                          user2Id: chatRoom['user2Id'],
                                          name: id == chatRoom['user1Id']
                                              ? chatRoom['user2Name']
                                              : chatRoom['user1Name'],
                                          image: id == chatRoom['user1Id']
                                              ? chatRoom['user2Image']
                                              : chatRoom['user1Image'],
                                          lastMessage: chatRoom['lastMessage'],
                                          type:
                                              chatRoom['lastMessage'] == 'image'
                                                  ? 'image'
                                                  : 'text',
                                          dateTime: chatC.formatTimestamp(
                                              chatRoom['lastMessageTimestamp']),
                                          isActive: id == chatRoom['user1Id']
                                              ? chatRoom['user2IsOnline']
                                              : chatRoom['user1IsOnline'],
                                          unReads: id == chatRoom['user1Id']
                                              ? chatRoom['user1UnReads']
                                              : chatRoom['user2UnReads'],
                                        );
                                      },
                                    ),
                                  );
                                }
                              },
                            );
                    },
                  )
                : StreamBuilder<List<QueryDocumentSnapshot>>(
                    stream: chatC.getUserChatRooms(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: SizedBox(
                            height: 20.h,
                            width: 20.h,
                            child: const CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 1.5,
                            ),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error Loading Messages!',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 70.h),
                            child: Text(
                              'No Messages Yet!',
                              style: appTextStyle(
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      } else {
                        final id = homeC.user['id'];
                        final chatRooms = snapshot.data ?? [];
                        return ListView(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          children: List.generate(
                            chatRooms.length,
                            (index) {
                              final chatRoom = chatRooms[index];
                              return ChatHead(
                                chatRoomId: chatRoom.id,
                                user1Id: chatRoom['user1Id'],
                                user2Id: chatRoom['user2Id'],
                                name: id == chatRoom['user1Id']
                                    ? chatRoom['user2Name']
                                    : chatRoom['user1Name'],
                                image: id == chatRoom['user1Id']
                                    ? chatRoom['user2Image']
                                    : chatRoom['user1Image'],
                                lastMessage: chatRoom['lastMessage'],
                                type: chatRoom['lastMessage'] == 'image'
                                    ? 'image'
                                    : 'text',
                                dateTime: chatC.formatTimestamp(
                                    chatRoom['lastMessageTimestamp']),
                                isActive: id == chatRoom['user1Id']
                                    ? chatRoom['user2IsOnline']
                                    : chatRoom['user1IsOnline'],
                                unReads: id == chatRoom['user1Id']
                                    ? chatRoom['user1UnReads']
                                    : chatRoom['user2UnReads'],
                              );
                            },
                          ),
                        );
                      }
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

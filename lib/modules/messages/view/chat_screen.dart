import 'dart:io';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/message_heads.dart';
import 'package:motherly/core/widgets/upgrade_widget.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';
import 'package:motherly/modules/messages/view/send_image_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chatroomId,
    required this.user1Id,
    required this.user2Id,
    required this.image,
    required this.name,
    required this.isActive,
  });
  final String chatroomId;
  final String user1Id;
  final String user2Id;
  final String image;
  final String name;
  final bool isActive;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final isIos = Platform.isIOS;
  final ChatController chatC = Get.find();
  final SubscriptionService subC = Get.find();
  TextEditingController msgC = TextEditingController();
  late Stream<QuerySnapshot<Map<String, dynamic>>> chatStream;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool popupEnabled = false;

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  void updateUnReads(bool onChat) async {
    // True on init when opening the screen
    // False on dispose
    final HomeController homeC = Get.find();
    final id = homeC.user['id'];
    await FirebaseFirestore.instance
        .collection('chatrooms')
        .doc(widget.chatroomId)
        .update(
          (id == widget.user1Id)
              ? {'user1UnReads': 0, 'user1OnChat': onChat}
              : {'user2UnReads': 0, 'user2OnChat': onChat},
        );
  }

  @override
  void initState() {
    super.initState();
    chatStream = FirebaseFirestore.instance
        .collection('chatrooms')
        .doc(widget.chatroomId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
    _scrollToBottom();
    updateUnReads(true);
  }

  @override
  void dispose() {
    super.dispose();
    updateUnReads(false);
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.white,
      body: Obx(() {
        return Stack(
          children: [
            !subC.isPro.value
                ? UpgradeWidget(bottomMargin: 0.h)
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: chatStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error loading messages!',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                        );
                      } else if (!snapshot.hasData) {
                        return SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 1.5,
                          ),
                        );
                      } else {
                        var chatMessages = snapshot.data?.docs.map((doc) {
                          return MessageModel.fromDocumentSnapshot(doc);
                        }).toList();

                        chatC.messages
                            .assignAll(chatMessages as Iterable<MessageModel>);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _scrollToBottom();
                        });
                        return MessageHeads(
                          user2Image: widget.image,
                          scrollController: _scrollController,
                        );
                      }
                    }),
            Column(
              children: [
                Container(
                  height: topPadding.h - (isIos ? 20.h : 0),
                  color: AppColors.white,
                ),
                ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 9.0, sigmaY: 9.0),
                    child: Container(
                      height: 68.h,
                      width: double.maxFinite,
                      color: AppColors.white.withOpacity(0.85),
                      padding:
                          EdgeInsets.only(left: 4.w, right: 20.w, top: 4.h),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Get.back(),
                            icon: SvgPicture.asset(Assets.chevronLeft),
                          ),
                          SizedBox(width: 4.w),
                          Stack(
                            alignment: AlignmentDirectional.bottomEnd,
                            children: [
                              Container(
                                height: 38.h,
                                width: 38.h,
                                decoration: BoxDecoration(
                                  color: AppColors.borderColor,
                                  borderRadius: BorderRadius.circular(50.r),
                                  image: widget.image.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(widget.image),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                              ),
                              Container(
                                height: 10.h,
                                width: 10.w,
                                margin: EdgeInsets.only(
                                  bottom: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: widget.isActive
                                      ? AppColors.modulesContainer
                                      : AppColors.borderColor,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                    width: 1.5,
                                    color: AppColors.white,
                                  ),
                                ),
                              )
                            ],
                          ),
                          SizedBox(width: 9.w),
                          Padding(
                            padding: EdgeInsets.only(top: 5.h),
                            child: Text(
                              widget.name,
                              style: appTextStyle(
                                size: 16,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          // const Spacer(),
                          // Container(
                          //   height: 22.h,
                          //   width: 22.h,
                          //   margin: EdgeInsets.only(top: 3.h),
                          //   child: SvgPicture.asset(
                          //     Assets.phoneIcon,
                          //   ),
                          // ),
                          // SizedBox(width: 14.w),
                          // Container(
                          //   height: 24.h,
                          //   width: 24.h,
                          //   margin: EdgeInsets.only(top: 3.h),
                          //   child: SvgPicture.asset(
                          //     Assets.videoCameraIcon,
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            subC.isPro.value
                ? Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: 74.h,
                        maxHeight: 160.h,
                      ),
                      padding: EdgeInsets.only(
                        left: 8.w,
                        right: 18.w,
                        bottom: 26.h,
                        top: 12.h,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        border: Border(
                          top: BorderSide(
                            color: AppColors.borderColor,
                            width: 0.8,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // PopupMenuButton(
                          //   onSelected: (value) {},
                          //   useRootNavigator: false,
                          //   offset: Offset(0, -100.h),
                          //   elevation: 0,
                          //   color: AppColors.borderColor,
                          //   surfaceTintColor: AppColors.white,
                          //   padding: EdgeInsets.zero,
                          //   constraints: BoxConstraints(
                          //     maxHeight: 106.h,
                          //     maxWidth: 50.w,
                          //   ),
                          //   shape: const RoundedRectangleBorder(
                          //     borderRadius: BorderRadius.only(
                          //       bottomLeft: Radius.circular(8.0),
                          //       bottomRight: Radius.circular(8.0),
                          //       topLeft: Radius.circular(8.0),
                          //       topRight: Radius.circular(8.0),
                          //     ),
                          //   ),
                          //   itemBuilder: (ctx) => [
                          //     PopupMenuItem(
                          //       value: 'gallery',
                          //       height: 42.h,
                          //       padding: EdgeInsets.only(
                          //         left: 13.w,
                          //         right: 13.w,
                          //       ),
                          //       child: Container(
                          //         height: 26.h,
                          //         width: 26.h,
                          //         child: SvgPicture.asset(
                          //           Assets.galleryIcon,
                          //         ),
                          //       ),
                          //     ),
                          //     PopupMenuItem(
                          //       value: 'camera',
                          //       height: 42.h,
                          //       padding: EdgeInsets.only(
                          //         left: 13.w,
                          //         right: 13.w,
                          //       ),
                          //       child: Container(
                          //         height: 26.h,
                          //         width: 26.h,
                          //         child: SvgPicture.asset(
                          //           Assets.cameraIcon,
                          //         ),
                          //       ),
                          //     )
                          //   ],
                          //   icon: Padding(
                          //     padding: EdgeInsets.only(bottom: 2.h),
                          //     child: SizedBox(
                          //       height: 30.h,
                          //       width: 30.h,
                          //       child: SvgPicture.asset(
                          //         Assets.addCircledIcon,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                          GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                barrierColor: Colors.black.withOpacity(0.0),
                                backgroundColor: Colors.transparent,
                                shape: const ContinuousRectangleBorder(),
                                builder: (context) {
                                  return ClipRect(
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 9.0, sigmaY: 9.0),
                                      child: Container(
                                        height: 88.h,
                                        color: AppColors.white.withOpacity(0.7),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            GestureDetector(
                                              onTap: () async {
                                                final image =
                                                    await ImagePicker()
                                                        .pickImage(
                                                  source: ImageSource.camera,
                                                );
                                                if (image != null) {
                                                  Get.back();
                                                  Get.to(
                                                    () => SendImageScreen(
                                                      chatRoomId:
                                                          widget.chatroomId,
                                                      user1Id: widget.user1Id,
                                                      user2Id: widget.user2Id,
                                                      image: File(image.path),
                                                    ),
                                                  );
                                                }
                                              },
                                              child: Container(
                                                height: 46.h,
                                                width: 46.h,
                                                padding: EdgeInsets.all(10.h),
                                                decoration: BoxDecoration(
                                                  color: AppColors.secondary2,
                                                  borderRadius:
                                                      BorderRadius.circular(50),
                                                ),
                                                child: SvgPicture.asset(
                                                  Assets.cameraIcon,
                                                  color: AppColors.white,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 14.w),
                                            GestureDetector(
                                              onTap: () async {
                                                final image =
                                                    await ImagePicker()
                                                        .pickImage(
                                                  source: ImageSource.gallery,
                                                );
                                                if (image != null) {
                                                  Get.back();
                                                  Get.to(
                                                    () => SendImageScreen(
                                                      chatRoomId:
                                                          widget.chatroomId,
                                                      user1Id: widget.user1Id,
                                                      user2Id: widget.user2Id,
                                                      image: File(image.path),
                                                    ),
                                                  );
                                                }
                                              },
                                              child: Container(
                                                height: 46.h,
                                                width: 46.h,
                                                padding: EdgeInsets.all(10.h),
                                                decoration: BoxDecoration(
                                                  color: AppColors.secondary2,
                                                  borderRadius:
                                                      BorderRadius.circular(50),
                                                ),
                                                child: SvgPicture.asset(
                                                  Assets.galleryIcon,
                                                  color: AppColors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: Padding(
                              padding:
                                  EdgeInsets.only(bottom: 10.h, right: 7.w),
                              child: SizedBox(
                                height: 30.h,
                                width: 30.h,
                                child: SvgPicture.asset(
                                  Assets.addCircledIcon,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: 42.h,
                                maxHeight: 172.h,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.borderColor,
                                  borderRadius: BorderRadius.circular(25.r),
                                ),
                                child: TextField(
                                  onTapOutside: (event) async {
                                    _focusNode.unfocus();
                                  },
                                  controller: msgC,
                                  cursorHeight: 23.h,
                                  focusNode: _focusNode,
                                  style: appTextStyle(size: 15),
                                  maxLines: null,
                                  decoration: InputDecoration(
                                    hintText: 'Aa',
                                    hintStyle: appTextStyle(
                                      color: AppColors.bodyColor,
                                      size: 15,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.only(
                                      top: 12.h,
                                      bottom: 10.h,
                                      left: 14.w,
                                      right: 14.w,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              if (msgC.text.isNotEmpty) {
                                chatC.sendMessage(
                                  widget.chatroomId,
                                  widget.user1Id,
                                  widget.user2Id,
                                  msgC.text.trim(),
                                );
                                msgC.clear();
                              }
                            },
                            child: Container(
                              height: 38.h,
                              width: 38.h,
                              padding: EdgeInsets.all(8.w),
                              margin: EdgeInsets.only(bottom: 6.h),
                              decoration: BoxDecoration(
                                color: AppColors.secondary2,
                                borderRadius: BorderRadius.circular(38.r),
                              ),
                              child: Image.asset(
                                Assets.sendIcon,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox(),
          ],
        );
      }),
    );
  }
}

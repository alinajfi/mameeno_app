import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';

class MessageHeads extends StatelessWidget {
  MessageHeads({
    super.key,
    required this.user2Image,
    required this.scrollController,
  });

  final String user2Image;
  final ScrollController scrollController;

  final isIos = Platform.isIOS;
  final ChatController chatC = Get.find();
  final HomeController homeC = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return ListView(
        reverse: false,
        controller: scrollController,
        padding: EdgeInsets.only(top: isIos ? 120.h : 105.h, bottom: 160.h),
        children: List.generate(
          chatC.messages.length,
          (index) {
            final messages = chatC.messages.value;

            bool isMe = messages[index].senderId == homeC.user['id'];
            bool isImage = messages[index].imageUrl != null &&
                messages[index].imageUrl!.isNotEmpty;

            return isImage
                ? Row(
                    mainAxisAlignment:
                        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          isMe
                              ? const SizedBox()
                              : Container(
                                  height: 18.h,
                                  width: 18.h,
                                  margin: EdgeInsets.only(
                                    right: 6.w,
                                    left: 20.w,
                                    bottom: 14.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.borderColor,
                                    borderRadius: BorderRadius.circular(16.r),
                                    image: user2Image.isNotEmpty
                                        ? DecorationImage(
                                            image: NetworkImage(user2Image),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                ),
                          Container(
                            height: 185.h,
                            width: 250.w,
                            margin: isMe
                                ? EdgeInsets.only(
                                    bottom: 12.h,
                                    right: 20.w,
                                  )
                                : EdgeInsets.only(
                                    bottom: 12.h,
                                    left: 0.w,
                                  ),
                            decoration: BoxDecoration(
                              color: AppColors.borderColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16.r),
                              child: CachedNetworkImage(
                                imageUrl: messages[index].imageUrl ?? '',
                                fit: BoxFit.cover,
                                progressIndicatorBuilder:
                                    (context, value, progress) {
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: 25.h,
                                        width: 25.h,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 1.5,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment:
                        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          isMe
                              ? const SizedBox()
                              : Container(
                                  height: 18.h,
                                  width: 18.h,
                                  margin: EdgeInsets.only(
                                    right: 6.w,
                                    left: 20.w,
                                    bottom: 14.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.borderColor,
                                    borderRadius: BorderRadius.circular(16.r),
                                    image: user2Image.isNotEmpty
                                        ? DecorationImage(
                                            image: NetworkImage(user2Image),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                ),
                          Container(
                            constraints:
                                BoxConstraints(maxWidth: isMe ? 280 : 230.w),
                            margin: isMe
                                ? EdgeInsets.only(
                                    bottom: 14.h,
                                    right: 20.w,
                                  )
                                : EdgeInsets.only(bottom: 14.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? AppColors.secondary2
                                  : AppColors.homeTopContainer,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(25.r),
                                topRight: Radius.circular(25.r),
                                bottomLeft: Radius.circular(isMe ? 25.r : 0),
                                bottomRight: Radius.circular(isMe ? 0 : 25.r),
                              ),
                            ),
                            child: Text(
                              messages[index].text ?? '',
                              style: appTextStyle(
                                height: 1.5,
                                color: isMe
                                    ? AppColors.white
                                    : AppColors.titleColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
          },
        ),
      );
    });
  }
}

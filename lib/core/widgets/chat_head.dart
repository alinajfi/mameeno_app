import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/messages/view/chat_screen.dart';

class ChatHead extends StatelessWidget {
  const ChatHead({
    super.key,
    required this.chatRoomId,
    required this.user1Id,
    required this.user2Id,
    required this.name,
    required this.image,
    required this.lastMessage,
    required this.type,
    required this.dateTime,
    required this.isActive,
    required this.unReads,
  });

  final String chatRoomId;
  final String user1Id;
  final String user2Id;
  final String name;
  final String image;
  final String lastMessage;
  final String type;
  final String dateTime;
  final bool isActive;
  final int unReads;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 10.h),
      child: GestureDetector(
        onTap: () {
          Get.to(
            () => ChatScreen(
              chatroomId: chatRoomId,
              user1Id: user1Id,
              user2Id: user2Id,
              name: name,
              image: image,
              isActive: isActive,
            ),
          );
        },
        child: Container(
          height: 64.h,
          padding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 10.h,
          ),
          decoration: BoxDecoration(
            color:
                unReads > 0 ? AppColors.taskContainerColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              Stack(
                alignment: AlignmentDirectional.bottomEnd,
                children: [
                  Container(
                    height: 42.h,
                    width: 42.h,
                    decoration: BoxDecoration(
                      color: AppColors.borderColor,
                      borderRadius: BorderRadius.circular(50.r),
                      image: image.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(image), fit: BoxFit.cover)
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
                      color: isActive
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
              SizedBox(width: 14.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: appTextStyle(
                      weight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      type == 'image'
                          ? Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(bottom: 1.h),
                                  child: SvgPicture.asset(
                                    Assets.galleryIcon,
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Sent a photo',
                                  style: appTextStyle(size: 12, height: 1.6),
                                ),
                              ],
                            )
                          : Text(
                              lastMessage.length > 30
                                  ? lastMessage.substring(0, 30)
                                  : lastMessage,
                              maxLines: 1,
                              style: appTextStyle(size: 12, height: 1.6),
                            ),
                      Container(
                        height: 4.h,
                        width: 4.h,
                        margin: EdgeInsets.only(
                          left: 8.w,
                          right: 8.w,
                          top: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bodyColor,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      Text(
                        dateTime,
                        style: appTextStyle(
                          size: 12,
                          height: 1.6,
                          color: AppColors.bodyColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              unReads > 0
                  ? Container(
                      height: 18.h,
                      width: 18.w,
                      margin: EdgeInsets.only(bottom: 18.h),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.modulesContainer,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        unReads < 100 ? unReads.toString() : '99+',
                        style: appTextStyle(
                          size: unReads < 100 ? 10 : 8,
                          color: AppColors.white,
                          weight: FontWeight.w500,
                        ),
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
        ),
      ),

      // Slidable(
      //   startActionPane: ActionPane(
      //     dragDismissible: false,
      //     openThreshold: 0.18,
      //     closeThreshold: 0.5,
      //     extentRatio: unReads > 0 ? 0.38 : 0.35,
      //     motion: const BehindMotion(),
      //     children: [
      //       Container(
      //         height: 34.h,
      //         width: 34.h,
      //         padding: EdgeInsets.all(8.w),
      //         decoration: BoxDecoration(
      //           color: AppColors.lightRed,
      //           borderRadius: BorderRadius.circular(50.r),
      //         ),
      //         child: SvgPicture.asset(
      //           Assets.deleteIcon,
      //         ),
      //       ),
      //       SizedBox(width: 12.w),
      //       Container(
      //         height: 34.h,
      //         width: 34.h,
      //         padding: EdgeInsets.all(8.w),
      //         decoration: BoxDecoration(
      //           color: AppColors.chatNotification,
      //           borderRadius: BorderRadius.circular(50.r),
      //         ),
      //         child: SvgPicture.asset(
      //           Assets.chatNotificationIcon,
      //         ),
      //       ),
      //       SizedBox(width: 12.w),
      //       Container(
      //         height: 34.h,
      //         width: 34.h,
      //         padding: EdgeInsets.all(9.w),
      //         decoration: BoxDecoration(
      //           color: AppColors.pinChat,
      //           borderRadius: BorderRadius.circular(50.r),
      //         ),
      //         child: SvgPicture.asset(
      //           Assets.pinChatIcon,
      //         ),
      //       ),
      //     ],
      //   ),
      //   child: ,
      // ),
    );
  }
}

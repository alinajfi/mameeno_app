import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:motherly/modules/messages/controller/chat_controller.dart';

class CommentsSection extends StatefulWidget {
  const CommentsSection({
    super.key,
    required this.details,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> details;

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final ChatController chatC = Get.find();
  final AuthController authC = Get.find();

  final commentC = TextEditingController();
  final commentFocus = FocusNode();
  String? commentId;

  bool isIos = Platform.isIOS;

  final CommunityController communityC = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Column(
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: 40.w),
                  Text(
                    'Comments',
                    style: appTextStyle(size: 16, weight: FontWeight.w500),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () {
                        Get.back();
                      },
                      icon: const Icon(
                        Icons.close,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Divider(
                color: AppColors.borderColor,
                thickness: 1,
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: communityC.getComments(postId: widget.details.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error Loading Comments!',
                          style: appTextStyle(
                            weight: FontWeight.w500,
                          ),
                        ),
                      );
                    } else if (snapshot.data?.size == 0) {
                      return Center(
                        child: Text(
                          'No Comments has been added!',
                          style: appTextStyle(
                            weight: FontWeight.w500,
                          ),
                        ),
                      );
                    }
                    final commentList = snapshot.data?.docs ?? [];
                    return ListView.builder(
                      padding: EdgeInsets.only(bottom: 75.h),
                      itemCount: commentList.length,
                      itemBuilder: (context, index) {
                        final comment = commentList[index];
                        final currentUserPost = authC.currentUser.value!.uid ==
                            widget.details['userID'];
                        final currentUserComment =
                            authC.currentUser.value!.uid == comment['userID'];
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 17,
                                backgroundColor: AppColors.borderColor,
                                backgroundImage: NetworkImage(comment['image']),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            //name
                                            comment['name'],
                                            style: appTextStyle(
                                                weight: FontWeight.w500),
                                          ),
                                          Text(
                                            //comment
                                            comment['comment'],
                                            style: appTextStyle(
                                              color: AppColors.bodyColor,
                                              height: 1.5,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            chatC.formatTimestamp(
                                              comment['createdAt'],
                                            ),
                                            style: appTextStyle(
                                              size: 11.sp,
                                              color: AppColors.bodyColor
                                                  .withAlpha(154),
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    (currentUserPost && currentUserComment) ||
                                            currentUserComment
                                        ? PopupMenuButton(
                                            icon: const Icon(Icons.more_vert),
                                            color: AppColors.white,
                                            itemBuilder: (context) {
                                              return [
                                                PopupMenuItem(
                                                  child: Text(
                                                    'Edit',
                                                    style: appTextStyle(),
                                                  ),
                                                  onTap: () {
                                                    commentC.text =
                                                        comment['comment'];
                                                    commentId = comment.id;
                                                    commentFocus.requestFocus();
                                                    setState(() {});
                                                  },
                                                ),
                                                PopupMenuItem(
                                                  child: Text(
                                                    'Delete',
                                                    style: appTextStyle(),
                                                  ),
                                                  onTap: () {
                                                    communityC.deleteComment(
                                                      widget.details.id,
                                                      comment.id,
                                                    );
                                                  },
                                                ),
                                              ];
                                            },
                                          )
                                        : Visibility(
                                            visible: currentUserPost,
                                            child: PopupMenuButton(
                                              icon: const Icon(Icons.more_vert),
                                              color: AppColors.white,
                                              itemBuilder: (context) {
                                                return [
                                                  PopupMenuItem(
                                                    child: Text(
                                                      'Delete',
                                                      style: appTextStyle(),
                                                    ),
                                                    onTap: () {
                                                      communityC.deleteComment(
                                                        widget.details.id,
                                                        comment.id,
                                                      );
                                                    },
                                                  ),
                                                ];
                                              },
                                            ),
                                          ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom + (isIos ? 20 : 0),
              left: 12,
              right: 12,
            ),
            color: AppColors.white,
            child: Row(
              children: [
                const SizedBox(width: 5),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: 150.h,
                    ),
                    child: AppTextField(
                      controller: commentC,
                      focusNode: commentFocus,
                      autoFocus: true,
                      enabled: true,
                      maxLines: null,
                      expandable: true,
                      margin:
                          const EdgeInsets.only(right: 10, top: 8, bottom: 8),
                      hint: 'Add a comment...',
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    if (commentId != null && commentC.text.trim().isNotEmpty) {
                      await communityC.editComment(
                        widget.details.id,
                        commentId!,
                        commentC.text.trim(),
                      );
                      commentC.clear();
                      commentId = null;
                      setState(() {});
                    } else {
                      if (commentC.text.trim().isNotEmpty) {
                        await communityC.addComment(
                          postId: widget.details.id,
                          title: widget.details['title'],
                          userId: widget.details['userID'] ?? '',
                          comment: commentC.text,
                        );
                        commentC.clear();
                        setState(() {});
                      }
                      commentId = null;
                      setState(() {});
                    }
                  },
                  child: Obx(
                    () {
                      return communityC.addCommentLoading.value
                          ? SizedBox(
                              height: 20.h,
                              width: 20.h,
                              child: const CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 1.5,
                              ),
                            )
                          : Image.asset(
                              Assets.sendIcon,
                              color: AppColors.bodyColor,
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/comment_section.dart';
import 'package:motherly/core/widgets/like_button.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';
import 'package:motherly/modules/community/view/user_posts.dart';
import 'package:readmore/readmore.dart';

import 'create_post.dart';

class PostDetails extends StatelessWidget {
  PostDetails({
    super.key,
    required this.details,
    this.fromUserPosts = false,
  });
  final QueryDocumentSnapshot<Map<String, dynamic>> details;
  final bool fromUserPosts;

  final isIos = Platform.isIOS;
  final CommunityController communityC = Get.find();
  final AuthController authC = Get.find();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 20.h : 0);
    final isCurrentUser = authC.currentUser.value!.uid == details['userID'];
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            height: 68.h,
            width: double.maxFinite,
            margin: EdgeInsets.only(top: topPadding.h + 6.h),
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  icon: SvgPicture.asset(Assets.chevronLeft),
                ),
                Visibility(
                  visible: isCurrentUser,
                  child: PopupMenuButton(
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
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) {
                                return CreatePost(
                                  isUpdate: true,
                                  details: details,
                                );
                              },
                            );
                          },
                        ),
                        PopupMenuItem(
                          child: Text(
                            'Delete',
                            style: appTextStyle(),
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  title: Text(
                                    'Delete Post!',
                                    style: appTextStyle(
                                      size: 16.sp,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  content: Text(
                                    'Are you sure, you want to delete this post?',
                                    style: appTextStyle(),
                                  ),
                                  actions: [
                                    TextButton(
                                      child: Text(
                                        'Cancel',
                                        style: appTextStyle(),
                                      ),
                                      onPressed: () => Get.back(),
                                    ),
                                    TextButton(
                                      child: Text(
                                        'Delete',
                                        style: appTextStyle(),
                                      ),
                                      onPressed: () {
                                        communityC.deletePost(
                                          postId: details.id,
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        )
                      ];
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8.h),
                        Container(
                          height: 220.h,
                          width: double.maxFinite,
                          decoration: BoxDecoration(
                            color: AppColors.borderColor,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16.r),
                            child: CachedNetworkImage(
                              imageUrl: details['image'] ?? '',
                              fit: BoxFit.cover,
                              errorWidget: (context, string, object) {
                                return Icon(
                                  Icons.error,
                                  size: 28.sp,
                                );
                              },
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
                        SizedBox(height: 20.h),
                        Row(
                          children: [
                            SvgPicture.asset(
                              Assets.clockIcon,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              communityC.formatTimestamp(details['createdAt']),
                              style: appTextStyle(
                                color: AppColors.primary,
                              ),
                            ),
                            const Spacer(),
                            SizedBox(
                              width: 150.w,
                              child: isCurrentUser
                                  ? Text(
                                      details.data().containsKey('status')
                                          ? details['status']
                                          : "",
                                      textAlign: TextAlign.end,
                                      style: appTextStyle(
                                        color: AppColors.secondary1,
                                      ),
                                    )
                                  : GestureDetector(
                                      onTap: () {
                                        if (!fromUserPosts) {
                                          Get.to(
                                            () => UserPosts(
                                              userId: details['userID'],
                                              userName: details['author'] ?? '',
                                            ),
                                          );
                                        }
                                      },
                                      child: Text(
                                        details['author'] ?? '',
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                        style: appTextStyle(
                                          color: AppColors.secondary1,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              StreamBuilder<bool>(
                                stream: communityC.getLikes(postId: details.id),
                                builder: (context, snapshot) {
                                  bool isLiked = snapshot.data ?? false;
                                  return SizedBox(
                                    width: 37,
                                    child: Column(
                                      children: [
                                        LikeButton(
                                          isLiked: isLiked,
                                          onTap: (bool isLiked,
                                              AnimationController controller) {
                                            controller.reverse().then((value) =>
                                                controller.forward());
                                            if (isLiked) {
                                              communityC.dislikePost(
                                                  postId: details.id);
                                            } else {
                                              communityC.likePost(
                                                postId: details.id,
                                                title: details['title'],
                                                userId: details['userID'],
                                              );
                                            }
                                          },
                                        ),
                                        Text(
                                          'Like',
                                          style: appTextStyle(
                                              color: AppColors.bodyColor,
                                              size: 12),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              SizedBox(width: 25.w),
                              GestureDetector(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    useSafeArea: true,
                                    isScrollControlled: true,
                                    builder: (context) {
                                      return CommentsSection(
                                        details: details,
                                      );
                                    },
                                  );
                                },
                                child: Column(
                                  children: [
                                    SvgPicture.asset(
                                      Assets.commentIcon,
                                      height: 24,
                                      width: 24,
                                      color: AppColors.bodyColor,
                                    ),
                                    const SizedBox(height: 1),
                                    StreamBuilder<
                                        QuerySnapshot<Map<String, dynamic>>>(
                                      stream: communityC.getComments(
                                          postId: details.id),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasError) {
                                          return Text(
                                            'Comment',
                                            style: appTextStyle(
                                                color: AppColors.bodyColor,
                                                size: 12),
                                          );
                                        } else if (!snapshot.hasData) {
                                          return Text(
                                            'Comment',
                                            style: appTextStyle(
                                                color: AppColors.bodyColor,
                                                size: 12),
                                          );
                                        }
                                        if (snapshot.hasData) {
                                          if (snapshot.data!.docs.isEmpty) {
                                            return Text(
                                              'Comment',
                                              style: appTextStyle(
                                                  color: AppColors.bodyColor,
                                                  size: 12),
                                            );
                                          } else if (snapshot
                                                  .data!.docs.length ==
                                              1) {
                                            return Text(
                                              '1 Comment',
                                              style: appTextStyle(
                                                  color: AppColors.bodyColor,
                                                  size: 12),
                                            );
                                          } else {
                                            return Text(
                                              '${snapshot.data!.docs.length} Comments',
                                              style: appTextStyle(
                                                color: AppColors.bodyColor,
                                                size: 12,
                                              ),
                                            );
                                          }
                                        } else {
                                          return Text(
                                            'Comment',
                                            style: appTextStyle(
                                                color: AppColors.bodyColor,
                                                size: 12),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          details['title'] ?? 'No Title',
                          style: appTextStyle(
                            size: 18,
                            weight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        ReadMoreText(
                          details['description'] ?? '',
                          style: appTextStyle(
                            color: AppColors.bodyColor,
                          ),
                          trimMode: TrimMode.Line,
                          trimLines: 3,
                          colorClickableText: AppColors.primary,
                          trimCollapsedText: 'Show more',
                          trimExpandedText: ' Show less',
                          lessStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                          moreStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

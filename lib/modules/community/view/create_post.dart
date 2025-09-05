import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/community/controller/community_controller.dart';

class CreatePost extends StatefulWidget {
  const CreatePost({super.key, this.isUpdate = false, this.details});

  final bool isUpdate;
  final QueryDocumentSnapshot<Map<String, dynamic>>? details;

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final CommunityController communityC = Get.find();
  final TextEditingController titleC = TextEditingController();
  final TextEditingController descC = TextEditingController();
  final TextEditingController tagsC = TextEditingController();
  String uploadedImage = '';
  File? image;

  @override
  void initState() {
    super.initState();
    if (widget.isUpdate) {
      titleC.text = widget.details!['title'];
      descC.text = widget.details!['description'];
      uploadedImage = widget.details!['image'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        minHeight: 500.h,
        maxHeight: 800.h,
      ),
      padding: EdgeInsets.only(
        bottom: keyboardHeight,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 26.h),
            Text(
              widget.isUpdate ? 'Edit Post' : 'Create New Post',
              style: appTextStyle(
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 26.h),
            GestureDetector(
              onTap: () async {
                final file = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                );
                if (file != null) {
                  image = File(file.path);
                  setState(() {});
                }
              },
              child: Container(
                height: 200.h,
                width: double.maxFinite,
                margin: EdgeInsets.symmetric(horizontal: 30.w),
                decoration: BoxDecoration(
                  color: AppColors.borderColor,
                  borderRadius: BorderRadius.circular(16.r),
                  image: image != null
                      ? DecorationImage(
                          image: FileImage(image!),
                          fit: BoxFit.cover,
                        )
                      : uploadedImage.isNotEmpty
                          ? DecorationImage(
                              image: CachedNetworkImageProvider(
                                uploadedImage,
                              ),
                              fit: BoxFit.cover,
                            )
                          : null,
                ),
                child: image == null && uploadedImage.isEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 40.sp,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            'Tap to Upload Image',
                            textAlign: TextAlign.center,
                            style: appTextStyle(),
                          ),
                        ],
                      )
                    : const SizedBox(),
              ),
            ),
            SizedBox(height: 22.h),
            AppTextField(
              controller: titleC,
              hint: 'Title',
            ),
            SizedBox(height: 22.h),
            IntrinsicHeight(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 52.h,
                  maxHeight: 200.h,
                ),
                child: AppTextField(
                  controller: descC,
                  hint: 'Description',
                  maxLines: null,
                  expandable: true,
                  contentPadding: EdgeInsets.only(top: 12.h, bottom: 12.h),
                ),
              ),
            ),
            SizedBox(height: 22.h),
            Visibility(
              visible: !widget.isUpdate,
              child: AppTextField(
                hint: 'Tags (separate with comma)',
                controller: tagsC,
              ),
            ),
            SizedBox(height: 126.h),
            Obx(
              () {
                return AppButton(
                  text: widget.isUpdate ? 'Confirm' : 'Create',
                  width: double.maxFinite,
                  margin: EdgeInsets.symmetric(horizontal: 70.w),
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.white,
                  loading: communityC.creatingPost.value,
                  radius: 16,
                  onPressed: () {
                    if (widget.isUpdate) {
                      communityC.updatePost(
                        postId: widget.details!.id,
                        title: titleC.text.trim(),
                        desc: descC.text.trim(),
                        imageUrl: uploadedImage,
                        image: image,
                      );
                    } else {
                      communityC.createPost(
                        titleC.text.trim(),
                        descC.text.trim(),
                        tagsC.text.split(','),
                        image,
                      );
                    }
                  },
                );
              },
            ),
            SizedBox(height: 22.h),
          ],
        ),
      ),
    );
  }
}

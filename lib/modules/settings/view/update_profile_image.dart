import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class UpdateProfileImage extends StatefulWidget {
  const UpdateProfileImage({
    super.key,
    required this.image,
  });

  final File image;

  @override
  State<UpdateProfileImage> createState() => _UpdateProfileImageState();
}

class _UpdateProfileImageState extends State<UpdateProfileImage> {
  final SettingsController setC = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return PopScope(
        canPop: setC.updating.value ? false : true,
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: EdgeInsets.only(top: 14.h),
              child: setC.updating.value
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
            text: 'Update',
            margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            width: double.maxFinite,
            backgroundColor: AppColors.secondary2,
            textColor: AppColors.white,
            radius: 16,
            loading: setC.updating.value,
            onPressed: () async {
              if (!setC.updating.value) {
                await setC.updateImage(widget.image);
              }
            },
          ),
        ),
      );
    });
  }
}

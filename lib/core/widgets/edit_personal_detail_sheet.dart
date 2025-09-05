import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class EditPersonalDetailSheet extends StatefulWidget {
  const EditPersonalDetailSheet({
    super.key,
    required this.title,
    required this.value,
    required this.fieldType,
    this.onUpdate,
  });
  final String title;
  final String value;
  final String fieldType;
  final Function()? onUpdate;

  @override
  State<EditPersonalDetailSheet> createState() =>
      _EditPersonalDetailSheetState();
}

class _EditPersonalDetailSheetState extends State<EditPersonalDetailSheet> {
  final SettingsController setC = Get.find();

  final TextEditingController controller = TextEditingController();
  final TextEditingController otpC = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.text = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        minHeight: 300.h,
        maxHeight: 450.h,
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
              widget.title,
              style: appTextStyle(
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 26.h),
            AppTextField(
              hint: widget.value,
              controller: controller,
              inputType: widget.fieldType == 'email'
                  ? TextInputType.emailAddress
                  : widget.fieldType == 'phone'
                      ? TextInputType.number
                      : TextInputType.text,
            ),
            SizedBox(height: 126.h),
            Obx(() {
              return setC.showLogout.value
                  ? AppButton(
                      text: 'Logout',
                      width: double.maxFinite,
                      margin: EdgeInsets.symmetric(horizontal: 70.w),
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.white,
                      radius: 16,
                      onPressed: () async {
                        final AuthController authC = Get.find();
                        await authC.logout();
                        setC.showLogout.value = false;
                      },
                    )
                  : AppButton(
                      text: 'Update',
                      width: double.maxFinite,
                      margin: EdgeInsets.symmetric(horizontal: 70.w),
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.white,
                      loading: setC.updating.value,
                      radius: 16,
                      onPressed: () {
                        if (widget.fieldType == 'email') {
                          setC.updateEmail(controller.text.trim());
                        } else {
                          if (controller.text.isNotEmpty) {
                            setC.updatePersonalData(
                              widget.fieldType,
                              controller.text,
                            );
                          }
                        }
                      },
                    );
            }),
            SizedBox(height: 22.h),
          ],
        ),
      ),
    );
  }
}

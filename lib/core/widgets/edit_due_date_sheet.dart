import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class EditDueDateSheet extends StatefulWidget {
  const EditDueDateSheet({
    super.key,
    required this.title,
    required this.value,
    this.onUpdate,
  });
  final String title;
  final DateTime? value;
  final Function()? onUpdate;

  @override
  State<EditDueDateSheet> createState() => _EditDueDateSheetState();
}

class _EditDueDateSheetState extends State<EditDueDateSheet> {
  final SettingsController setC = Get.find();
  DateTime? dueDate;

  void onDatePickerTap() async {
    final date = await showDatePicker(
      context: context,
      initialDate: widget.value ?? DateTime.now(),
      currentDate: widget.value ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 3650),
      ),
    );
    setState(() {
      dueDate = date ?? widget.value;
    });
  }

  @override
  void initState() {
    super.initState();
    dueDate = widget.value;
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
              contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
              enabled: false,
              hint: dueDate != null
                  ? '${dueDate?.day.toString().padLeft(2, '0')}-${dueDate?.month.toString().padLeft(2, '0')}-${dueDate?.year}'
                  : 'Due Date',
              trailing: Padding(
                padding: EdgeInsets.only(right: 6.w, top: 4.h),
                child: SvgPicture.asset(Assets.calendarIcon),
              ),
              onTap: onDatePickerTap,
            ),
            SizedBox(height: 116.h),
            Obx(() {
              return AppButton(
                text: 'Update',
                width: double.maxFinite,
                margin: EdgeInsets.symmetric(horizontal: 70.w),
                backgroundColor: AppColors.primary,
                textColor: AppColors.white,
                radius: 16,
                loading: setC.updating.value,
                onPressed: () {
                  setC.updatePersonalData(
                    'dueDate',
                    '',
                    dueDate: dueDate,
                  );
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

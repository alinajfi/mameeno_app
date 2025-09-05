import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class EditBabySexSheet extends StatefulWidget {
  const EditBabySexSheet({
    super.key,
    required this.title,
    required this.value,
    this.onUpdate,
  });
  final String title;
  final String? value;
  final Function()? onUpdate;

  @override
  State<EditBabySexSheet> createState() => _EditBabySexSheetState();
}

class _EditBabySexSheetState extends State<EditBabySexSheet> {
  String? babySex;
  final SettingsController setC = Get.find();

  void onBabySexSelect(String? value) {
    setState(() {
      babySex = value;
    });
  }

  @override
  void initState() {
    super.initState();
    babySex = widget.value;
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
            Container(
              height: 52.h,
              margin: EdgeInsets.symmetric(horizontal: 30.w),
              padding: EdgeInsets.only(left: 20.w, top: 2.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.borderColor, width: 2),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton(
                        alignment: AlignmentDirectional.centerStart,
                        dropdownColor: AppColors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        hint: Text(
                          'Baby Sex',
                          style: appTextStyle(),
                        ),
                        icon: const SizedBox(),
                        isExpanded: true,
                        isDense: true,
                        value: babySex,
                        items: [
                          'Boy',
                          'Girl',
                          'Unknown',
                          'Twins - Boy and Girl',
                          'Twins - Boys',
                          'Twins - Girls',
                        ].map((sex) {
                          return DropdownMenuItem(
                            value: sex,
                            child: Text(
                              sex,
                              style: appTextStyle(),
                            ),
                          );
                        }).toList(),
                        onChanged: onBabySexSelect,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 21.w, top: 4.h),
                    child: SvgPicture.asset(Assets.chevronDown),
                  ),
                ],
              ),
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
                  setC.updatePersonalData('babySex', babySex ?? 'Unknown');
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

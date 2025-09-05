import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/settings/controller/settings_controller.dart';

class EditAddressSheet extends StatefulWidget {
  const EditAddressSheet({
    super.key,
    required this.country,
    required this.state,
    required this.city,
    this.onUpdate,
  });
  final String country;
  final String state;
  final String city;
  final Function()? onUpdate;

  @override
  State<EditAddressSheet> createState() => _EditAddressSheetState();
}

class _EditAddressSheetState extends State<EditAddressSheet> {
  final TextEditingController countryC = TextEditingController();
  final TextEditingController stateC = TextEditingController();
  final TextEditingController cityC = TextEditingController();
  final SettingsController setC = Get.find();

  @override
  void initState() {
    super.initState();
    countryC.text = widget.country;
    stateC.text = widget.state;
    cityC.text = widget.city;
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        minHeight: 300.h,
        maxHeight: 600.h,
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
              'Address',
              style: appTextStyle(
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 26.h),
            AppTextField(
              controller: countryC.text.isEmpty ? null : countryC,
              hint: 'Country',
              inputType: TextInputType.text,
            ),
            SizedBox(height: 22.h),
            AppTextField(
              controller: stateC,
              hint: 'State',
              inputType: TextInputType.text,
            ),
            SizedBox(height: 22.h),
            AppTextField(
              controller: cityC,
              hint: 'City',
              inputType: TextInputType.text,
            ),
            SizedBox(height: 126.h),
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
                    'address',
                    '',
                    country: countryC.text.trim(),
                    state: stateC.text.trim(),
                    city: cityC.text.trim(),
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

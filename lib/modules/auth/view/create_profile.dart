import 'dart:io';

import 'package:country_picker/country_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/core/widgets/background_shapes.dart';
import 'package:motherly/modules/auth/controller/profile_controller.dart';

class CreateProfile extends StatefulWidget {
  const CreateProfile({super.key});

  @override
  State<CreateProfile> createState() => _CreateProfileState();
}

class _CreateProfileState extends State<CreateProfile> {
  final ProfileController profileC = Get.find();
  final PageController pageC = PageController();
  final TextEditingController nameC = TextEditingController();
  File? profileImage;
  final TextEditingController phoneC = TextEditingController();
  String countryCode = '1';
  String countryName = 'United States';
  String countryFlag = '🇺🇸';
  final TextEditingController stateC = TextEditingController();
  final TextEditingController cityC = TextEditingController();
  String? babySex;
  DateTime? dueDate;
  int pageIndex = 0;

  void onImagePick() async {
    final XFile? image =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        profileImage = File(image.path);
      });
    }
  }

  void onCountrySelect(Country country) {
    setState(() {
      countryName = country.name;
      countryCode = country.phoneCode;
      countryFlag = country.flagEmoji;
    });
  }

  void onBabySexSelect(String? value) {
    setState(() {
      babySex = value;
    });
  }

  void onDatePickerTap() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      currentDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 3650),
      ),
    );
    setState(() {
      dueDate = date;
    });
  }

  void onProfileCreate() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      profileC.createProfile(
        user.uid,
        nameC.text ?? '',
        profileImage ?? File(''),
        user.email ?? '',
        phoneC.text.isNotEmpty ? '+$countryCode${phoneC.text}' : '',
        countryName,
        stateC.text,
        cityC.text,
        babySex ?? 'Unknown',
        dueDate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundShapes(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            PageView(
              controller: pageC,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                CreateProfileStep1(
                  nameC: nameC,
                  onImagePick: onImagePick,
                  image: profileImage,
                ),
                CreateProfileStep2(
                  phoneC: phoneC,
                  countryName: countryName,
                  countryCode: countryCode,
                  countryFlag: countryFlag,
                  stateC: stateC,
                  cityC: cityC,
                  onCountrySelect: onCountrySelect,
                  onBabySexSelect: onBabySexSelect,
                  babySex: babySex,
                  onDatePickerTap: onDatePickerTap,
                  dueDate: dueDate,
                ),
              ],
            ),
            Container(
              height: 86.h,
              padding: EdgeInsets.only(top: 34.h),
              // color: AppColors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 46.w,
                    child: pageIndex == 1
                        ? IconButton(
                            onPressed: () async {
                              await pageC.animateToPage(
                                0,
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                              );
                              setState(() {
                                pageIndex = 0;
                              });
                            },
                            icon: SvgPicture.asset(Assets.chevronLeft),
                          )
                        : null,
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      'Complete your profile',
                      style: appTextStyle(
                        size: 18,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 46.w),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          margin: EdgeInsets.only(bottom: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                return AppButton(
                  text: pageIndex == 0 ? 'Next' : 'Save',
                  width: double.maxFinite,
                  margin: EdgeInsets.symmetric(horizontal: 70.w),
                  loading: !profileC.skipping.value &&
                      profileC.creatingProfile.value,
                  radius: 16,
                  onPressed:
                      profileC.skipping.value && profileC.creatingProfile.value
                          ? null
                          : () async {
                              if (pageIndex == 0) {
                                profileC.name.value = nameC.text.trim();
                                profileC.image.value = profileImage ?? File('');
                                await pageC.animateToPage(
                                  1,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                                setState(() {
                                  pageIndex = 1;
                                });
                              } else {
                                profileC.skipping.value = false;
                                onProfileCreate();
                              }
                            },
                );
              }),
              SizedBox(height: 10.h),
              Obx(() {
                return AppButton(
                  text: 'Skip for Now',
                  width: double.maxFinite,
                  margin: EdgeInsets.symmetric(horizontal: 70.w),
                  backgroundColor: AppColors.lightPrimary,
                  textColor: AppColors.primary,
                  loadingColor: AppColors.primary,
                  loading:
                      profileC.skipping.value && profileC.creatingProfile.value,
                  radius: 16,
                  onPressed:
                      !profileC.skipping.value && profileC.creatingProfile.value
                          ? null
                          : () {
                              profileC.skipping.value = true;
                              onProfileCreate();
                            },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class CreateProfileStep1 extends StatelessWidget {
  const CreateProfileStep1({
    super.key,
    required this.nameC,
    this.onImagePick,
    this.image,
  });

  final TextEditingController nameC;
  final Function()? onImagePick;
  final File? image;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 130.h),
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              Container(
                height: 100.h,
                width: 100.h,
                decoration: BoxDecoration(
                  color: AppColors.greyButton,
                  borderRadius: BorderRadius.circular(100.r),
                  image: image != null
                      ? DecorationImage(
                          image: FileImage(image!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
              ),
              GestureDetector(
                onTap: onImagePick,
                child: Container(
                  height: 34.h,
                  width: 34.h,
                  padding: EdgeInsets.all(7.w),
                  decoration: BoxDecoration(
                    color: AppColors.secondary2,
                    borderRadius: BorderRadius.circular(100.r),
                    border: Border.all(
                      width: 3.5.sp,
                      color: AppColors.white,
                    ),
                  ),
                  child: SvgPicture.asset(
                    Assets.addIcon,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 70.h),
          AppTextField(
            controller: nameC,
            inputType: TextInputType.text,
            icon: Assets.userIcon,
            hint: 'Name',
          ),
        ],
      ),
    );
  }
}

class CreateProfileStep2 extends StatelessWidget {
  const CreateProfileStep2({
    super.key,
    required this.phoneC,
    required this.countryName,
    required this.countryCode,
    required this.countryFlag,
    required this.stateC,
    required this.cityC,
    required this.onCountrySelect,
    required this.onBabySexSelect,
    this.babySex,
    this.onDatePickerTap,
    this.dueDate,
  });

  final TextEditingController phoneC;
  final String countryName;
  final String countryCode;
  final String countryFlag;
  final TextEditingController stateC;
  final TextEditingController cityC;
  final Function(Country) onCountrySelect;
  final Function(String?)? onBabySexSelect;
  final String? babySex;
  final Function()? onDatePickerTap;
  final DateTime? dueDate;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 130.h),
          AppTextField(
            controller: phoneC,
            inputType: TextInputType.number,
            contentPadding: EdgeInsets.only(left: 10.w),
            hint: 'Phone',
            leading: GestureDetector(
              onTap: () {
                showCountryPicker(
                  context: context,
                  showPhoneCode: true,
                  showSearch: false,
                  countryListTheme: CountryListThemeData(
                    bottomSheetHeight: 500.h,
                    borderRadius: BorderRadius.circular(20.r),
                    padding: EdgeInsets.only(top: 10.h),
                  ),
                  onSelect: onCountrySelect,
                );
              },
              child: Container(
                color: AppColors.white,
                child: Row(
                  children: [
                    Text(
                      countryFlag,
                      softWrap: true,
                      style: appTextStyle(size: 20, height: 1),
                    ),
                    SizedBox(width: 8.w),
                    Text('+$countryCode', style: appTextStyle()),
                    SizedBox(width: 10.w),
                    Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: 8.5.h),
                      color: AppColors.borderColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 18.h),
          AppTextField(
            inputType: TextInputType.text,
            contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
            hint: countryName,
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: stateC,
                  inputType: TextInputType.text,
                  margin: EdgeInsets.only(left: 30.w, right: 6.w),
                  contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                  hint: 'State',
                ),
              ),
              Expanded(
                child: AppTextField(
                  controller: cityC,
                  inputType: TextInputType.text,
                  margin: EdgeInsets.only(right: 30.w, left: 6.w),
                  contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                  hint: 'City',
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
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
          SizedBox(height: 18.h),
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
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

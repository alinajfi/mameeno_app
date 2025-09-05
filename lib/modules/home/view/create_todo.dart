import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/app_textfield.dart';
import 'package:motherly/modules/home/controller/todos_controller.dart';

class CreateTodo extends StatefulWidget {
  const CreateTodo({
    super.key,
    this.id,
    this.title,
    this.desc,
    this.dueDate,
    this.update,
    this.fromTodos,
  });

  final String? id;
  final String? title;
  final String? desc;
  final DateTime? dueDate;
  final bool? update;
  final bool? fromTodos;

  @override
  State<CreateTodo> createState() => _CreateTodoState();
}

class _CreateTodoState extends State<CreateTodo> {
  final SubscriptionService subC = Get.find();
  DateTime? dueDate;
  TodosController todoC = Get.find();
  TextEditingController titleC = TextEditingController();
  TextEditingController descC = TextEditingController();

  final bool _usePaymentSystem = false;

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

  void editData() {
    if (widget.title != null) {
      titleC.text = widget.title ?? '';
    }
    if (widget.desc != null) {
      descC.text = widget.desc ?? '';
    }
    if (widget.dueDate != null) {
      dueDate = widget.dueDate;
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    editData();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        minHeight: 300.h,
        maxHeight: 650.h,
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
              'Create a Task',
              style: appTextStyle(
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 26.h),
            _usePaymentSystem
                ? Obx(() {
                    return !subC.isPro.value
                        ? Padding(
                            padding: EdgeInsets.only(bottom: 12.h, top: 40.h),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      Assets.lockIcon,
                                      width: 12.w,
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      'Upgrade to premium   ',
                                      style: appTextStyle(
                                        size: 13,
                                        color: AppColors.bodyColor,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                AppButton(
                                  height: 34.h,
                                  text: 'Upgrade',
                                  onPressed: () => subC.showPaywall(),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              AppTextField(
                                hint: 'Title',
                                controller: titleC,
                              ),
                              SizedBox(height: 22.h),
                              IntrinsicHeight(
                                child: Container(
                                  constraints: BoxConstraints(
                                    minHeight: 52.h,
                                    maxHeight: 200.h,
                                  ),
                                  child: AppTextField(
                                    hint: 'Description',
                                    controller: descC,
                                    maxLines: null,
                                    expandable: true,
                                    contentPadding: EdgeInsets.only(
                                        top: 12.h, bottom: 12.h),
                                  ),
                                ),
                              ),
                              SizedBox(height: 22.h),
                              AppTextField(
                                enabled: false,
                                hint: dueDate != null
                                    ? '${dueDate?.day.toString().padLeft(2, '0')}-${dueDate?.month.toString().padLeft(2, '0')}-${dueDate?.year}'
                                    : 'Due Date',
                                trailing: Padding(
                                  padding:
                                      EdgeInsets.only(right: 6.w, top: 4.h),
                                  child: SvgPicture.asset(Assets.calendarIcon),
                                ),
                                onTap: onDatePickerTap,
                              ),
                              SizedBox(height: 126.h),
                              Obx(() {
                                return AppButton(
                                  text: widget.update == true
                                      ? 'Update'
                                      : 'Create',
                                  width: double.maxFinite,
                                  margin:
                                      EdgeInsets.symmetric(horizontal: 70.w),
                                  backgroundColor: AppColors.primary,
                                  textColor: AppColors.white,
                                  loading: todoC.creatingTodo.value,
                                  radius: 16,
                                  onPressed: () {
                                    if (titleC.text.isNotEmpty &&
                                        dueDate != null) {
                                      if (widget.update == true) {
                                        todoC.updateTodo(
                                          widget.id ?? '',
                                          titleC.text.trim(),
                                          descC.text.trim(),
                                          dueDate!,
                                        );
                                      } else {
                                        todoC.createTodo(
                                          titleC.text.trim(),
                                          descC.text.trim(),
                                          dueDate!,
                                          fromTodos: widget.fromTodos,
                                        );
                                      }
                                    }
                                  },
                                );
                              }),
                              SizedBox(height: 22.h),
                            ],
                          );
                  })
                : Column(
                    children: [
                      AppTextField(
                        hint: 'Title',
                        controller: titleC,
                      ),
                      SizedBox(height: 22.h),
                      IntrinsicHeight(
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: 52.h,
                            maxHeight: 200.h,
                          ),
                          child: AppTextField(
                            hint: 'Description',
                            controller: descC,
                            maxLines: null,
                            expandable: true,
                            contentPadding:
                                EdgeInsets.only(top: 12.h, bottom: 12.h),
                          ),
                        ),
                      ),
                      SizedBox(height: 22.h),
                      AppTextField(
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
                      SizedBox(height: 126.h),
                      Obx(() {
                        return AppButton(
                          text: widget.update == true ? 'Update' : 'Create',
                          width: double.maxFinite,
                          margin: EdgeInsets.symmetric(horizontal: 70.w),
                          backgroundColor: AppColors.primary,
                          textColor: AppColors.white,
                          loading: todoC.creatingTodo.value,
                          radius: 16,
                          onPressed: () {
                            if (titleC.text.isNotEmpty && dueDate != null) {
                              if (widget.update == true) {
                                todoC.updateTodo(
                                  widget.id ?? '',
                                  titleC.text.trim(),
                                  descC.text.trim(),
                                  dueDate!,
                                );
                              } else {
                                todoC.createTodo(
                                  titleC.text.trim(),
                                  descC.text.trim(),
                                  dueDate!,
                                  fromTodos: widget.fromTodos,
                                );
                              }
                            }
                          },
                        );
                      }),
                      SizedBox(height: 22.h),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

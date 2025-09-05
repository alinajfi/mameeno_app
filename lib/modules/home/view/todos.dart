import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/home/controller/todos_controller.dart';
import 'package:motherly/modules/home/view/create_todo.dart';

class Todos extends StatelessWidget {
  Todos({super.key});

  final TodosController todoC = Get.find();
  final isIos = Platform.isIOS;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Container(
            height: 112.h,
            width: double.maxFinite,
            margin: EdgeInsets.only(top: topPadding.h + 14.h),
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderColor,
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: SvgPicture.asset(Assets.chevronLeft),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 3.h),
                      child: Text(
                        'TO DOs',
                        style: appTextStyle(
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 44.w),
                  ],
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  height: 36.h,
                  child: ListView(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    children: List.generate(3, (index) {
                      final titles = ['Pending', 'In Progress', 'Completed'];
                      final topics = ['open', 'in_progress', 'completed'];
                      return GestureDetector(
                        onTap: () {
                          todoC.selectedTab.value = topics[index];
                        },
                        child: Obx(() {
                          return Container(
                            alignment: Alignment.center,
                            height: 36.h,
                            margin: EdgeInsets.only(right: 8.w),
                            padding: EdgeInsets.symmetric(
                                horizontal: index != 0 ? 20.w : 26.w),
                            decoration: BoxDecoration(
                              color: todoC.selectedTab.value == topics[index]
                                  ? AppColors.primary
                                  : AppColors.lightPrimary,
                              borderRadius: BorderRadius.circular(50.r),
                            ),
                            child: Text(
                              titles[index],
                              style: appTextStyle(
                                weight: FontWeight.w500,
                                color: todoC.selectedTab.value == topics[index]
                                    ? AppColors.white
                                    : AppColors.primary,
                              ),
                            ),
                          );
                        }),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            return Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: todoC.getTodos(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 1.5,
                          ),
                        ),
                      );
                    } else if (snapshot.hasError) {
                      print(snapshot.error.toString());
                      return Center(
                        child: Text(
                          'Error Loading Tasks!',
                          style: appTextStyle(
                            weight: FontWeight.w500,
                          ),
                        ),
                      );
                    } else if (snapshot.data?.size == 0) {
                      return Center(
                        child: Text(
                          todoC.selectedTab.value == 'open'
                              ? 'No task has been created!'
                              : todoC.selectedTab.value == 'in_progress'
                                  ? 'There are no tasks in progress\nat the moment!'
                                  : 'There are no completed tasks\nat the moment!',
                          textAlign: TextAlign.center,
                          style: appTextStyle(
                            weight: FontWeight.w500,
                          ),
                        ),
                      );
                    } else {
                      final data = snapshot.data?.docs ?? [];
                      return ListView(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 20.h),
                        children: List.generate(
                          data.length,
                          (index) {
                            return GestureDetector(
                              onTap: () {
                                showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (context) {
                                      return CreateTodo(
                                        id: data[index].id,
                                        title: data[index]['title'],
                                        desc: data[index]['description'],
                                        dueDate:
                                            data[index]['dueDate'].toDate(),
                                        update: true,
                                      );
                                    });
                              },
                              child: Container(
                                width: double.maxFinite,
                                margin: EdgeInsets.only(bottom: 14.h),
                                padding: EdgeInsets.only(
                                  left: 16.w,
                                  right: 4.w,
                                  top: 4.h,
                                  bottom: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.taskContainerColor,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Task ${index + 1}: ${data[index]['title']}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: appTextStyle(
                                              weight: FontWeight.w700,
                                              color: AppColors.bodyColor,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        PopupMenuButton(
                                          padding: EdgeInsets.zero,
                                          color: AppColors.white,
                                          onSelected: (value) {
                                            if (value == 'delete') {
                                              todoC.deleteTodo(data[index].id);
                                            } else {
                                              todoC.updateStatus(
                                                data[index].id,
                                                value,
                                              );
                                            }
                                          },
                                          itemBuilder: (context) {
                                            return [
                                              PopupMenuItem(
                                                value: 'in_progress',
                                                child: Text(
                                                  'In Progress',
                                                  style: appTextStyle(),
                                                ),
                                              ),
                                              PopupMenuItem(
                                                value: 'completed',
                                                child: Text(
                                                  'Completed',
                                                  style: appTextStyle(),
                                                ),
                                              ),
                                              PopupMenuItem(
                                                value: 'delete',
                                                child: Text(
                                                  'Delete',
                                                  style: appTextStyle(),
                                                ),
                                              ),
                                            ];
                                          },
                                          // icon: Container(
                                          //   height: 24.h,
                                          //   width: 24.h,
                                          //   margin: EdgeInsets.only(top: 3.h),
                                          //   child: SvgPicture.asset(
                                          //     Assets.filterIcon,
                                          //   ),
                                          // ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 0.h),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          Assets.clockIcon,
                                        ),
                                        SizedBox(width: 7.w),
                                        Text(
                                          todoC.formatTimestamp(
                                            data[index]['dueDate'],
                                          ),
                                          style: appTextStyle(
                                            color: AppColors.primary,
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                  }),
            );
          }),
        ],
      ),
      floatingActionButton: GestureDetector(
        onTap: () {
          showModalBottomSheet(
              context: context,
              isDismissible: todoC.creatingTodo.value == false,
              isScrollControlled: true,
              builder: (context) {
                return const CreateTodo(
                  fromTodos: true,
                );
              });
        },
        child: Container(
          height: 56.w,
          width: 56.w,
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: SvgPicture.asset(
            Assets.addIcon,
          ),
        ),
      ),
    );
  }
}

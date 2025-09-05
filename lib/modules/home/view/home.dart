import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/utils/lifecycle_handler.dart';
import 'package:motherly/core/widgets/app_button.dart';
import 'package:motherly/core/widgets/inner_circle_widget.dart';
import 'package:motherly/core/widgets/profile_appbar.dart';
import 'package:motherly/modules/auth/controller/auth_controller.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/home/controller/modules_controller.dart';
import 'package:motherly/modules/home/controller/todos_controller.dart';
import 'package:motherly/modules/home/view/create_todo.dart';
import 'package:motherly/modules/home/view/module_topics.dart';
import 'package:motherly/modules/home/view/todos.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final LifecycleHandler _lifecycleHandler = LifecycleHandler();
  final HomeController homeC = Get.find();
  final TodosController todoC = Get.put(TodosController());
  final ModulesController moduleC = Get.put(ModulesController());
  final AuthController authC = Get.find();
  final SubscriptionService subC = Get.find();

  final bool _usePaymentSystem = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(_lifecycleHandler);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_lifecycleHandler);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const ProfileAppBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 18.h),
                  Container(
                    height: 131.h,
                    width: double.maxFinite,
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: AppColors.homeTopContainer,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 24.h, left: 20.w),
                          child: Text(
                            'Your Body. Your Baby.\nYour Way.',
                            style: appTextStyle(
                              size: 16,
                              weight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 4.h, bottom: 4.h),
                          child: SvgPicture.asset(
                            Assets.homeWelcomeImage,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 26.h),
                  // Modules
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MODULES',
                          style: appTextStyle(
                            size: 18,
                            weight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: moduleC.getModules(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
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
                              return Center(
                                child: Text(
                                  'Error Loading Modules!',
                                  style: appTextStyle(
                                    weight: FontWeight.w500,
                                  ),
                                ),
                              );
                            } else {
                              final modules = snapshot.data?.docs ?? [];

                              return SizedBox(
                                height: 110.h,
                                child: GridView.builder(
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: modules.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisExtent: 46,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 12,
                                  ),
                                  itemBuilder: (_, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        Get.to(
                                          () => ModuleTopics(
                                            id: modules[index].id,
                                            title: modules[index]['name'] ?? '',
                                            intro: modules[index]
                                                    ['introduction'] ??
                                                '',
                                          ),
                                        );
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.circleInviteButton,
                                          borderRadius:
                                              BorderRadius.circular(16.r),
                                        ),
                                        child: Text(
                                          modules[index]['name'] ?? '',
                                          style: appTextStyle(),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Todos
                  Container(
                    constraints: BoxConstraints(minHeight: 148.h),
                    width: double.maxFinite,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          spreadRadius: 7,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'TO DOs',
                              style: appTextStyle(
                                size: 18,
                                weight: FontWeight.w700,
                              ),
                            ),
                            // Obx(() {
                            //   return subC.isPro.value
                            //       ? GestureDetector(
                            //           onTap: () {
                            //             Get.to(() => Todos());
                            //           },
                            //           child: Text(
                            //             'See All',
                            //             style: appTextStyle(
                            //               size: 12,
                            //               weight: FontWeight.w700,
                            //               color: AppColors.secondary2,
                            //             ),
                            //           ),
                            //         )
                            //       : const SizedBox();
                            // })
                            _usePaymentSystem
                                ? Obx(() {
                                    return subC.isPro.value
                                        ? GestureDetector(
                                            onTap: () {
                                              Get.to(() => Todos());
                                            },
                                            child: Text(
                                              'See All',
                                              style: appTextStyle(
                                                size: 12,
                                                weight: FontWeight.w700,
                                                color: AppColors.secondary2,
                                              ),
                                            ),
                                          )
                                        : const SizedBox();
                                  })
                                : GestureDetector(
                                    onTap: () {
                                      Get.to(() => Todos());
                                    },
                                    child: Text(
                                      'See All',
                                      style: appTextStyle(
                                        size: 12,
                                        weight: FontWeight.w700,
                                        color: AppColors.secondary2,
                                      ),
                                    ),
                                  )
                          ],
                        ),
                        _usePaymentSystem
                            ? Obx(() {
                                return !subC.isPro.value
                                    ? Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12.0),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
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
                                              onPressed: () =>
                                                  subC.showPaywall(),
                                            ),
                                          ],
                                        ),
                                      )
                                    : StreamBuilder<
                                            QuerySnapshot<
                                                Map<String, dynamic>>>(
                                        stream: todoC.getLastTodo(),
                                        builder: (context, snapshot) {
                                          if (snapshot.connectionState ==
                                              ConnectionState.waiting) {
                                            return Center(
                                              child: SizedBox(
                                                height: 20.h,
                                                width: 20.h,
                                                child:
                                                    const CircularProgressIndicator(
                                                  color: AppColors.primary,
                                                  strokeWidth: 1.5,
                                                ),
                                              ),
                                            );
                                          } else if (snapshot.hasError) {
                                            print(snapshot.error.toString());
                                            return Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 36.h),
                                              child: Center(
                                                child: Text(
                                                  'Error Loading Task!',
                                                  style: appTextStyle(
                                                    weight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            );
                                          } else {
                                            final todos =
                                                snapshot.data?.docs ?? [];
                                            if (todos.isNotEmpty) {
                                              return Column(
                                                children: List.generate(
                                                    todos.length, (index) {
                                                  return GestureDetector(
                                                    onTap: () {
                                                      showModalBottomSheet(
                                                        context: context,
                                                        isScrollControlled:
                                                            true,
                                                        builder: (context) {
                                                          return CreateTodo(
                                                            id: todos[index].id,
                                                            title: todos[index]
                                                                ['title'],
                                                            desc: todos[index]
                                                                ['description'],
                                                            dueDate: todos[
                                                                        index]
                                                                    ['dueDate']
                                                                .toDate(),
                                                            update: true,
                                                          );
                                                        },
                                                      );
                                                    },
                                                    child: Container(
                                                      height: 74.h,
                                                      width: double.maxFinite,
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                        horizontal: 16.w,
                                                        vertical: 13.h,
                                                      ),
                                                      margin: EdgeInsets.only(
                                                          top: 6.h),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .taskContainerColor,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16.r),
                                                      ),
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  'Recent: ${todos[index]['title']}',
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style:
                                                                      appTextStyle(
                                                                    size: 14,
                                                                    weight:
                                                                        FontWeight
                                                                            .w700,
                                                                    color: AppColors
                                                                        .bodyColor,
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  width: 8.w),
                                                              Text(
                                                                todos[index][
                                                                            'status'] ==
                                                                        'open'
                                                                    ? 'Pending'
                                                                    : todos[index]['status'] ==
                                                                            'in_progress'
                                                                        ? 'In Progress'
                                                                        : 'Completed',
                                                                style:
                                                                    appTextStyle(
                                                                  size: 12,
                                                                  weight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: AppColors
                                                                      .secondary1,
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                          Row(
                                                            children: [
                                                              SvgPicture.asset(
                                                                Assets
                                                                    .clockIcon,
                                                              ),
                                                              SizedBox(
                                                                  width: 7.w),
                                                              Text(
                                                                todoC
                                                                    .formatTimestamp(
                                                                  todos[index][
                                                                      'dueDate'],
                                                                ),
                                                                style:
                                                                    appTextStyle(
                                                                  color: AppColors
                                                                      .primary,
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                }),
                                              );
                                            } else {
                                              return Padding(
                                                padding: EdgeInsets.only(
                                                    bottom: 36.h),
                                                child: Text(
                                                  'No task has been created yet!',
                                                  style: appTextStyle(
                                                    weight: FontWeight.w400,
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        });
                              })
                            : StreamBuilder<
                                    QuerySnapshot<Map<String, dynamic>>>(
                                stream: todoC.getLastTodo(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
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
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 36.h),
                                      child: Center(
                                        child: Text(
                                          'Error Loading Task!',
                                          style: appTextStyle(
                                            weight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    final todos = snapshot.data?.docs ?? [];
                                    if (todos.isNotEmpty) {
                                      return Column(
                                        children: List.generate(todos.length,
                                            (index) {
                                          return GestureDetector(
                                            onTap: () {
                                              showModalBottomSheet(
                                                context: context,
                                                isScrollControlled: true,
                                                builder: (context) {
                                                  return CreateTodo(
                                                    id: todos[index].id,
                                                    title: todos[index]
                                                        ['title'],
                                                    desc: todos[index]
                                                        ['description'],
                                                    dueDate: todos[index]
                                                            ['dueDate']
                                                        .toDate(),
                                                    update: true,
                                                  );
                                                },
                                              );
                                            },
                                            child: Container(
                                              height: 74.h,
                                              width: double.maxFinite,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 16.w,
                                                vertical: 13.h,
                                              ),
                                              margin: EdgeInsets.only(top: 6.h),
                                              decoration: BoxDecoration(
                                                color: AppColors
                                                    .taskContainerColor,
                                                borderRadius:
                                                    BorderRadius.circular(16.r),
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          'Recent: ${todos[index]['title']}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: appTextStyle(
                                                            size: 14,
                                                            weight:
                                                                FontWeight.w700,
                                                            color: AppColors
                                                                .bodyColor,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 8.w),
                                                      Text(
                                                        todos[index][
                                                                    'status'] ==
                                                                'open'
                                                            ? 'Pending'
                                                            : todos[index][
                                                                        'status'] ==
                                                                    'in_progress'
                                                                ? 'In Progress'
                                                                : 'Completed',
                                                        style: appTextStyle(
                                                          size: 12,
                                                          weight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .secondary1,
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      SvgPicture.asset(
                                                        Assets.clockIcon,
                                                      ),
                                                      SizedBox(width: 7.w),
                                                      Text(
                                                        todoC.formatTimestamp(
                                                          todos[index]
                                                              ['dueDate'],
                                                        ),
                                                        style: appTextStyle(
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                      );
                                    } else {
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 36.h),
                                        child: Text(
                                          'No task has been created yet!',
                                          style: appTextStyle(
                                            weight: FontWeight.w400,
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                }),
                      ],
                    ),
                  ),

                  SizedBox(height: 26.h),
                  const InnerCircleWidget(),
                  SizedBox(height: 110.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

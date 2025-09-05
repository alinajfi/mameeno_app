import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:motherly/core/services/subscription_service/subscription_service.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/assets.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/core/widgets/like_button.dart';
import 'package:motherly/modules/home/controller/home_controller.dart';
import 'package:motherly/modules/home/controller/modules_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class ModuleTopicDetail extends StatelessWidget {
  ModuleTopicDetail({
    super.key,
    required this.title,
    required this.moduleId,
    required this.moduleName,
    required this.topicId,
    required this.description,
    required this.image,
    required this.index,
  });
  final String moduleId;
  final String moduleName;
  final String topicId;
  final String title;
  final String description;
  final String image;
  final int index;

  final SubscriptionService subC = Get.find();

  final isIos = Platform.isIOS;
  final pageController = PageController();
  final HomeController homeC = Get.find();
  final ModulesController moduleC = Get.find();
  final int listLength = 4;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top - (isIos ? 16.h : 0);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 68.h,
            width: double.maxFinite,
            margin: EdgeInsets.only(top: topPadding.h + 6.h),
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderColor,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Get.back(),
                  icon: SvgPicture.asset(Assets.chevronLeft),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 0.h, right: 6.w),
                    child: Text(
                      '$moduleName | $title',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appTextStyle(
                        size: 14.sp,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title ?? '',
                          style: appTextStyle(
                            color: AppColors.primary,
                            size: 16,
                            weight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          description ?? '',
                          style: appTextStyle(
                            color: AppColors.bodyColor,
                            size: 14,
                            weight: FontWeight.w400,
                            height: 1.55.h,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 15),
                          height: 181.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.borderColor,
                            borderRadius: BorderRadius.circular(16.r),
                            image: DecorationImage(
                              image: NetworkImage(image),
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Divider(
                    color: AppColors.borderColor,
                    height: 20.h,
                  ),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: moduleC.getOptions(moduleId ?? "", topicId ?? ''),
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
                        return Center(
                          child: Text(
                            'Error Loading Options!',
                            style: appTextStyle(
                              weight: FontWeight.w500,
                            ),
                          ),
                        );
                      } else {
                        final options = snapshot.data?.docs ?? [];
                        return ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 0.h,
                          ),
                          children: List.generate(options.length, (index) {
                            return GestureDetector(
                              onTap: () {
                                showModalBottomSheet(
                                    context: context,
                                    backgroundColor: AppColors.white,
                                    isScrollControlled: true,
                                    constraints: BoxConstraints(
                                      minHeight: 500.h,
                                      maxHeight: 700.h,
                                    ),
                                    builder: (context) {
                                      return OptionSheet(
                                        moduleTitle: moduleName,
                                        topicTitle: title,
                                        topicImage: image,
                                        option: options[index],
                                        isPro: subC.isPro.value,
                                      );
                                    });
                              },
                              child: Container(
                                height: 76.h,
                                width: double.maxFinite,
                                color: AppColors.white,
                                margin: EdgeInsets.only(bottom: 0.h),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${index + 1}. ${options[index]['title'] ?? ''}',
                                      style: appTextStyle(
                                        size: 16,
                                        color: AppColors.secondary1,
                                        weight: FontWeight.w500,
                                        height: 1.5.h,
                                      ),
                                    ),
                                    Text(
                                      options[index]['description'] ?? '',
                                      maxLines: 1,
                                      style: appTextStyle(
                                        color: AppColors.bodyColor,
                                        size: 12,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          }),
                        );
                        // return SizedBox(
                        //   height: 500.h,
                        //   child: PageView.builder(
                        //     controller: pageController,
                        //     itemCount: options.length,
                        //     itemBuilder: (context, index) {
                        //       return Stack(
                        //         alignment: Alignment.center,
                        //         children: [
                        //           Container(
                        //             margin: EdgeInsets.symmetric(
                        //                 horizontal: 30.w, vertical: 20.h),
                        //             padding: EdgeInsets.symmetric(
                        //                 horizontal: 17.w, vertical: 16.h),
                        //             decoration: BoxDecoration(
                        //               borderRadius: BorderRadius.circular(16.r),
                        //               border: Border.all(
                        //                 width: 2,
                        //                 color: AppColors.borderColor,
                        //               ),
                        //             ),
                        //             child: Column(
                        //               crossAxisAlignment:
                        //                   CrossAxisAlignment.stretch,
                        //               children: [
                        //                 Text(
                        //                   '${options[index]['title']}',
                        //                   maxLines: 2,
                        //                   style: appTextStyle(
                        //                     size: 16,
                        //                     weight: FontWeight.w500,
                        //                     color: AppColors.titleColor,
                        //                   ),
                        //                 ),
                        //                 SizedBox(height: 10.h),
                        //                 Text(
                        //                   options[index]['description'] ?? '',
                        //                   maxLines: 14,
                        //                   overflow: TextOverflow.ellipsis,
                        //                   style: appTextStyle(
                        //                     color: AppColors.bodyColor,
                        //                     size: 14,
                        //                     weight: FontWeight.w400,
                        //                     height: 1.55.h,
                        //                   ),
                        //                 ),
                        //                 const Spacer(),
                        //                 GestureDetector(
                        //                   onTap: () {
                        //                     showModalBottomSheet(
                        //                         context: context,
                        //                         backgroundColor:
                        //                             AppColors.white,
                        //                         isScrollControlled: true,
                        //                         constraints: BoxConstraints(
                        //                           minHeight: 500.h,
                        //                           maxHeight: 700.h,
                        //                         ),
                        //                         builder: (context) {
                        //                           return OptionSheet(
                        //                             moduleTitle: moduleName,
                        //                             topicTitle: title,
                        //                             topicImage: image,
                        //                             option: options[index],
                        //                             isPro: subC.isPro.value,
                        //                           );
                        //                         });
                        //                   },
                        //                   child: Text(
                        //                     'View More',
                        //                     style: appTextStyle(
                        //                       size: 16,
                        //                       weight: FontWeight.w500,
                        //                       color: AppColors.primary,
                        //                     ),
                        //                   ),
                        //                 ),
                        //               ],
                        //             ),
                        //           ),
                        //           Row(
                        //             mainAxisAlignment:
                        //                 MainAxisAlignment.spaceBetween,
                        //             children: [
                        //               //first index
                        //               index == 0
                        //                   ? const SizedBox()
                        //                   : GestureDetector(
                        //                       onTap: () {
                        //                         pageController.previousPage(
                        //                           duration: const Duration(
                        //                               milliseconds: 300),
                        //                           curve: Curves.linear,
                        //                         );
                        //                       },
                        //                       child: Padding(
                        //                         padding:
                        //                             const EdgeInsets.all(12),
                        //                         child: SvgPicture.asset(
                        //                             Assets.chevronLeft),
                        //                       ),
                        //                     ),
                        //               //last index
                        //               index == options.length - 1
                        //                   ? const SizedBox()
                        //                   : GestureDetector(
                        //                       onTap: () {
                        //                         pageController.nextPage(
                        //                           duration: const Duration(
                        //                               milliseconds: 300),
                        //                           curve: Curves.linear,
                        //                         );
                        //                       },
                        //                       child: Padding(
                        //                         padding:
                        //                             const EdgeInsets.all(12),
                        //                         child: SvgPicture.asset(
                        //                             Assets.chevronRight),
                        //                       ),
                        //                     ),
                        //             ],
                        //           )
                        //         ],
                        //       );
                        //     },
                        //   ),
                        // );
                      }
                    },
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class OptionSheet extends StatefulWidget {
  const OptionSheet({
    super.key,
    required this.option,
    required this.isPro,
    required this.moduleTitle,
    required this.topicTitle,
    required this.topicImage,
  });

  final String moduleTitle;
  final String topicTitle;
  final String topicImage;
  final dynamic option;
  final bool isPro;

  @override
  State<OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<OptionSheet> {
  ModulesController moduleC = Get.find();
  bool added = false;

  void checkAdded(String id) async {
    bool success = await moduleC.checkAdded(id);
    print('Success: $success');
    setState(() {
      added = success;
    });
  }

  Future<void> openLink(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  void initState() {
    super.initState();
    checkAdded(widget.option.id);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              child: Container(
                height: 2.sp,
                width: 36.sp,
                decoration: BoxDecoration(
                  color: AppColors.grey,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              '${widget.option['title']}',
              style: appTextStyle(
                size: 16,
                weight: FontWeight.w500,
                color: AppColors.titleColor,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              widget.option['description'] ?? '',
              style: appTextStyle(
                color: AppColors.bodyColor,
                size: 14,
                weight: FontWeight.w400,
                height: 1.55.h,
              ),
            ),
            SizedBox(height: 16.h),
            Visibility(
              visible: widget.option['links'].length > 0,
              child: Text(
                'Further Resources',
                style: appTextStyle(
                  size: 16,
                  weight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                right: 16.w,
                top: 5.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(widget.option['links'].length, (index) {
                  return GestureDetector(
                    onTap: () {
                      openLink(widget.option['links'][index]['link']);
                      // showDialog(
                      //   barrierDismissible: false,
                      //   context: context,
                      //   builder: (context) {
                      //     return const ModuleSocielLinksPopup(
                      //       linkList: [
                      //         'https://www.youtube.com/watch?v=0kQ5HYn_c',
                      //         'https://www.youtube.com/watch?v=0kQ5deHYn_c',
                      //         'https://wwwHYn_c',
                      //       ],
                      //       title: 'Further Resources',
                      //     );
                      //   },
                      // );
                    },
                    child: Text(
                      widget.option['links'][index]['name'],
                      style: appTextStyle(
                        size: 15,
                        color: AppColors.secondary1,
                        decoration: TextDecoration.underline,
                        weight: FontWeight.w500,
                        height: 1.7.sp,
                      ),
                    ),
                  );
                }),
              ),
            ),
            SizedBox(height: 30.h),
            widget.isPro
                ? Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Add To - ',
                          style: appTextStyle(
                            color: AppColors.primary,
                            height: 1.55.h,
                          ),
                        ),
                        LikeButton(
                          isLiked: added,
                          onTap: (
                            bool isLiked,
                            AnimationController controller,
                          ) async {
                            controller
                                .reverse()
                                .then((value) => controller.forward());
                            if (added) {
                              await moduleC
                                  .removeFromAdded(widget.option.id)
                                  .then((value) {
                                setState(() {
                                  added = false;
                                });
                              });
                            } else {
                              await moduleC
                                  .addToMyWay(
                                widget.moduleTitle,
                                widget.topicTitle,
                                widget.topicImage,
                                widget.option,
                              )
                                  .then((value) {
                                setState(() {
                                  added = true;
                                });
                              });
                            }
                          },
                        ),
                        Text(
                          ' - My Way',
                          style: appTextStyle(
                            color: AppColors.primary,
                            size: 14,
                            height: 1.55.h,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(),
          ],
        ),
      ),
    );
  }
}

class ModuleSocielLinksPopup extends StatelessWidget {
  const ModuleSocielLinksPopup(
      {super.key, required this.linkList, required this.title});

  final List<String> linkList;
  final String title;

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      from: 50.h,
      child: Dialog(
        child: Container(
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: const Icon(
                    Icons.close,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 24.w, right: 24.w, bottom: 20.h),
                child: Column(
                  children: [
                    Text(
                      '$title Links',
                      textAlign: TextAlign.center,
                      style: appTextStyle(
                        size: 28,
                        color: AppColors.titleColor,
                        weight: FontWeight.w700,
                        height: 1.65,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Column(
                      children: linkList.asMap().entries.map(
                        (entry) {
                          int index = entry.key;
                          String link = entry.value;
                          return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${index + 1}.  ',
                                    style: appTextStyle(
                                      size: 15,
                                      height: 1.7,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      link,
                                      style: appTextStyle(
                                        size: 15,
                                        color: AppColors.secondary1,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ));
                        },
                      ).toList(),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

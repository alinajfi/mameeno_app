import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:motherly/core/utils/app_colors.dart';
import 'package:motherly/core/utils/global_methods.dart';
import 'package:motherly/modules/my_way/view/article_details.dart';

class MyWayArticlesListView extends StatelessWidget {
  const MyWayArticlesListView({
    super.key,
    required this.heading,
    required this.options,
  });
  final String heading;
  final List<dynamic> options;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 268.h,
      width: double.maxFinite,
      padding: EdgeInsets.symmetric(vertical: 20.w),
      margin: EdgeInsets.only(bottom: 26.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            spreadRadius: 3,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 30.w),
            child: Text(
              heading,
              style: appTextStyle(
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: ListView(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 23.w),
              children: List.generate(options.length, (index) {
                return GestureDetector(
                  onTap: () {
                    Get.to(() => ArticleDetails(
                          option: options[index],
                        ));
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 101.h,
                          width: 151.w,
                          decoration: BoxDecoration(
                            color: AppColors.borderColor,
                            borderRadius: BorderRadius.circular(
                              16.r,
                            ),
                            image: DecorationImage(
                              image: NetworkImage(
                                options[index]['topicImage'] ?? '',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: 151.w,
                          child: Text(
                            options[index]['topicTitle'] ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: appTextStyle(
                              size: 13,
                              weight: FontWeight.w500,
                              color: AppColors.secondary1,
                            ),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        SizedBox(
                          width: 151.w,
                          child: Text(
                            options[index]['option']['title'] ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: appTextStyle(
                              size: 14,
                              weight: FontWeight.w500,
                              color: AppColors.bodyColor,
                              height: 1.35,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

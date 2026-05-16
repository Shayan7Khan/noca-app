import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSearchBar extends StatelessWidget {
  const CustomSearchBar(
      {super.key,
      this.onFilterTap,
      this.includeFilter = false,
      this.filterIconColor});
  final dynamic onFilterTap;
  final bool includeFilter;
  final Color? filterIconColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 103.h,
      padding:
          EdgeInsets.only(left: 15.w, top: 45.h, bottom: 14.h, right: 15.w),
      decoration: const BoxDecoration(color: kWhiteColor),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                GoRouter.of(context).push(AppRoutes.searchPath);
              },
              child: Container(
                padding: EdgeInsets.only(left: 10.w, right: 0.w),
                height: 44.h,
                // width: 294.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: kCyanBlueColor,
                ),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  Image(
                      image: const AssetImage(kSearchImage),
                      width: 20.w,
                      height: 20.h),
                  SizedBox(width: 8.w),
                  Text(
                    // 'Search for a friend or post.',
                    'Search for a friend, event, etc',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: kGreyTextColor),
                  ),
                ]),
              ),
            ),
          ),
          if (includeFilter) ...[
            SizedBox(width: 7.w),
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                height: 44.h,
                width: 44.w,
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.r),
                  color: kCyanBlueColor,
                ),
                child: Image.asset(
                  kFilterImage,
                  color: filterIconColor,
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}

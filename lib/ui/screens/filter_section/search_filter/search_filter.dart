import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/screens/search_section/search_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchFilter extends StatelessWidget {
  const SearchFilter({
    super.key,
    required this.model,
  });
  final SearchViewModel model;

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder:
          (BuildContext context, void Function(void Function()) setState) =>
              Container(
        height: 379.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25.r),
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 18.h,
            ),
            Container(
              height: 5.h,
              width: 74.w,
              decoration: const BoxDecoration(
                color: kGainsColor,
              ),
            ),
            SizedBox(
              height: 13.h,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Filter by",
                    style: bodyTextStyle.copyWith(
                      color: kNileBlueColor,
                      fontSize: 18.sp,
                    ),
                  ),
                  InkWell(
                    onTap: () => GoRouter.of(context).pop(),
                    child: Image.asset(
                      kCancelIcon,
                      width: 20.w,
                      height: 20.h,
                      color: kNileBlueColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 13.h,
            ),
            const Divider(
              height: 0,
              color: kCyanBlueColor,
            ),
            Row(
              children: [
                ///type
                Container(
                  height: 306.h,
                  width: 137.w,
                  color: kCyanBlueColor,
                  child: Column(
                    children: [
                      TypeItem(
                        title: "Friends",
                        height: 53.h,
                        isSelected:
                            model.selectedFilterIndex == 1 ? true : false,
                        onTap: () {
                          setState(() {
                            model.updateSelectedFilterIndex(1);
                          });
                        },
                      ),
                      Divider(
                        height: 0.h,
                        color: kCyanBlueColor,
                      ),
                      TypeItem(
                        title: "Post Type",
                        height: 54.h,
                        isSelected:
                            model.selectedFilterIndex == 2 ? true : false,
                        onTap: () {
                          setState(() {
                            model.updateSelectedFilterIndex(2);
                          });
                        },
                      ),
                      Divider(
                        height: 0.h,
                        color: kCyanBlueColor,
                      ),
                      TypeItem(
                        title: "Location",
                        height: 54.h,
                        isSelected:
                            model.selectedFilterIndex == 3 ? true : false,
                        onTap: () {
                          setState(() {
                            model.updateSelectedFilterIndex(3);
                          });
                        },
                      ),
                      Divider(
                        height: 0.h,
                        color: kCyanBlueColor,
                      ),
                      TypeItem(
                        title: "Suggestions",
                        height: 54.h,
                        isSelected:
                            model.selectedFilterIndex == 4 ? true : false,
                        onTap: () {
                          setState(() {
                            model.updateSelectedFilterIndex(4);
                          });
                        },
                      ),
                      Divider(
                        height: 0.h,
                        color: kCyanBlueColor,
                      ),
                      TypeItem(
                        title: "Clear All",
                        height: 91.h,
                        isSelected:
                            model.selectedFilterIndex == 5 ? true : false,
                        onTap: () {
                          setState(() {
                            model.updateSelectedFilterIndex(5);

                            ///clear filters
                          });
                        },
                      ),
                    ],
                  ),
                ),

                ///result
                Container(
                  height: 306.h,
                  width: 238.w,
                  padding: EdgeInsets.only(left: 24.w, top: 18.h, right: 20.w),
                  child: Column(
                    children: [
                      Text(
                        "SHOW RESULTS WITH",
                        style: bodyTextStyle.copyWith(
                          color: kSlateGrayColor,
                          fontSize: 14.sp,
                          height: 1.2.h,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(
                        height: 24.h,
                      ),
                      model.selectedFilterIndex == 1
                          ? const FilterByFriends()
                          : model.selectedFilterIndex == 2
                              ? const FilterByPostType()
                              : model.selectedFilterIndex == 3
                                  ? const FilterByLocation()
                                  : model.selectedFilterIndex == 4
                                      ? const FilterBySuggestions()
                                      : Container(),
                      Expanded(child: Container()),
                      CustomButton(
                        text: "Apply",
                        onPressed: () {},
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FilterBySuggestions extends StatelessWidget {
  const FilterBySuggestions({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Text(
        "No Suggestions yet",
        style: bodyTextStyle.copyWith(
          color: kNileBlueColor,
        ),
      ),
    );
  }
}

class FilterByLocation extends StatelessWidget {
  const FilterByLocation({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Text(
        "No Locations yet",
        style: bodyTextStyle.copyWith(
          color: kNileBlueColor,
        ),
      ),
    );
  }
}

class FilterByPostType extends StatelessWidget {
  const FilterByPostType({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Text(
        "No Post Types yet",
        style: bodyTextStyle.copyWith(
          color: kNileBlueColor,
        ),
      ),
    );
  }
}

class FilterByFriends extends StatelessWidget {
  const FilterByFriends({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        ResultItem(
          title: 'No mutual friends',
          icon: kFriendsImage,
          value: true,
        ),
        ResultItem(
          title: 'Some mutual friends',
          icon: kFriendOfFriendImage,
          value: true,
        ),
        ResultItem(
          title: 'Best Friends',
          value: false,
          icon: kBestFriendsImage,
        ),
      ],
    );
  }
}

class ResultItem extends StatelessWidget {
  const ResultItem({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
  });
  final String title;
  final String icon;
  final bool value;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            if (icon != "noIcon")
              Image.asset(
                icon,
                width: 13.w,
                height: 12.h,
                color: kNileBlueColor,
              ),
            SizedBox(
              width: 15.w,
            ),
            Text(
              title,
              style: bodyTextStyle.copyWith(
                color: kNileBlueColor,
                fontSize: 12.sp,
                height: 1.6.h,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        Checkbox(
          value: value,
          activeColor: kMidnightGreenColor,
          onChanged: (val) {},
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.r),
          ),
        )
      ],
    );
  }
}

class TypeItem extends StatelessWidget {
  const TypeItem({
    super.key,
    required this.title,
    required this.height,
    required this.isSelected,
    required this.onTap,
  });
  final String title;
  final double height;
  final bool isSelected;
  final dynamic onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: isSelected ? kWhiteColor : kCyanBlueColor,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3), // changes position of shadow
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: bodyTextStyle.copyWith(
                color: title == "Clear All"
                    ? Theme.of(context)
                        .colorScheme
                        .secondary //  kMidnightGreenColor
                    : kSlateGrayColor,
                fontSize: 16.sp,
                height: 1.34.h,
                letterSpacing: -0.28),
          ),
        ),
      ),
    );
  }
}

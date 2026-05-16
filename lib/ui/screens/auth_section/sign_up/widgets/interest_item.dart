import 'package:cached_network_svg_image/cached_network_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/models/other_models/interest_model.dart';
import 'package:noca/ui/screens/auth_section/sign_up/interest/interest_view_model.dart';

class InterestItem extends StatelessWidget {
  const InterestItem(
      {super.key, this.model, required this.interests, required this.onTap});
  final InterestViewModel? model;
  final InterestModel interests;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 60.h,
            width: 60.w,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: interests.itemSelect ? kCoralColor : kItemGreyColor,
              ),
              color: interests.itemSelect
                  ? kCoralColor.withValues(alpha: 0.1)
                  : kItemGreyColor,
            ),
            child: ClipRect(
                child: CachedNetworkSVGImage(
              interests.imageUrl.validateNull,
              height: 35.h,
              width: 35.w,
            )),
          ),
          SizedBox(height: 5.h),
          Text(
            interests.title.validateNull,
            softWrap: interests.title == "Entertainment" ? false : true,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                // overflow: TextOverflow.ellipsis,
                color: interests.itemSelect ? kCoralColor : kBlackColor),
          ),
        ],
      ),
    );
  }
}

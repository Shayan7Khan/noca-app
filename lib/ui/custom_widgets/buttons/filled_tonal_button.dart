import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

class ContactButton extends StatelessWidget {
  const ContactButton({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.onTap,
    this.width,
    this.height,
    this.color = kWhiteColor,
    this.titleFont,
    this.iconHeight,
    this.iconWidth,
    this.radius,
  });
  final String imageUrl, title;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final Color color;
  final double? titleFont;
  final double? iconWidth;
  final double? iconHeight;
  final double? radius;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height ?? 40.h,
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius ?? 8.r),
          color: color,
        ),
        // padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              imageUrl,
              width: iconWidth ?? 14.w,
              height: iconHeight ?? 14.h,
              color: kBlackColor,
            ),
            SizedBox(width: 5.w),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: kBlackColor,
                    fontSize: titleFont ?? 12.sp,
                    overflow: TextOverflow.ellipsis,
                  ),
            )
          ],
        ),
      ),
    );
  }
}

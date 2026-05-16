import 'package:flutter/material.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/custom_widgets/buttons/elevated_button.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class ResponseDialogue extends StatelessWidget {
  const ResponseDialogue(
      {super.key,
      this.buttonText,
      this.title,
      this.imageUrl,
      this.subTitle,
      required this.isLottie,
      this.isNoAddedSpaces = false,
      this.onPressed});
  final String? imageUrl;
  final String? title;
  final String? subTitle;
  final String? buttonText;
  final void Function()? onPressed;
  final bool isLottie;
  final bool isNoAddedSpaces;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
              padding: EdgeInsets.only(left: 240.w),
              child: IconButton(
                  splashRadius: 20.r,
                  onPressed: onPressed,
                  icon: Image.asset(kCrossImage, width: 20.w, height: 20.h))),
          isLottie
              ? Lottie.asset(
                  imageUrl.validateNull,
                  width: 197.w,
                  height: 158.h,
                )
              : imageUrl.isEmpty
                  ? DefaultImageContainer(width: 197.w, height: 158.h)
                  : Image.asset(imageUrl.validateNull,
                      width: 197.w, height: 158.h),
          SizedBox(height: 20.h),
          Center(
            child: Text(
              title.validateNull,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontSize: 24.sp,
                    color: kSquidInkColor,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          SizedBox(height: 10.h),
          Center(
            child: Text(
              subTitle.validateNull,
              textAlign: TextAlign.center,
              style: isNoAddedSpaces
                  ? Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 16.sp)
                  : Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: kSlateGrayColor,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                        height: 1.8,
                        fontSize: 16.sp,
                      ),
            ),
          ),
          // isNoAddedSpaces ? const SizedBox() : Expanded(child: Container()),
          SizedBox(height: 30.h),
          Padding(
            padding: EdgeInsets.only(left: 5.w, right: 5.w, bottom: 10.h),
            child: CustomButton(
              text: buttonText.validateNull,
              onPressed: onPressed,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';

// ignore: must_be_immutable
class DefaultImageContainer extends StatelessWidget {
  DefaultImageContainer(
      {super.key,
      this.height,
      this.width,
      this.iconSize,
      this.isGroup = false});
  double? height, width, iconSize;
  final bool isGroup;

  @override
  Widget build(BuildContext context) {
    // return Container(
    //     height: (height ?? 32.h) + 5.h,
    //     width: (width ?? 32.w) + 5.h,
    //     padding: EdgeInsets.all(10.w),
    //     decoration: BoxDecoration(
    //         color: kPlatinumColor, borderRadius: BorderRadius.circular(8.r)),
    //     child: Center(
    //       child: Image.asset(
    //         kDefaultImage,
    //         height: height ?? 32.h,
    //         width: width ?? 32.w,
    //       ),
    //     ));
    // return Container(
    //   height: height,
    //   width: width,
    //   decoration: const BoxDecoration(
    //     shape: BoxShape.circle,
    //     color: kPlatinumColor,
    //   ),
    //   padding: EdgeInsets.all(6.w),
    //   child: Center(child: Image.asset(kDefaultImage)),);
    return CircleAvatar(
        radius: (height ?? 32.h) / 1.9,
        backgroundColor: const Color.fromARGB(255, 217, 219, 221),
        backgroundImage:
            AssetImage(isGroup ? kDefaultGroupIconImage : kDefaultUserImage));
  }
}

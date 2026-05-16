import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:noca/core/constants/colors.dart';

class LottieAnimationWidget extends StatelessWidget {
  const LottieAnimationWidget({
    super.key,
    required this.file,
    required this.description,
    required this.height,
    required this.width,
    this.textHeight,
  });
  final String file, description;
  final double height, width;
  final double? textHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Lottie.asset(file, width: width, height: height, fit: BoxFit.cover),
        if (description.isNotEmpty) ...[
          SizedBox(height: 20.h),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: kNileBlueColor.withValues(alpha: 1),
                fontWeight: FontWeight.w300,
                height: textHeight,
                fontSize: 14.sp),
          )
        ]
        // .animate(
        //     delay: 400.ms,
        //     onPlay: (controller) => controller.repeat(
        //         period: const Duration(seconds: 1), reverse: true))
        // .fadeOut(curve: Curves.easeInOut)
      ],
    );
  }
}

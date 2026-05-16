import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';

class CustomTextButton extends StatelessWidget {
  final dynamic onPressed;
  final String text;
  final Color textColor, backgroundColor;
  const CustomTextButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.textColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54.h,
      width: 335.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        // color: backgroundColor,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: const [0.1, 0.9],
          colors: [
            backgroundColor,
            onPressed == null ? backgroundColor : kSandyBrownColor,
            // Color(0xffF8E8E1), Color(0xffF8E8E1)
          ],
        ),
      ),
      child: TextButton(
          onPressed: onPressed,
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                  color: textColor,
                ),
          )),
    );
  }
}

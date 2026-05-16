import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExpiryTimeWidget extends StatelessWidget {
  const ExpiryTimeWidget(
      {super.key,
      required this.backColor,
      required this.textColor,
      required this.time,
      required this.onTap});
  final String time;
  final Color textColor, backColor;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 33.h,
        width: 63.w,
        padding: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r), color: backColor),
        child: Center(
          child: Text(
            time,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}

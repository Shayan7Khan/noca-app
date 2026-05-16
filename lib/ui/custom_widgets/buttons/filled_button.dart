import 'package:flutter/material.dart';
import 'package:noca/core/constants/style.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FilledButton extends StatelessWidget {
  const FilledButton({
    super.key,
    required this.backgroundColor,
    required this.fontColor,
    required this.fontSize,
    required this.iconHeight,
    required this.iconWidth,
    required this.height,
    required this.title,
    required this.width,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.includeIcon = false,
  });

  final double height, width;
  final String title, icon;
  final Color fontColor, backgroundColor, iconColor;
  final dynamic onTap;
  final double fontSize;
  final double iconWidth;
  final double iconHeight;
  final bool includeIcon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r))),
      child: SizedBox(
        height: height,
        width: width,
        child: Center(
            child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (includeIcon)
              Image(
                  image: AssetImage(icon),
                  color: iconColor,
                  width: iconWidth,
                  height: iconHeight),
            if (includeIcon) SizedBox(width: 5.w),
            Text(
              title,
              style:
                  bodyTextStyle1.copyWith(fontSize: fontSize, color: fontColor),
            ),
          ],
        )),
      ),
    );
  }
}

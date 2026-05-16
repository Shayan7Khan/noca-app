import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomElevatedButton extends StatelessWidget {
  const CustomElevatedButton(
      {super.key,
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
      required this.includeIcon,
      this.radius,
      this.fontWeight});

  final double height, width;
  final String title, icon;
  final Color fontColor, backgroundColor, iconColor;
  final dynamic onTap;
  final double fontSize;
  final double iconWidth;
  final double iconHeight;
  final bool? includeIcon;
  final double? radius;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    return isGradientNotAdded
        ? ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(width, height),
              padding: EdgeInsets.zero,
              backgroundColor: backgroundColor,
              elevation: 0,
              shadowColor: kTransparentColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius ?? 20.r),
              ),
            ),
            child: Center(
                child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (includeIcon!) ...[
                  Image(
                    image: AssetImage(icon),
                    color: iconColor,
                    width: iconWidth,
                    height: iconHeight,
                  ),
                  SizedBox(width: 5.w)
                ],
                Text(
                  title,
                  style: bodyTextStyle1.copyWith(
                      fontSize: fontSize,
                      color: fontColor,
                      fontWeight: fontWeight),
                ),
              ],
            )),
          )
        : Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                stops: [0.1, 0.9],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [kPrimaryColor, kSandyBrownColor],
              ),
              borderRadius: BorderRadius.circular(radius ?? 20.r),
            ),
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                padding: EdgeInsets.zero,
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(radius ?? 20.r),
                ),
              ),
              child: SizedBox(
                child: Center(
                    child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (includeIcon!) ...[
                      Image(
                        image: AssetImage(icon),
                        color: iconColor,
                        width: iconWidth,
                        height: iconHeight,
                      ),
                      SizedBox(width: 5.w)
                    ],
                    Text(
                      title,
                      style: bodyTextStyle1.copyWith(
                          fontSize: fontSize,
                          color: fontColor,
                          fontWeight: fontWeight),
                    ),
                  ],
                )),
              ),
            ));
  }

  bool get isGradientNotAdded => backgroundColor != kPrimaryColor;
}

import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class CustomButton extends StatelessWidget {
  // ignore: prefer_typing_uninitialized_variables
  final VoidCallback? onPressed;
  final String? text;
  final Color? bgColor;
  final Color? textColor;
  final double? borderRadius;
  final Size? maximumSize;
  final bool isGradientAdded;
  const CustomButton({
    super.key,
    this.onPressed,
    this.text,
    this.bgColor,
    this.textColor,
    this.borderRadius,
    this.maximumSize,
    this.isGradientAdded = true,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
          maximumSize: maximumSize ?? Size(335.w, 54.h),
          backgroundColor: kTransparentColor,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
          )),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
            color: !isGradientAdded ? bgColor : null,
            gradient: isGradientAdded
                ? LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    stops: const [0.1, 0.9],
                    colors: onPressed == null
                        ? [kLightSilverColor, kLightSilverColor]
                        : [bgColor ?? kPrimaryColor, kSandyBrownColor])
                : null),
        child: Center(
          child: Text(
            text.validateNull,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: onPressed == null
                    ? kPhilipineGreyColor
                    : textColor ?? kWhiteColor),
          ),
        ),
      ),
    );
  }
}

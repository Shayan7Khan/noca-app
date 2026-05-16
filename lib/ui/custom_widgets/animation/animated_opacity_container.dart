import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OpacityAnimatedContainer extends StatelessWidget {
  const OpacityAnimatedContainer({
    super.key,
    required this.child,
    required this.animationDuration,
    required this.opacity,
  });

  final Widget child;
  final Duration animationDuration;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: animationDuration,
      curve: Curves.easeInCubic,
      opacity: opacity,
      child: AnimatedContainer(
        duration: animationDuration,
        curve: Curves.easeInExpo,
        alignment: Alignment.center,
        height: 64.h,
        width: 52.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: child,
      ),
    );
  }
}

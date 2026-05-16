// ignore_for_file: avoid_print

import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
// ignore: library_prefixes
import 'package:noca/core/constants/colors.dart';

class CircularClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    path.addOval(Rect.fromCircle(center: center, radius: radius));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}

class RippleContainer extends StatelessWidget {
  const RippleContainer({
    super.key,
    required this.child,
    required this.height,
    required this.width,
  });
  final Widget child;
  final double height, width;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.all(
            Radius.circular(width.r),
          ),
          border: Border.all(color: kCoralColor)),
      height: height.h,
      width: width.w,
      child: child,
    );
  }
}

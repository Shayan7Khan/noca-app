import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:shimmer/shimmer.dart';

class MyShimmerEffectUI extends StatelessWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;

  const MyShimmerEffectUI.rectangular(
      {super.key, required this.width, required this.height})
      : shapeBorder = const RoundedRectangleBorder(side: BorderSide.none);

  const MyShimmerEffectUI.circular(
      {super.key,
      required this.width,
      required this.height,
      this.shapeBorder = const CircleBorder()});

  const MyShimmerEffectUI.circularBorder(
      {super.key,
      required this.width,
      required this.height,
      required this.shapeBorder});

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: kPlatinumColor,
        highlightColor: kCadetGreyColor.withValues(alpha: 0.1),
        period: const Duration(seconds: 3),
        child: Container(
          width: width,
          height: height,
          decoration: ShapeDecoration(
            color: kGreyColor,
            shape: shapeBorder,
          ),
        ),
      );
}

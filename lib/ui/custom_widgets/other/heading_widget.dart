import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HeadingWidget extends StatelessWidget {
  const HeadingWidget({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(top: 22.h),
        child: Text(
          text,
          style: Theme.of(context).textTheme.headlineLarge,
        ));
  }
}

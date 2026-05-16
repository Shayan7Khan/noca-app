import 'package:flutter/material.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomErrorView extends StatelessWidget {
  final dynamic errorDetails;
  const CustomErrorView({super.key, required this.errorDetails});

  @override
  Widget build(BuildContext context) {
    // Size size = MediaQuery.of(context).size;
    return Scaffold(
        backgroundColor: kBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                maxLines: 5,
                textAlign: TextAlign.center,
                "$errorDetails",
                style:
                    bodyTextStyle.copyWith(fontSize: 12.sp, color: kBlackColor),
              ),
            ],
          ),
        ));
  }
}

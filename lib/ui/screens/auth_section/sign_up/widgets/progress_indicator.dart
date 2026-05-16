import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class SignUpStepWidget extends StatelessWidget {
  const SignUpStepWidget({super.key, this.stepNumber, this.fillPercent});
  final double? fillPercent;
  final int? stepNumber;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 113.w, top: 20.h),
      child: Row(
        children: [
          LinearPercentIndicator(
            width: 118.w,
            lineHeight: 8.h,
            percent: fillPercent ?? 1,
            barRadius: const Radius.circular(8),
            backgroundColor: kPlatinum1Color,
            progressColor: Theme.of(context).primaryColor,
          ),
          Text('$stepNumber/4',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: kShadowBlueColor, fontSize: 12.sp))
        ],
      ),
    );
  }
}

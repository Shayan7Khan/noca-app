import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/custom_widgets/shimmers/shimmer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BestFriendsShimmer extends StatelessWidget {
  const BestFriendsShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: 5,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) => Container(
              color: kWhiteColor,
              padding: EdgeInsets.only(left: 20.w),
              child: Column(
                children: <Widget>[
                  MyShimmerEffectUI.circular(height: 38.h, width: 38.w),
                  SizedBox(height: 7.h),
                  MyShimmerEffectUI.rectangular(height: 9.h, width: 40.w),
                ],
              ),
            ));
  }
}

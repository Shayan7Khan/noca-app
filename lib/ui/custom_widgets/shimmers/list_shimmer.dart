import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/custom_widgets/shimmers/shimmer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ListShimmer extends StatelessWidget {
  const ListShimmer({
    super.key,
    this.itemCount = 6,
  });
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: itemCount,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) => Container(
              color: kWhiteColor,
              margin: EdgeInsets.fromLTRB(15.w, 14.h, 15.w, 0),
              padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 0.h),
              child: Column(
                children: <Widget>[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading:
                        MyShimmerEffectUI.circular(height: 32.h, width: 32.w),
                    title: Align(
                      alignment: Alignment.centerLeft,
                      child: MyShimmerEffectUI.rectangular(
                          height: 12.h, width: 70.w),
                    ),
                    subtitle: Align(
                        alignment: Alignment.centerLeft,
                        child: MyShimmerEffectUI.rectangular(
                          height: 12.h,
                          width: 113.w,
                        )),
                    trailing:
                        MyShimmerEffectUI.circular(height: 32.h, width: 32.w),
                  ),
                ],
              ),
            ));
  }
}

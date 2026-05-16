import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/custom_widgets/shimmers/shimmer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostShimmer extends StatelessWidget {
  const PostShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kWhiteColor,
      margin: EdgeInsets.fromLTRB(15.w, 0, 15.w, 7.h),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: Column(
        children: <Widget>[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: MyShimmerEffectUI.circular(height: 32.h, width: 32.w),
            title: Align(
              alignment: Alignment.centerLeft,
              child: MyShimmerEffectUI.rectangular(height: 12.h, width: 70.w),
            ),
            subtitle: Align(
                alignment: Alignment.centerLeft,
                child: MyShimmerEffectUI.rectangular(
                  height: 12.h,
                  width: 113.w,
                )),
          ),
          MyShimmerEffectUI.rectangular(height: 14.h, width: 305.w),
          SizedBox(height: 12.h),
          MyShimmerEffectUI.rectangular(height: 14.h, width: 305.w),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MyShimmerEffectUI.rectangular(
                height: 15.h,
                width: 70.w,
              ),
              Container(
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(20.r)),
                  child:
                      MyShimmerEffectUI.circular(height: 40.h, width: 101.w)),
            ],
          )
        ],
      ),
    );
  }
}

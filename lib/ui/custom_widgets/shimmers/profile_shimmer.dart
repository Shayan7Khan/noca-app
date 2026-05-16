import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/custom_widgets/shimmers/post_shimmer.dart';
import 'package:noca/ui/custom_widgets/shimmers/shimmer.dart';

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          buildInfoSection(),
          const PostShimmer(),
          const PostShimmer(),
        ],
      ),
    );
  }

  Container buildInfoSection() {
    return Container(
      padding:
          EdgeInsets.only(top: 10.h, left: 20.w, right: 20.w, bottom: 15.h),
      margin: EdgeInsets.only(top: 0, left: 15.w, right: 15.w, bottom: 15.h),
      color: kWhiteColor,
      child: Column(
        children: [
          MyShimmerEffectUI.circular(height: 90.h, width: 120.w),
          SizedBox(height: 10.h),
          MyShimmerEffectUI.rectangular(height: 20.h, width: 100.w),
          SizedBox(height: 10.h),
          MyShimmerEffectUI.rectangular(height: 20.h, width: 90.h),
          SizedBox(height: 10.h),
          const Divider(
            color: kCyanBlueColor,
          ),
          SizedBox(height: 10.h),
          buildListTile(),
          buildListTile(),
          buildListTile(),
        ],
      ),
    );
  }

  ListTile buildListTile() {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -2),
      leading: MyShimmerEffectUI.circular(height: 40.h, width: 40.h),
      title: MyShimmerEffectUI.rectangular(height: 10.h, width: 80.h),
      subtitle: MyShimmerEffectUI.rectangular(height: 10.h, width: 80.h),
    );
  }
}

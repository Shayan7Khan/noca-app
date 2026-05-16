import 'package:flutter/material.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/style.dart';

class ProfileTabBarWidget extends StatelessWidget {
  const ProfileTabBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (context, model, child) {
        final tabs = [
          _buildTab(
            imageAsset: kPostsImage,
            label: _buildTabLabel(
              prefix: 'Posts',
              count: model.user.posts?.length ?? 0,
              currentIndex: 0,
            ),
            model: model,
            currentIndex: 0,
            selectedColor: kCoralColor,
            unselectedColor: kNileBlueColor,
          ),
          _buildTab(
            imageAsset: kAboutImage,
            model: model,
            label: 'About',
            currentIndex: 1,
            selectedColor: kCoralColor,
            unselectedColor: kNileBlueColor,
          ),
        ];

        return TabBar(
          controller: model.tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorColor: kSandyBrownColor,
          unselectedLabelColor: kGreyTextColor,
          labelColor: kCaribbeanCurrentColor,
          dividerColor: kTransparentColor,
          tabs: tabs,
        );
      },
    );
  }

  Widget _buildTab({
    required String imageAsset,
    required String label,
    required int currentIndex,
    required Color selectedColor,
    required Color unselectedColor,
    required ProfileViewModel model,
  }) {
    return Tab(
      iconMargin: EdgeInsets.zero,
      icon: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Image(
            image: AssetImage(imageAsset),
            width: 20.w,
            height: 20.h,
            color: currentIndex == model.currentTabIndex
                ? selectedColor
                : unselectedColor,
          ),
          Text(
            label,
            style: bodyTextStyle1.copyWith(
              color: currentIndex == model.currentTabIndex
                  ? selectedColor
                  : unselectedColor,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  String _buildTabLabel({
    required String prefix,
    required int count,
    required int currentIndex,
  }) {
    final label = '$prefix (${count.toString()})';
    return currentIndex == 0 ? label : prefix;
  }
}

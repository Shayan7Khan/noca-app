import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/ui/custom_widgets/other/profile_info_widget.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/friends_profile_view_model.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/widgets/about_section.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/widgets/header.dart';
import 'package:noca/ui/screens/friends_section/friends_profile/widgets/post_section.dart';
import 'package:noca/ui/screens/profile_section/profile/profile_view.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({
    super.key,
    required this.viewModel,
    required this.isBestFriend,
  });
  final FriendsProfileViewModel viewModel;
  final bool isBestFriend;

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  final GlobalKey _key = GlobalKey();

  double widgetHeight = 0;

  findHeight() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox renderBox =
          _key.currentContext?.findRenderObject() as RenderBox;
      final size = renderBox.size;
      widgetHeight = size.height;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 10.h,
        shadowColor: kTransparentColor,
        backgroundColor: Colors.white,
        surfaceTintColor: kTransparentColor,
      ),
      body: SafeArea(
        child: CustomProgressIndicator(
          isLoading: widget.viewModel.state == ViewState.busy,
          child: NestedScrollView(
              controller: widget.viewModel.scrollViewController,
              headerSliverBuilder: (BuildContext context,
                      bool innerBoxIsScrolled) =>
                  [
                    SliverToBoxAdapter(child: _buildProfileDetails(context)),
                    SliverPersistentHeader(
                      pinned: true,
                      floating: true,
                      delegate: TabBarDelegate(
                        child: buildTabBarContainer(),
                      ),
                    ),
                  ],
              body: TabBarView(
                controller: widget.viewModel.tabController,
                children: [
                  UserPostsSection(viewModel: widget.viewModel),
                  UserAboutSection(viewModel: widget.viewModel),
                ],
              )),
        ),
      ),
    );
  }

  Column _buildProfileDetails(BuildContext context) {
    return Column(
      key: _key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileHeader(viewModel: widget.viewModel),
        buildInformationWidget(),
        SizedBox(height: 10.h),
      ],
    );
  }

  Container buildTabBarContainer() {
    return Container(
      color: kWhiteColor,
      margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 6.h),
      child: TabBar(
          controller: widget.viewModel.tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorColor: kSandyBrownColor,
          unselectedLabelColor: kGreyTextColor,
          labelColor: kCaribbeanCurrentColor,
          dividerColor: kTransparentColor,
          tabs: [
            Tab(
                iconMargin: EdgeInsets.zero,
                icon: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Image(
                      image: const AssetImage(kPostsImage),
                      width: 20.w,
                      height: 20.h,
                      color: widget.viewModel.currentTabIndex == 0
                          ? kCoralColor
                          : kNileBlueColor,
                    ),
                    Text(
                      widget.viewModel.posts.isNotEmpty
                          ? "Posts (${widget.viewModel.posts.validateNull.length})"
                          : "Posts (0)",
                      style: bodyTextStyle1.copyWith(
                          color: widget.viewModel.currentTabIndex == 0
                              ? kCoralColor
                              : kNileBlueColor,
                          fontSize: 10.sp),
                    ),
                  ],
                )),
            Tab(
                icon: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Image(
                  image: const AssetImage(kAboutImage),
                  width: 20.w,
                  height: 20.h,
                  color: widget.viewModel.currentTabIndex == 1
                      ? kCoralColor
                      : kNileBlueColor,
                ),
                Text(
                  "About",
                  style: bodyTextStyle1.copyWith(
                      color: widget.viewModel.currentTabIndex == 1
                          ? kCoralColor
                          : kNileBlueColor,
                      fontSize: 10.sp),
                ),
              ],
            )),
          ]),
    );
  }

  Widget buildInformationWidget() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w),
      padding: EdgeInsets.fromLTRB(21.w, 0, 14.w, 10.h),
      color: kWhiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Divider(color: kCyanBlueColor),
          UserInformationWidget(
            work: widget.viewModel.userData?.works.isNotEmpty ?? false
                ? widget.viewModel.userData?.works.first
                : null,
            dateOfBirth: widget.viewModel.userData?.dateOfBirth,
            livesIn: widget.viewModel.userData?.livesIn,
            listOfMutualFriends:
                widget.viewModel.listOfMutualFriends.validateNull,
            userProfileId: widget.viewModel.targetUserId,
          ),
        ],
      ),
    );
  }

  double calculateExpandedHeight(BuildContext context, bool isDataAvailable) {
    final mediaQuery = MediaQuery.of(context);
    final isDevicePixelLarger =
        mediaQuery.size.height > 800; // Adjust as needed

    if (Platform.isIOS) {
      // Adjust for iOS
      return mediaQuery.size.height * (isDataAvailable ? 0.50 : 0.50);
    } else {
      // Adjust for Android and other platforms
      return mediaQuery.size.height *
          (isDevicePixelLarger
              ? (isDataAvailable ? 0.53 : 0.48)
              : (isDataAvailable ? 0.54 : 0.48));
    }
  }
}

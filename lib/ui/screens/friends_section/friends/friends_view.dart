import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:flutter/material.dart';
import 'package:noca/core/repo/friends_repository/friends_repository.dart';
import 'package:noca/locator.dart';
import 'package:noca/core/enums/view_state.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/progress_animation.dart';
import 'package:noca/ui/custom_widgets/other/section_no_internet_widget.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:noca/ui/custom_widgets/other/search_bar.dart';
import 'package:noca/ui/custom_widgets/shimmers/best_friend_shimmer.dart';
import 'package:noca/ui/screens/friends_section/friends/friends_view_model.dart';
import 'package:noca/ui/custom_widgets/other/clear_cache_button.dart';
import 'package:noca/ui/screens/friends_section/friends/widgets/best_friends.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/screens/friends_section/friends/widgets/friend_requests.dart';
import 'package:noca/ui/screens/friends_section/friends/widgets/my_friend.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badge;
import 'package:noca/ui/custom_widgets/shimmers/list_shimmer.dart';
import 'package:noca/ui/custom_widgets/other/top_status_widget.dart';

class FriendsView extends StatefulWidget {
  const FriendsView({super.key, this.tabIndex = 0});
  final int tabIndex;

  @override
  State<FriendsView> createState() => _FriendsViewState();
}

class _FriendsViewState extends State<FriendsView>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) =>
          FriendsViewModel(this, widget.tabIndex, context),
      child: Consumer<FriendsViewModel>(
        builder: (context, model, child) => CustomProgressIndicator(
          isLoading: model.state == ViewState.busy,
          child: Scaffold(
            floatingActionButton: kDebugMode
                ? ClearCacheButton(
                    onClear: () async {
                      final friendsRepo = locator<FriendsRepository>();
                      await friendsRepo.clearCache();
                      model.init(forceReload: true);
                    },
                  )
                : addNewFriendsButton(context),
            backgroundColor: kBackgroundColor,

            body: RefreshIndicator(
              onRefresh: () => model.refreshFriends(),
              color: const Color(0x00000000),
              backgroundColor: const Color(0x00000000),
              strokeWidth: 0,
              displacement: 0,
              edgeOffset: 0,
              child: ScrollConfiguration(
                behavior: CustomScrollBehavior(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Container(
                        color: kWhiteColor,
                        child: headerWidget(model, context),
                      ),
                    ),
                    SliverFillRemaining(
                      hasScrollBody: true,
                      child: model.hasNoDataToShow
                          ? noInternetNoDataWidget(model)
                          : const TabViewWidget(),
                    ),
                  ],
                ),
              ),
            ),

            //  ScrollConfiguration(
            //   behavior: CustomScrollBehavior(),
            //   child: Column(
            //     children: [
            //       Container(
            //         color: kWhiteColor,
            //         child: headerWidget(model, context),
            //       ),
            //       Expanded(child: const TabViewWidget()),
            //     ],
            //   ),
            // ),
          ),
        ),
      ),
    );
  }

  Column headerWidget(FriendsViewModel model, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomSearchBar(),
        TopStatusWidget(status: model.topStatus),
        buildBestFriendContainer(model, context),
        const Divider(
          height: 0,
          color: kCyanBlueColor,
        ),
      ],
    );
  }

  Widget buildTabContent(FriendsViewModel model) {
    return model.isFriendsDataLoaded
        ? Column(
            children: [
              MYFriends(myFriends: model.friendsList),
              FriendRequests(friendRequests: model.friendRequestList),
            ],
          )
        : const ListShimmer();
  }

  Container addNewFriendsButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: [0.1, 0.9],
          colors: [kPrimaryColor, kSandyBrownColor],
        ),
      ),
      child: FloatingActionButton.extended(
        backgroundColor: kTransparentColor,
        elevation: 0,
        isExtended: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        onPressed: () {
          GoRouter.of(context).push(AppRoutes.searchPath);
        },
        label: Text(
          "Add New Friend",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: kWhiteColor,
              ),
        ),
        icon: Image.asset("$kStaticIconsUrl/add_member.png",
            height: 20.w, width: 20.w),
      ),
    );
  }

  Container buildBestFriendContainer(
      FriendsViewModel model, BuildContext context) {
    return Container(
      height: model.noBestFriends ? 65.h : 130.h,
      margin: EdgeInsets.only(top: 7.h),
      padding: EdgeInsets.only(left: 15.w, top: 0.h),
      color: kWhiteColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kBestFriendText,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(fontSize: 18.sp),
          ),
          SizedBox(
            height:
                model.noBestFriends ? 36.h : (Platform.isIOS ? 75.h : 105.h),
            child: !model.isFriendsDataLoaded && model.bestFriendList.isEmpty
                ? const BestFriendsShimmer()
                : model.bestFriendList.isEmpty
                    ? Center(
                        child: Text("No best friends",
                            style: bodyTextStyle1.copyWith(color: kBlackColor)))
                    : BestFriendListWidget(model: model),
          ),
        ],
      ),
    );
  }

  Widget noInternetNoDataWidget(FriendsViewModel model) {
    return const SectionNoInternetWidget(sectionName: "friends");
  }
}

class TabBarWidget extends StatelessWidget {
  const TabBarWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<FriendsViewModel>(
      builder: (context, model, child) => TabBar(
        onTap: (val) => model.log.d(val),
        controller: model.tabController,
        indicatorColor: kCaribbeanCurrentColor,
        unselectedLabelColor: kGreyTextColor,
        labelColor: kCaribbeanCurrentColor,
        dividerColor: kTransparentColor,
        tabs: [
          buildFriendTabBarWidget(model),
          buildFriendRequestTabBarWidget(model),
        ],
      ),
    );
  }

  Widget buildFriendTabBarWidget(FriendsViewModel model) {
    final friendsListLength = model.friendsList.length;

    return Tab(
      iconMargin: EdgeInsets.zero,
      icon: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(
            image: const AssetImage(kFriendsTwoImage),
            width: 18.w,
            height: 18.h,
            color: model.currentTabIndex == 0
                ? kCaribbeanCurrentColor
                : kGreyTextColor,
          ),
          SizedBox(width: 7.w),
          Text(
            model.state != ViewState.busy
                ? '$kMyFriendsText  ($friendsListLength)'
                : kMyFriendsText,
            style: button2TextStyle.copyWith(
              color: model.currentTabIndex == 0
                  ? kCaribbeanCurrentColor
                  : kGreyTextColor,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFriendRequestTabBarWidget(FriendsViewModel model) {
    return Tab(
        icon: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            model.state == ViewState.busy
                ? Container()
                : (model.friendRequestList).isEmpty
                    ? Image(
                        image: const AssetImage(kAddUserImage),
                        width: 18.w,
                        height: 18.h,
                        color: model.currentTabIndex == 1
                            ? kCaribbeanCurrentColor
                            : kGreyTextColor,
                      )
                    : badge.Badge(
                        position: badge.BadgePosition.bottomEnd(
                            bottom: -13.h, end: -10),
                        badgeContent: Text(
                          !model.isFriendsDataLoaded
                              ? ""
                              : '${model.friendRequestList.length}',
                          style: bodyTextStyle1.copyWith(
                              color: kWhiteColor, fontSize: 10.sp),
                        ),
                        child: Image(
                          image: const AssetImage(kAddUserImage),
                          width: 20.w,
                          height: 20.h,
                          color: model.currentTabIndex == 1
                              ? kCaribbeanCurrentColor
                              : kGreyTextColor,
                        ),
                      ),
          ],
        ),
        SizedBox(width: 7.w),
        Text(
          "Friend Requests",
          style: bodyTextStyle1.copyWith(
              color: model.currentTabIndex == 1
                  ? kCaribbeanCurrentColor
                  : kGreyTextColor,
              fontSize: 10.sp),
        ),
      ],
    ));
  }
}

class TabViewWidget extends StatelessWidget {
  const TabViewWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<FriendsViewModel>(
      builder: (context, model, child) {
        if (!model.isFriendsDataLoaded) {
          return const ListShimmer();
        }

        return TabBarView(
          controller: model.tabController,
          children: [
            MYFriends(myFriends: model.friendsList),
            FriendRequests(friendRequests: model.friendRequestList)
          ],
        );
      },
    );
  }
}

class SliverBottomTabBar extends StatelessWidget
    implements PreferredSizeWidget {
  const SliverBottomTabBar({super.key});

  @override
  Size get preferredSize => Size.fromHeight(55.h);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: preferredSize,
      child: Container(
        color: kWhiteColor,
        // height: 36.h,
        ///tabBar
        child: const TabBarWidget(),
      ),
    );
  }
}

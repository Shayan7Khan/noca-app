import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/models/other_models/friends_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/lottie_animate_widget.dart';
import 'package:noca/ui/custom_widgets/other/pop_up_menu.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/scroll_behavior_indicator.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/ui/screens/friends_section/friends/friends_view_model.dart';
import 'package:provider/provider.dart';
import 'package:noca/core/extensions/list.extension.core.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/int.extension.core.dart';

class MYFriends extends StatelessWidget {
  const MYFriends({super.key, this.myFriends});
  final List<FriendsModel>? myFriends;

  @override
  Widget build(BuildContext context) {
    return Consumer<FriendsViewModel>(
      builder: (context, model, child) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
        margin:
            EdgeInsets.only(left: 15.w, top: 14.h, right: 15.w, bottom: 0.h),
        padding: EdgeInsets.zero,
        child: myFriends.isEmpty
            ? buildNoFriendsLottie(context)
            : _buildFriendsList(model),
      ),
    );
  }

  Widget _buildFriendsList(FriendsViewModel model) {
    return ScrollConfiguration(
      behavior: CustomScrollBehavior(),
      child: ListView.separated(
        // physics: NeverScrollableScrollPhysics(),
        itemCount: myFriends.validateNull.length,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final friendItem = myFriends.validateNull[index];
          final friend = friendItem.friend;

          return Container(
            color: kWhiteColor,
            child: ListTile(
              onTap: () => _navigateToFriendProfile(context, friendItem),
              visualDensity: VisualDensity(vertical: -1.h),
              title: Padding(
                padding: EdgeInsets.only(bottom: 6.0.h),
                child: Text(
                  '${friend.firstName.validateNull.trim()} ${friend.lastName.validateNull.trim()}',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontSize: 14.sp),
                ),
              ),
              subtitle: Text(
                "${friendItem.listOfMutualFriends.length} Mutual Friends",
                style: Theme.of(context).textTheme.titleSmall,
              ),
              leading: NetworkImageWidget(
                url: friend.imageUrl.validateNull,
                height: 40.h,
                width: 40.w,
              ),
              trailing: _buildPopupMenu(model, friendItem, context),
            ),
          );
        },
        separatorBuilder: (_, __) => const Divider(
          height: 0,
          color: kCyanBlueColor,
        ),
      ),
    );
  }

  void _navigateToFriendProfile(BuildContext context, FriendsModel friendItem) {
    GoRouter.of(context).push(
      AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
      extra: {"userId": friendItem.friend.id},
    );
  }

  Widget _buildPopupMenu(
      FriendsViewModel model, FriendsModel friendItem, BuildContext context) {
    return CustomPopUpMenu(
      title: 'Manage friendship',
      topics: [
        friendItem.isBestFriend ?? false
            ? "Remove best friend"
            : "Add as best friend",
        "Unfriend",
        "Report",
      ],
      icons: const [kBestImage, kUnfriendImage, kDangerImage],
      action: (val) => _handlePopupAction(val, model, friendItem, context),
      menuIcon: Image.asset(kDotVertImage, height: 20.h, width: 4.w),
    );
  }

  void _handlePopupAction(int val, FriendsViewModel model,
      FriendsModel friendItem, BuildContext context) {
    if (val == 1) {
      model.toggleBestFriend(friendItem.id.validateNull);
    } else if (val == 2) {
      _confirmUnfriend(model, friendItem, context);
    } else if (val == 3) {
      _reportUser(model, friendItem, context);
    }
  }

  void _confirmUnfriend(
      FriendsViewModel model, FriendsModel friendItem, BuildContext context) {
    GoRouter.of(context).push("/error_dialog", extra: {
      "title": "Are you sure you want to unfriend?",
      "subTitle":
          "Once you unfriend ${friendItem.friend.firstName}, you will no longer see their posts or interact with their profile.",
      "icon": "$kFriendsUrl/warning1.png",
      "okButtonText": "Yes",
      "cancelButtonText": "No",
      "onPressed": () {
        model.unFriendUser(friendItem.friend.id.validateNull);
      },
    });
  }

  void _reportUser(
      FriendsViewModel model, FriendsModel friendItem, BuildContext context) {
    GoRouter.of(context).push("/reportUserPostDialog", extra: {
      "id": friendItem.id.validateNull,
      'onReportPost': (_) {
        GoRouter.of(context).push("/error_dialog", extra: {
          "title": "Are you sure you want to report?",
          "subTitle": Text.rich(
            TextSpan(
              text: 'If you report ',
              children: [
                TextSpan(
                  text: '${friendItem.friend.firstName}',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const TextSpan(
                  text:
                      ', our moderation team will review the report and take necessary action if needed.',
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 16.sp),
          ),
          "icon": "$kFriendsUrl/warning1.png",
          "okButtonText": "Yes",
          "cancelButtonText": "No",
          "onPressed": () {
            model.reportUser(friendItem.friend.id.validateNull);
          },
        });
      },
      'onSelectItem': model.selectReportItem,
      'reportItemId': model.reportItemId,
      'userName': friendItem.friend.firstName.validateNull,
      'type': 'User',
    });
  }

  Widget buildNoFriendsLottie(context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Center(
        child: Column(
          children: [
            LottieAnimationWidget(
                file: kLottieNoFriends,
                description: "",
                height: 155.h,
                width: 253.w),
            SizedBox(height: 24.h),
            Text(
              "You don’t have any friend",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: kNileBlueColor,
                  fontWeight: FontWeight.w600,
                  height: 21.sp / 18.sp,
                  fontSize: 18.sp),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: Text(
                "Currently your friend list is empty! start making friends by pressing the 'Add New Friend' button",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/models/other_models/chat_user_model.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/core/services/auth_service.dart';
import 'package:noca/locator.dart';
import 'package:noca/ui/custom_widgets/buttons/outline_button.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/ui/custom_widgets/other/search_bar.dart';

class MutualFriendView extends StatelessWidget {
  const MutualFriendView(
      {super.key, required this.mutualList, required this.friend});
  final List<MutualFriendModel> mutualList;
  final FriendsUserDataModel friend;

  static double tileHeight = 85;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kMercuryColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildCustomSearchBarWidget(context),
            Container(
              color: kWhiteColor,
              height: MediaQuery.of(context).size.height / 1.4,
              //  70 + tileHeight * mutualList.length,
              margin: EdgeInsets.only(top: 14.h, right: 14.w, left: 14.w),
              padding: EdgeInsets.only(left: 0.w, top: 21.h),
              child: Column(
                children: [
                  headerRow(context),
                  SizedBox(height: 15.h),
                  listViewWidget(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  CustomSearchBar buildCustomSearchBarWidget(BuildContext context) {
    return const CustomSearchBar(
      includeFilter: true,
    );
  }

  Row headerRow(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, size: 15),
          onPressed: () => context.pop(),
        ),
        SizedBox(width: 10.w),
        Text(
          '${friend.firstName}\'s Mutual Friends',
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(fontSize: 16.sp, color: kSquidInkColor),
        ),
        SizedBox(width: 10.w),
        CircleAvatar(
          backgroundColor: kAtomicTangerineColor,
          radius: 12.r,
          child: Text(
            mutualList.length.toString(),
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: kWhiteColor, fontSize: 12.sp),
          ),
        )
      ],
    );
  }

  Expanded listViewWidget() {
    return Expanded(
      child: ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(),
          itemCount: mutualList.length,
          itemBuilder: (BuildContext context, int index) {
            FriendsTargetModel mutualFriend = getMutualFriend(index);

            return MutualFriendsListTile(
                count: mutualList.length, user: mutualFriend);
          }),
    );
  }

  getMutualFriend(int index) {
    ///
    return mutualList[index].source.id ==
                locator<AuthService>().userProfile?.id ||
            mutualList[index].source.id == friend.id
        ? mutualList[index].target
        : mutualList[index].source;
  }
}

class MutualFriendsListTile extends StatelessWidget {
  const MutualFriendsListTile(
      {super.key, required this.count, required this.user});
  final FriendsTargetModel user;
  final int count;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: () {
            GoRouter.of(context).push(
                AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
                extra: {"userId": user.id});
          },
          leading: Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
            child: NetworkImageWidget(
              url: user.imageUrl,
              height: 40.h,
              width: 40.w,
            ),
          ),
          title: Text(
            '${user.firstName} ${user.lastName}',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: kNileBlueColor, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            '$count mutuals friends',
            style: Theme.of(context)
                .textTheme
                .displaySmall
                ?.copyWith(fontSize: 10.sp, color: kGreyTextColor),
          ),
          trailing: buildTrailingWidget(context),
        ),
        const Divider(
          height: 0,
          color: kCyanBlueColor,
        ),
      ],
    );
  }

  CustomOutlineButton buildTrailingWidget(BuildContext context) {
    return CustomOutlineButton(
      onTap: () {
        ChatUser chatUSer = ChatUser(
            firstName: user.firstName,
            lastName: user.lastName,
            id: user.id,
            imageUrl: user.imageUrl);

        // Get.to(ChatView(user: chatUSer));
        GoRouter.of(context).go(
            "${AppRoutes.conversationPath}${AppRoutes.chatPath}",
            extra: {"user": chatUSer});
      },
      imageUrl: kSendImage,
      message: 'Message',
      includeBorder: false,
      height: 32.h,
      width: 94.w,
      buttonBackgroundColor: kBotticelliColor,
    );
  }
}

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/mutual_friend_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:noca/core/extensions/string.extension.core.dart';

class MutualFriendsWidget extends StatelessWidget {
  const MutualFriendsWidget({
    super.key,
    required this.listOfMutualFriends,
    this.isMe = false,
    required this.userProfileId,
  });
  final List<MutualFriendModel> listOfMutualFriends;
  final bool isMe;
  final int userProfileId;

  @override
  Widget build(BuildContext context) {
    int listLength = listOfMutualFriends.length - 1;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            if (listOfMutualFriends.length >= 3)
              Positioned(
                right: -35.w,
                child: _buildFriendImage(getUser(2).imageUrl.validateNull),
              ),
            if (listOfMutualFriends.length >= 2)
              Positioned(
                right: -20.w,
                child: _buildFriendImage(getUser(1).imageUrl.validateNull),
              ),
            if (!isMe)
              listOfMutualFriends.isNotEmpty
                  ? _buildFriendImage(getUser(0).imageUrl.validateNull)
                  : DefaultImageContainer(height: 28.h, width: 28.w),
          ],
        ),
        SizedBox(
          width: listOfMutualFriends.length >= 3
              ? 45.w
              : listOfMutualFriends.length >= 2
                  ? 30.w
                  : 15.w,
        ),
        RichText(
          text: TextSpan(
            text: listOfMutualFriends.isEmpty
                ? "No mutual friends"
                : 'Friend with ',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: kSlateGreyColor, fontSize: 12.sp, letterSpacing: -0.2),
            children: <TextSpan>[
              if (listOfMutualFriends.isNotEmpty)
                TextSpan(
                  text: getMutualFriendFullName(),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      // friends profile
                      int id = getMutualFrindsId();
                      GoRouter.of(context).push(
                          AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
                          extra: {"userId": id});
                    },
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: kNileBlueColor,
                      fontSize: 12.sp,
                      letterSpacing: -0.2),
                ),
              if (listOfMutualFriends.length >= 2) ...[
                TextSpan(
                  text: "and ",
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: kSlateGrayColor,
                      fontSize: 12.sp,
                      letterSpacing: -0.2),
                ),
                TextSpan(
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      FriendsTargetModel user = getThisUser(0);
                      GoRouter.of(context)
                          .push(AppRoutes.mutualFriendsPath, extra: {
                        "mutualList": listOfMutualFriends,
                        "friends": FriendsUserDataModel(
                            id: user.id,
                            firstName: user.firstName,
                            lastName: user.lastName,
                            userName: "",
                            interests: [],
                            works: [],
                            posts: []),
                      });
                    },
                  text: listLength > 1
                      ? "${listOfMutualFriends.length - 1} others"
                      : "${listOfMutualFriends.length - 1} other",
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: kCaribbeanCurrentColor,
                        fontSize: 12.sp,
                        letterSpacing: -0.2,
                        decoration: TextDecoration.underline,
                      ),
                )
              ]
            ],
          ),
        )
      ],
    );
  }

  FriendsTargetModel getUser(int index) {
    return listOfMutualFriends[index].target.id != userProfileId
        ? listOfMutualFriends[index].target
        : listOfMutualFriends[index].source;
  }

  FriendsTargetModel getThisUser(int index) {
    return listOfMutualFriends[index].target.id != userProfileId
        ? listOfMutualFriends[index].source
        : listOfMutualFriends[index].target;
  }

  getMutualFriendFullName() {
    return listOfMutualFriends.isEmpty
        ? ""
        : listOfMutualFriends[0].source.id == userProfileId
            ? "${listOfMutualFriends[0].target.firstName} ${listOfMutualFriends[0].target.lastName} "
                .capitalize
            : "${listOfMutualFriends[0].source.firstName} ${listOfMutualFriends[0].source.lastName} "
                .capitalize;
  }

  getMutualFrindsId() {
    return listOfMutualFriends[0].source.id == userProfileId
        ? listOfMutualFriends[0].target.id
        : listOfMutualFriends[0].source.id;
  }

  Widget _buildFriendImage(String url) {
    return Container(
      decoration: const BoxDecoration(
        color: kWhiteColor,
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(2.w),
      margin: EdgeInsets.only(right: 2.w, left: 2.w),
      child: NetworkImageWidget(width: 28.w, height: 28.h, url: url),
    );
  }
}

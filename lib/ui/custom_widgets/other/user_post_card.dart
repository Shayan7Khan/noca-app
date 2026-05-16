import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noca/core/constants/assets.dart';
import 'package:noca/core/constants/colors.dart';
import 'package:noca/core/constants/strings.dart';
import 'package:noca/core/constants/style.dart';
import 'package:noca/core/models/other_models/friends_profile_model.dart';
import 'package:noca/core/models/other_models/post_model.dart';
import 'package:noca/core/routes/routes.dart';
import 'package:noca/ui/custom_widgets/buttons/outline_button.dart';
import 'package:noca/ui/custom_widgets/dialogs/user_list_dialogue.dart';
import 'package:noca/ui/custom_widgets/other/default_image.dart';
import 'package:noca/ui/custom_widgets/other/profile_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:noca/core/extensions/string.extension.core.dart';
import 'package:noca/core/extensions/list.extension.core.dart';

class UserPostCard extends StatelessWidget {
  const UserPostCard({
    super.key,
    required this.post,
    this.isIncludeMessageButton = true,
    required this.onTap,
    required this.onDelete,
    required this.userData,
    this.customMenu,
    this.isMe = true,
    required this.onMessageButtonTap,
    required this.onJoinButtonTap,
  });
  final PostModel post;
  final FriendsUserDataModel userData;
  final bool isIncludeMessageButton;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Widget? customMenu;
  final bool? isMe;
  final VoidCallback onMessageButtonTap;
  final VoidCallback onJoinButtonTap;

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(left: 15.w, right: 15.w, bottom: 7.h),
        padding:
            EdgeInsets.only(top: 16.w, bottom: 16.h, left: 20.w, right: 10.w),
        decoration: BoxDecoration(
            color: kWhiteColor, borderRadius: BorderRadius.circular(5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => GoRouter.of(context).push(
                      AppRoutes.friendsPath + AppRoutes.friendsProfilePath,
                      extra: {"userId": userData.id}),
                  child: Row(
                    children: [
                      userData.imageUrl.isNotEmpty
                          ? NetworkImageWidget(
                              url: userData.imageUrl.validateNull,
                              height: 40.h,
                              width: 40.w)
                          : DefaultImageContainer(),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                userData.firstName.validateNull.capitalizeFirst
                                    .validateNull,
                                style: bodyTextStyle1.copyWith(
                                    color: kNileBlueColor)),
                            SizedBox(height: 4.h),
                            Text(
                              "${post.timeAgo}, ${post.postLocation?.name}",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    // height: 1.2,
                                    fontSize: 10.sp,
                                    color: kGreyTextColor,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              customMenu ?? Image.asset(kDotImage, height: 5.h, width: 20.w),
            ],
          ),
          sizedBox(),
          Text(
            post.description ?? "",
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: kNileBlueColor, fontSize: 14.sp, height: 1.2),
          ),
          sizedBox(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // if (includeResponses)
              post.postResponse > 0
                  ? InkWell(
                      onTap: () {
                        ///
                        showDialog(
                          context: context,
                          builder: (context) => UserListDialog(
                            title: 'Responses',
                            subTitle: '${userData.firstName.validateNull} post',
                            count: post.postResponseList.validateNull.length,
                            listOfMutualFriends:
                                post.postResponseList.validateNull,
                            postId: post.id,
                          ),
                        );
                      },
                      child: mutualFriendsWidget(
                          post.postResponseList.validateNull, context, post),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image(
                            image: const AssetImage(kCommentImage),
                            width: 12.w,
                            height: 12.h),
                        SizedBox(width: 10.w),
                        buildResponseTextWidget(context),
                      ],
                    ),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  buildActionButton(post, context),
                ],
              ),

              //
            ],
          ),
        ]));
  }

  Widget mutualFriendsWidget(
    List<PostResponses> listOfMutualFriends,
    context,
    PostModel post,
  ) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => UserListDialog(
            // count: listOfMutualFriends.length,
            count: post.postResponseList.validateNull.length,
            subTitle:
                "on ${userData.firstName.validateNull} ${userData.lastName.validateNull}'s post",
            title: 'Responses',
            // listOfMutualFriends: listOfMutualFriends,
            listOfMutualFriends: post.postResponseList.validateNull,
            postId: post.id,
          ),
          barrierDismissible: true,
        );
      },
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        // crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              if (listOfMutualFriends.length >= 3)
                Positioned(
                  right: -36.w,
                  child: buildFriendImage(
                    listOfMutualFriends[2].user?.imageUrl ?? "",
                  ),
                ),
              if (listOfMutualFriends.length >= 2)
                Positioned(
                  right: -18.w,
                  child: buildFriendImage(
                      listOfMutualFriends[1].user?.imageUrl ?? ""),
                ),
              // if (!isMe!)
              buildFriendImage(
                listOfMutualFriends[0].user?.imageUrl ?? "",
              )
            ],
          ),
          SizedBox(
            width: post.postResponse >= 3
                ? 38.w
                : post.postResponse == 2
                    ? 27.w
                    : 15.w,
          ),
          buildResponseTextWidget(context, isUnderline: true),
        ],
      ),
    );
  }

  Widget buildFriendImage(String url) {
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

  Widget buildResponseTextWidget(BuildContext context,
      {bool isUnderline = false}) {
    return Text(
        post.postResponse > 1
            ? " ${post.postResponse} responses"
            : "${post.postResponse == 0 ? "No" : post.postResponse} $kResponseText",
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              decoration:
                  isUnderline ? TextDecoration.underline : TextDecoration.none,
              fontSize: 12.sp,
              color: kNileBlueColor,
              height: 1.5,
            ));
    // .animate(delay: 800.ms).fade(begin: 0.2);
  }

  Widget buildActionButton(PostModel post, BuildContext context) {
    if (isDifferentUser(post)) {
      return _buildActionForDifferentUser(post, context);
    } else {
      return _buildActionForSameUser(post, context);
    }
  }

  isDifferentUser(PostModel post) {
    print("ISME:$isMe ");
    print("userID:${post.user.id} ");

    return (isMe == false) && (userData.id != null) ? true : false;
  }

  Widget _buildActionForSameUser(PostModel post, BuildContext context) {
    print("FKCONID:${post.fkConversationId}");
    return messageButton(context);
  }

  Widget _buildActionForDifferentUser(PostModel post, BuildContext context) {
    if (post.fkConversationId != null) {
      if (post.alreadyJoined ?? false) {
        return messageButton(context);
      } else {
        return joinGroupButton(post, context);
      }
    } else {
      return messageButton(context);
      // .animate(delay: 400.ms)
      // .fade(duration: 300.ms)
      // .slide();
    }
  }

  CustomOutlineButton joinGroupButton(PostModel post, BuildContext context) {
    return CustomOutlineButton(
      onTap: onJoinButtonTap,
      imageUrl: kJoinGroupImage,
      message: kJoinGroupText,
      includeBorder: true,
      height: 40.h,
      buttonBackgroundColor: kWhiteColor,
    );
  }

  CustomOutlineButton messageButton(context) {
    return CustomOutlineButton(
      onTap: onMessageButtonTap,
      imageUrl: kSendImage,
      message: kMessageText,
      includeBorder: true,
      height: 40.h,
      buttonBackgroundColor: kWhiteColor,
    );
  }

  SizedBox sizedBox() => SizedBox(height: 16.h);
}
